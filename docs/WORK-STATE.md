# Work State — aptstack (2026-12-28)

> เอกสารส่งต่อสถานะงานหลังรอบแก้ไข 44 issue · ใช้เป็น "เช็กลิสต์สิ่งที่ต้องโฟกัส/แก้ต่อ/เฝ้าระวังเมื่อเปลี่ยนโค้ด"
> ตารางติดตาม issue ทั้งหมด → [ISSUE-TRACKING.md](ISSUE-TRACKING.md)
> สรุปแบบ HTML สำหรับพิมพ์/แชร์ → [FIX-SUMMARY-20261228.html](FIX-SUMMARY-20261228.html)
> รายละเอียดการเปลี่ยนแปลง → [../CHANGELOG.md](../CHANGELOG.md) (v1.4.2)

---

## 1. Snapshot ปัจจุบัน

| รายการ | ค่า |
|---|---|
| Repo | `tps2015gh/aptstack` (`main`) |
| HEAD | `6ff8fb3` (docs summary) · ก่อนหน้า `48a3485` (fix #5–#18) · `bcbeb15` (merge PR #46: #21–#45) |
| VERSION | `1.4.2` |
| Issue | ปิด **44** รายการ (#5–#19, #21–#45) · เปิด **12** รายการ: `#20` roadmap + `#47–#57` production gate (ยังไม่แก้โค้ด) → [ISSUE-TRACKING.md](ISSUE-TRACKING.md) |
| PR | #46 merged; อัปเดตคำอธิบายให้ครบ #21–#45 แล้ว |
| โค้ดเปลี่ยน | 25 ไฟล์, +1,466 / −232 บรรทัด (นับถึง `48a3485`) + ไฟล์สรุป HTML/MD นี้ |
| ทดสอบ | `tests/test_all.ps1 -Live` → **PASS=40 FAIL=0** (Windows PowerShell 5.1) · `pwsh 7` → **PASS=39 FAIL=0** · โคลน `main` ใหม่ → 40/40 |
| Token hygiene | ใช้ token ชั่วคราวผ่าน `git -c url.<auth>.insteadOf=...` + GitHub API ไม่ค้างใน `.git/config` หรือไฟล์ใน repo |

---

## 2. สิ่งที่ทำเสร็จแล้ว (ห้ามทำซ้ำโดยไม่ตั้งใจ)

- **#21–#39**: phpMyAdmin escaping, record/play ไม่เก็บรหัสผ่าน, `Guard-Name`, `Guard-DbName`, path-prefix bypass, PHP 8 throw, `config\sessions`/CSRF, `Assert-Port`, record/play ช่องไฟ + `httpsPort`, `EndConnect`, dump filename + utf8mb4, VS17 สำหรับ PHP 8.4/8.5, `[::1]` bind, reject bundle root, PID parse, junction recreation, Git PATH ใน service, `Test-VersionNewer`, UseCase diagram
- **#40–#45**: `Quote-Arg`/`Quote-ArgList` ทุก `Start-Process -ArgumentList`, `.aptstack-version` เก็บเลขเวอร์ชัน, `clone mysql` เช็ค `data\`, UNC + กัน `..`, `--defaults-extra-file` แทน `-p<password>` ทุกไคลเอนต์ MySQL, SHA256 auto-verify (`sha256sum.txt`/CycloneDX) + mock E2E `migrate mysql`
- **#5–#18**: `-ServiceUser` + `New-Service -Credential`, watchdog `ExitCode=1` ให้ SCM restart + ปลุก MariaDB, `AptStackService.cs` ปลอดภัย (regex JSON, `RequestAdditionalTime`, ฆ่าเฉพาะ process ใน bundle), `consolePass` Basic Auth, `sysinfo-app` loopback + `sysinfoFull`, `push-github.ps1` ไม่ทิ้ง PAT, `Assert-ZipSafe`, `Listen` สำหรับ vhost port, `Backup-UpdateTree`, hardening (`cgi.fix_pathinfo=0`, Xdebug 2/3 off, TLS floor, `db_manager.go` defaults-file, diff exclude secret, สุ่มรหัสผ่านใน `setup.ps1`), อัปเดต `SECURITY.md`/`audit.md`

---

## 3. สถานะ Production Readiness (ตรง ๆ)

**ใช้แทน XAMPP/Laragon ได้แล้วสำหรับ dev / LAN ภายใน / deploy ที่ควบคุมสิทธิ์ได้**
**ยังไม่ประกาศ production-ready แบบเปิดสู่สาธารณะทันที** — ต้องผ่าน production gate ใน `audit.md` §7 และ `review.md` §5 ก่อน
(เหตุผลหลัก: default `root/root` ตอน `aptstack init`, ยังไม่ทดสอบ Windows Server + service ตั้งแต่บูต, ยังไม่ทดสอบ `migrate` กับ engine ที่สองของจริง, ยังไม่มี pen-test / static review โค้ดแอป)

---

## 4. What to Focus / Fix ต่อไป (อ้างอิงเลข Issue จริง)

ตารางเต็ม + ช่อง `[ ]`/`[x]` → [ISSUE-TRACKING.md](ISSUE-TRACKING.md)

### P0 — ปิด production gate ก่อนรับงานจริง
1. **#47** `Get-Config` ยัง default `dbPass = 'root'` (`aptstack.ps1:178`) — สุ่มอัตโนมัติตอนสร้าง config ครั้งแรก หรือบังคับ `aptstack db set-root`
2. **#48** `doctor --prod` ยังไม่ fail บน credential อ่อน / `bind` เปิดแต่ไม่มี `consolePass` / phpMyAdmin / ACL หลวม
3. **#49** ไม่มี GitHub Actions CI + ยังไม่ผ่านทดสอบ Windows Server 2019/2022 + service boot จริง
4. **#50** `migrate mysql` ยังไม่ทดสอบ engine ที่สองของจริง + restore ใช้ `--force` ไม่ verify ข้อมูลหลัง import

### P1 — Hardening เพิ่มเติม
5. **#51** ตรวจ SHA256 อัตโนมัติสำหรับ Apache/MariaDB ให้ครบเหมือน PHP
6. **#52** ล็อกสิทธิ์ bundle + ตรวจ ACL/LocalSystem ใน `doctor --prod`
7. **#53** `disable_functions` profile สำหรับ prod + ไม่ติดตั้ง `sysinfo-app` อัตโนมัติ
8. **#54** TLS ตรวจ cert/key คู่กัน + ปฏิเสธ self-signed ใน production gate
9. **#55** `vhosts.json` validate hostname/directive + แยก bind ต่อ vhost
10. **#56** log rotation / dump retention

### P2 — โครงสร้าง / อนาคต
11. **#57** ย้ายเกณฑ์ advisory ออกจาก hardcode ให้เป็นแหล่งเดียว + ลบข้อความอ้าง `security-php.txt` ใน `Cmd-Doctor:2979`
12. **#20** nginx reverse proxy (roadmap เดิม) — รักษา loopback-by-default, `add/use/rollback`, `doctor`, `dist`, `update` ให้ครบ
13. แยก `aptstack.ps1` (~7,500 บรรทัด) เป็น modules + อัปเดต `apphistory.md`/timeline ถึง 1.4.2 หลังปิด P0 ทั้งหมด

---

## 5. What to Monitor เมื่อมีการเปลี่ยนโค้ด (Guardrails)

### 5.1 ต้องรันทุกครั้งหลังแก้ `aptstack.ps1` /ไฟล์ที่เกี่ยวข้อง
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests\test_all.ps1 -Live
pwsh -NoProfile -File tests\test_all.ps1
# ตรวจ parser ทุกสคริปต์
foreach ($f in (Get-ChildItem -Recurse -Filter *.ps1)) {
  $t=$null;$e=$null;[void][System.Management.Automation.Language.Parser]::ParseFile($f.FullName,[ref]$t,[ref]$e)
  if ($e.Count) { Write-Output "$($f.FullName): $($e.Count) errors" }
}
# C# service host + Go tool
& "$env:windir\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:exe /out:$env:TEMP\svc.exe `
  /r:"$env:windir\Microsoft.NET\Framework64\v4.0.30319\System.ServiceProcess.dll" service\AptStackService.cs
$env:GOTOOLCHAIN='local'; gofmt -e tools\db_manager\db_manager.go
```
เป้าหมาย: `TOTAL_FAIL=0`, `PARSE_ERRORS=0`, `CSC_EXIT=0`, `GOFMT_EXIT=0`

### 5.2 สิ่งที่ "ห้าม regress" (เช็คจาก diff ทุก PR)
| หัวข้อ | สัญญาณเตือนใน diff | ตำแหน่ง/ตัวช่วย |
|---|---|---|
| Credential ใน argv | `"-p$..."`, `"-p" + $pass` | ใช้ `New-MyClientArgs` + `Remove-MyDefaultsFile` ใน `finally` ทุกครั้ง |
| อาร์กิวเมนต์แตกเพราะช่องไฟ | `Start-Process ... -ArgumentList $array` ที่ไม่ผ่าน `Quote-ArgList` | `Quote-Arg` / `Quote-ArgList` |
| Path absolute เฉพาะ drive | `^[A-Za-z]:[\\/]` โผล่ใหม่ | ใช้ `Test-AbsolutePath` / `Resolve-InputPath` / `Guard-LocalPath` |
| Path traversal / zip-slip | `Expand-Archive` หรือ `ExtractToDirectory` ไม่ผ่าน `Assert-ZipSafe`; ชื่อ target ไม่ผ่าน `Guard-Name` | `Assert-ZipSafe`, `Guard-Name`, resolved destination check |
| Secret รั่ว | `Write-RecordEntry` บันทึก `db set-root` / `db add-user`; `make-deploy-diff` ไม่ exclude `config`/`*.pem`/`*.key` | `# [SKIP]` ใน record, exclude list + hard-fail `config\stack.json` |
| Security floor ไม่ตรงกัน | แก้ `$Script:PatchedPhp` แต่ลืม `php_is_supported()` ใน console หรือ `SECURITY.md` | 3 จุดต้องตรงกันเสมอ |
| Bind default หลุด | `bindAddress` default ไม่ใช่ `127.0.0.1`, Apache `Require` เปิด LAN โดยไม่ได้สั่ง `config bind` | `Get-BindAddress`, `Get-BindRequire`, `Get-BindListen` |
| Update ทำลายของผู้ใช้ | `Copy-UpdateTree` เพิ่มโฟลเดอร์แต่ลืมเพิ่มใน `Backup-UpdateTree` / `$codeDirs` | `protect` = `stack\ versions\ config\ data\ downloads\ logs\ bin\` |
| Service ฆ่าแอปอื่น / ไม่ restart | `TryKillPort` ฆ่าโดยไม่เช็ค owner, หรือ `WatchLoop` เรียก `Stop()` | `AptStackService.cs`, `Cmd-ServiceRun` |
| Token รั่ว | `remote set-url` ใส่ PAT หรือ commit ไฟล์ `.env`/PAT | ใช้ `git -c url.<auth>.insteadOf=...` + env var |
| เอกสาร/เวอร์ชันไม่ตรงโค้ด | แก้คำสั่งแต่ไม่แก้ `README.md`, `docs/คู่มือ.md`, `CHANGELOG.md`, `VERSION` | `aptstack help`, `tests/test_all.ps1`, จำนวน check ในสรุป |

### 5.3 สัญญาณที่ควรเฝ้าดูใน issue tracker
- อัปเดตสถานะ issue เมื่อ merge จริง (ปิดพร้อมคอมเมนต์ระบุ commit + หลักฐานทดสอบ)
- ถ้าเปิด issue ใหม่จาก audit รอบถัดไป ให้ใช้ ID คอมโพเนนต์ใน README (`E1`–`O3`) เพื่อระบุตำแหน่งชัดเจน
- เก็บ `tests/test_all.ps1` ให้เป็นแหล่งความจริงเดียวสำหรับ regression (เพิ่ม test ทุกครั้งที่แก้บั๊ก)

---

## 6. คำสั่งอ้างอิงเร็ว

```cmd
cd /d C:\AI2GitHub\aptstack
git status -sb
powershell -NoProfile -ExecutionPolicy Bypass -File tests\test_all.ps1 -Live
git add -A && git commit -m "..."
:: push แบบไม่ทิ้ง token ใน .git/config
$env:GHTOKEN='<PAT>'
git -c "url.https://x-access-token:$env:GHTOKEN@github.com/.insteadOf=https://github.com/" push origin HEAD:main
```
