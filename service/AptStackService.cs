// ==========================================================================
// aptstack-svc.exe - Windows Service host สำหรับ aptstack
//
// compile (ทำโดย service.ps1):
//   csc.exe /nologo /target:exe /out:bin\aptstack-svc.exe ^
//           /r:System.ServiceProcess.dll service\AptStackService.cs
//
// ทำไม compile เอง: ไม่ต้องดาวน์โหลด NSSM/WinSW ตอนติดตั้ง
//                    และได้ .NET Framework exe ที่รันใต้ SCM ได้ตรงๆ
//
// หน้าที่:
//   OnStart -> spawn `powershell aptstack.ps1 service-run`
//   OnStop  -> แตะ config\stop.flag ให้ script ปิด stack แบบ clean แล้วรอ
//   watchdog-> ถ้าตัว script ตายเอง ให้ process จบด้วย ExitCode != 0
//              เพื่อให้ SCM failure actions (restart/...) ทำงานจริง (issue #6)
//   cleanup -> หยุดเฉพาะ process ที่อยู่ใน bundle นี้เท่านั้น (issue #7)
// ==========================================================================

using System;
using System.Diagnostics;
using System.IO;
using System.ServiceProcess;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;

namespace AptStack
{
    public class AptStackService : ServiceBase
    {
        private Process _runner;
        private Thread _watchdog;
        private volatile bool _stopping;
        private string _root;
        private string _flag;

        public AptStackService()
        {
            ServiceName = "AptStack";
            CanStop = true;
            CanPauseAndContinue = false;
            CanShutdown = true;
            AutoLog = false;
        }

        private static string FindRoot(string startDir)
        {
            DirectoryInfo d = new DirectoryInfo(startDir);
            for (int i = 0; i < 5 && d != null; i++)
            {
                if (File.Exists(Path.Combine(d.FullName, "aptstack.ps1"))) return d.FullName;
                d = d.Parent;
            }
            return startDir;
        }

        protected override void OnStart(string[] args)
        {
            _stopping = false;
            _root = FindRoot(AppDomain.CurrentDomain.BaseDirectory);
            string runtime = Path.Combine(_root, "config");
            if (!Directory.Exists(runtime)) Directory.CreateDirectory(runtime);
            _flag = Path.Combine(runtime, "stop.flag");
            try { if (File.Exists(_flag)) File.Delete(_flag); } catch { }

            string script = Path.Combine(_root, "aptstack.ps1");
            if (!File.Exists(script))
            {
                ExitCode = 2;
                throw new FileNotFoundException("aptstack.ps1 not found", script);
            }

            ProcessStartInfo psi = new ProcessStartInfo();
            psi.FileName = "powershell.exe";
            psi.Arguments = "-NoProfile -ExecutionPolicy Bypass -File \"" + script + "\" service-run";
            psi.WorkingDirectory = _root;
            psi.UseShellExecute = false;
            psi.CreateNoWindow = true;
            psi.RedirectStandardOutput = false;
            psi.RedirectStandardError = false;

            _runner = Process.Start(psi);

            _watchdog = new Thread(WatchLoop);
            _watchdog.IsBackground = true;
            _watchdog.Start();
        }

        private void WatchLoop()
        {
            while (!_stopping)
            {
                Thread.Sleep(5000);
                Process p = _runner;
                if (p == null) continue;
                try
                {
                    if (p.HasExited && !_stopping)
                    {
                        // ตัว service-run ตายเอง -> อย่าเรียก Stop() (เป็นการหยุดปกติ
                        // ที่ทำให้ sc failure actions ไม่ยิง) แต่ให้ process จบแบบ error
                        // เลย เพื่อให้ SCM restart ตามที่ตั้งไว้ (issue #6)
                        ExitCode = 1;
                        Environment.Exit(1);
                    }
                }
                catch { }
            }
        }

        protected override void OnStop()
        {
            RequestAdditionalTime(45000);
            StopStack(15000);
        }

        protected override void OnShutdown()
        {
            RequestAdditionalTime(45000);
            StopStack(15000);
        }

        private void StopStack(int waitMs)
        {
            _stopping = true;
            try
            {
                if (!string.IsNullOrEmpty(_flag) && Directory.Exists(Path.GetDirectoryName(_flag)))
                    File.WriteAllText(_flag, DateTime.Now.ToString("o"));
            }
            catch { }

            Process p = _runner;
            if (p != null)
            {
                try
                {
                    if (!p.WaitForExit(waitMs))
                    {
                        // taskkill /T /F เฉพาะ tree ของ runner ที่เรา spawn เท่านั้น
                        KillTree(p.Id);
                        p.WaitForExit(3000);
                    }
                }
                catch { }
            }

            // กวาดเฉพาะ process ที่อยู่ใน bundle นี้ (กันฆ่าแอปอื่นที่จองพอร์ตเดียวกัน — issue #7)
            TryKillOwnedPort(ReadPort("httpPort", 8077));
            TryKillOwnedPort(ReadPort("dbPort", 3307));
            _runner = null;
        }

        private int ReadPort(string key, int fallback)
        {
            try
            {
                string cfg = Path.Combine(_root, "config", "stack.json");
                if (!File.Exists(cfg)) return fallback;
                string txt = File.ReadAllText(cfg);
                Match m = Regex.Match(txt, "\"" + Regex.Escape(key) + "\"\\s*:\\s*(\\d+)",
                                      RegexOptions.IgnoreCase);
                int v;
                if (m.Success && int.TryParse(m.Groups[1].Value, out v) && v > 0 && v <= 65535) return v;
            }
            catch { }
            return fallback;
        }

        private void TryKillOwnedPort(int port)
        {
            if (port <= 0 || string.IsNullOrEmpty(_root)) return;
            string rootLit = _root.Replace("'", "''");
            string ps = "$r='" + rootLit + "'; $p=" + port + ";" +
                "$ids=@(Get-NetTCPConnection -LocalPort $p -State Listen -ErrorAction SilentlyContinue | " +
                "Select-Object -ExpandProperty OwningProcess -Unique); " +
                "foreach($id in $ids){ $w=Get-CimInstance Win32_Process -Filter \"ProcessId=$id\" -ErrorAction SilentlyContinue; " +
                "if($w){ $e=\"$($w.ExecutablePath)\"; $c=\"$($w.CommandLine)\"; " +
                "if(($e -like \"$r\\*\") -or ($c -like \"*$r*aptstack.ps1*\")){ " +
                "Stop-Process -Id $id -Force -ErrorAction SilentlyContinue } } }";
            try
            {
                ProcessStartInfo psi = new ProcessStartInfo();
                psi.FileName = "powershell.exe";
                // EncodedCommand กัน path ที่มีช่องไฟ/อักขระพิเศษแตก
                psi.Arguments = "-NoProfile -EncodedCommand " +
                    Convert.ToBase64String(Encoding.Unicode.GetBytes(ps));
                psi.UseShellExecute = false;
                psi.CreateNoWindow = true;
                Process p = Process.Start(psi);
                p.WaitForExit(5000);
            }
            catch { }
        }

        private void KillTree(int pid)
        {
            try
            {
                ProcessStartInfo psi = new ProcessStartInfo();
                psi.FileName = "taskkill.exe";
                psi.Arguments = "/PID " + pid + " /T /F";
                psi.UseShellExecute = false;
                psi.CreateNoWindow = true;
                Process p = Process.Start(psi);
                p.WaitForExit(5000);
            }
            catch { }
        }
    }

    public static class Program
    {
        public static void Main(string[] args)
        {
            ServiceBase.Run(new AptStackService());
        }
    }
}
