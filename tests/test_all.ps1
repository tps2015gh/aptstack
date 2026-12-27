# aptstack regression tests (issues #40-#45 + audit fixes)
# รัน: powershell -NoProfile -ExecutionPolicy Bypass -File tests\test_all.ps1
#      powershell -NoProfile -ExecutionPolicy Bypass -File tests\test_all.ps1 -Live   (includes upstream SHA256 check)
param([switch]$Live)

$ErrorActionPreference = 'Stop'
$Repo = Split-Path -Parent $PSScriptRoot
$Src = Join-Path $Repo 'aptstack.ps1'

$pass = 0; $fail = 0
function Check([string]$Name, [bool]$Ok, [string]$Detail = '') {
    if ($Ok) {
        $script:pass++
        Write-Host ("  [PASS] {0}" -f $Name) -ForegroundColor Green
    } else {
        $script:fail++
        Write-Host ("  [FAIL] {0} {1}" -f $Name, $Detail) -ForegroundColor Red
    }
}
function CheckEq([string]$Name, $Want, $Got) {
    Check $Name ("$Want" -ceq "$Got") "want='$Want' got='$Got'"
}

Write-Host '== aptstack tests ==' -ForegroundColor Cyan

# 1) PowerShell syntax
$tokens = $null; $parseErrors = $null
[void][System.Management.Automation.Language.Parser]::ParseFile($Src, [ref]$tokens, [ref]$parseErrors)
Check 'aptstack.ps1 parses' ($parseErrors.Count -eq 0) (($parseErrors | ForEach-Object Message) -join '; ')

# โหลดเฉพาะส่วน function ลง sandbox (ไม่รัน dispatch, ไม่แตะ bundle จริง)
# ตั้งใจใส่ช่องไฟในชื่อโฟลเดอร์เพื่อทดสอบ issue #40 ด้วย
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('aptstack test ' + [Guid]::NewGuid().ToString('N'))
$sandboxRoot = Join-Path $tmp 'bundle'
New-Item -ItemType Directory -Path $sandboxRoot -Force | Out-Null
try {
    $content = [IO.File]::ReadAllText($Src, [Text.Encoding]::UTF8)
    $marker = '# ---------------------------------------------------------------- dispatch'
    # Ordinal: culture-sensitive IndexOf จะข้าม "-" และจับคำว่า dispatch ในคอมเมนต์ param ผิด
    $idx = $content.LastIndexOf($marker, [StringComparison]::Ordinal)
    if ($idx -le 0) { throw 'dispatch marker not found' }
    $code = $content.Substring(0, $idx).Replace('$Root = $PSScriptRoot', "`$Root = '$sandboxRoot'")
    $sandbox = Join-Path $tmp 'aptstack-functions.ps1'
    # BOM จำเป็นสำหรับ Windows PowerShell 5.1 เวลา dot-source ไฟล์ UTF-8 ที่มีภาษาไทย
    [IO.File]::WriteAllText($sandbox, $code, (New-Object System.Text.UTF8Encoding($true)))
    . $sandbox
    Ensure-Dirs

    # ---- #40: Quote-Arg / Quote-ArgList ----
    CheckEq 'Quote-Arg simple' 'abc' (Quote-Arg 'abc')
    CheckEq 'Quote-Arg spaces' '"C:\my folder\my.ini"' (Quote-Arg 'C:\my folder\my.ini')
    CheckEq 'Quote-Arg embedded quote' '"a\"b c"' (Quote-Arg 'a"b c')
    # ตามกฎ CommandLineToArgvW: backslash ก่อน closing quote ต้องเพิ่มเป็น 2 เท่า
    CheckEq 'Quote-Arg trailing backslash' '"C:\my dir\\"' (Quote-Arg 'C:\my dir\')
    CheckEq 'Quote-ArgList joins' '"--defaults-file=C:\my folder\my.ini" -f "C:\my folder\httpd.conf"' `
        ((Quote-ArgList @('--defaults-file=C:\my folder\my.ini', '-f', 'C:\my folder\httpd.conf')) -join ' ')

    # ---- #43: UNC + traversal ----
    Check 'Test-AbsolutePath drive' (Test-AbsolutePath 'C:\deploy\my app')
    Check 'Test-AbsolutePath UNC' (Test-AbsolutePath '\\server\share\aptstack')
    Check 'Test-AbsolutePath relative' (-not (Test-AbsolutePath '..\other'))
    CheckEq 'Resolve-InputPath UNC' '\\server\share\aptstack' (Resolve-InputPath '\\server\share\aptstack')
    CheckEq 'Resolve-InputPath relative' (Join-Path $sandboxRoot 'dist\out') (Resolve-InputPath 'dist\out')
    $threw = $false
    try { [void](Resolve-InputPath '\\server\share\..\evil') } catch { $threw = $true }
    Check 'Guard-LocalPath blocks .. in UNC' $threw

    # ---- #44: defaults-extra-file ----
    $auth = New-MyClientArgs 'my user' 'pa ss "q"' 'test'
    $cnf = $auth.Cnf
    try {
        $txt = [IO.File]::ReadAllText($cnf)
        Check 'defaults-extra-file first arg' ($auth.Args[0] -eq "--defaults-extra-file=$cnf")
        Check 'defaults-extra-file has [client]' ($txt -match '^\[client\]')
        Check 'defaults-extra-file stores user/pass with spaces' ($txt -match 'user=my user' -and $txt -match 'password=pa ss "q"')
        if ($IsWindows -or $env:OS -eq 'Windows_NT') {
            $acl = (& icacls.exe $cnf) -join ' '
            Check 'defaults-extra-file ACL owner only' ($acl -match ':\(F\)' -and $acl -notmatch 'BUILTIN\\Users|Everyone')
        }
    } finally { Remove-MyDefaultsFile $cnf }
    Check 'defaults-extra-file removed' (-not (Test-Path $cnf))

    # ---- #41: clone app manifest version ----
    CheckEq 'Get-VersionFromName todo-1.2.1' '1.2.1' (Get-VersionFromName 'todo-1.2.1')
    CheckEq 'Get-VersionFromName plain' '' (Get-VersionFromName 'my-app')
    $srcApp = Join-Path $Script:P.Versions 'todo-1.2.0'
    New-Item -ItemType Directory -Path $srcApp -Force | Out-Null
    [IO.File]::WriteAllText((Join-Path $srcApp 'index.php'), '<?php echo "ok";')
    Set-AppMeta $srcApp 'todo' '1.2.0'
    function Confirm-Action { return $true }
    Cmd-Clone 'app' 'todo-1.2.0' 'todo-1.2.1' | Out-Null
    $meta = Get-AppMeta (Join-Path $Script:P.Versions 'todo-1.2.1')
    CheckEq 'clone app family inherited' 'todo' $meta.Family
    CheckEq 'clone app version is number, not folder name' '1.2.1' $meta.Version

    # ---- #42: clone mysql next name checks data\ ----
    $occupied = Join-Path $Script:P.Data '11.4.14'
    New-Item -ItemType Directory -Path $occupied -Force | Out-Null
    CheckEq 'Get-NextAppName uses data root' '11.4.15' (Get-NextAppName '11.4.13' $Script:P.Data)
    CheckEq 'Get-NextAppName uses versions root by default' '11.4.14' (Get-NextAppName '11.4.13')

    # ---- #45: SHA256 verification helpers ----
    $dummy = Join-Path $tmp 'php-test.zip'
    [IO.File]::WriteAllText($dummy, 'zip-bytes')
    $sha = Get-FileSha256Hex $dummy
    Check 'Get-FileSha256Hex length 64' ($sha -match '^[0-9a-f]{64}$')
    $fixtureSum = "$sha *php-8.3.36-Win32-vs16-x64.zip`r`n"
    $fixtureCdx = @{ metadata = @{ component = @{ hashes = @(@{ alg = 'SHA-256'; content = $sha }) } } } | ConvertTo-Json -Depth 5
    function Get-WebText([string]$Uri) {
        if ($Uri -like '*sha256sum.txt') { return $script:fixtureSum }
        if ($Uri -like '*.cdx.json') { return $script:fixtureCdx }
        return $null
    }
    CheckEq 'Get-ExpectedPhpSha256 from sha256sum.txt' $sha `
        (Get-ExpectedPhpSha256 'https://windows.php.net/downloads/releases/php-8.3.36-Win32-vs16-x64.zip' $dummy)
    $script:fixtureSum = $null
    CheckEq 'Get-ExpectedPhpSha256 from CycloneDX SBOM' $sha `
        (Get-ExpectedPhpSha256 'https://windows.php.net/downloads/releases/archives/php-8.3.36-Win32-vs16-x64.zip' $dummy)
    if ($Live) {
        $realUrl = 'https://windows.php.net/downloads/releases/archives/php-8.3.36-Win32-vs16-x64.zip'
        $realWant = Get-ExpectedPhpSha256 $realUrl $dummy
        Check 'Live upstream SHA256 available' ([bool]$realWant)
    }

    # ---- #45: Cmd-Migrate E2E (mock binaries/processes) ----
    foreach ($eng in @('11.4.13', '11.4.14')) {
        $d = Join-Path $Script:P.MySqlRoot $eng
        New-Item -ItemType Directory -Path (Join-Path $d 'bin') -Force | Out-Null
        foreach ($exe in @('mariadb-dump.exe', 'mariadb.exe')) {
            [IO.File]::WriteAllText((Join-Path $d "bin\$exe"), 'fake')
        }
    }
    $dbPass = 'pa ss with spaces'
    Save-Config ([pscustomobject]@{
        php = '8.3.36'; apache = ''; mysql = '11.4.13'; app = 'todo-1.2.0'; appAlias = 'app'
        httpPort = 8077; httpsPort = 8443; dbPort = 3307; dbUser = 'root'; dbPass = $dbPass
        dbMode = 'internal'; webMode = 'auto'; httpsEnabled = $false; bindAddress = '127.0.0.1'
    })
    $script:migCalls = @()
    function Test-PortUp([int]$Port) { return $true }
    function Test-PortFree([int]$Port) { return $false }
    function Resolve-MySql([string]$wanted) {
        if (-not $wanted) { $wanted = (Get-Config).mysql }
        return [pscustomobject]@{ Name = "$wanted"; Version = "$wanted"; Dir = (Join-Path $Script:P.MySqlRoot $wanted) }
    }
    function Get-DataDir($hit) { return Join-Path $Script:P.Data $hit.Name }
    function Stop-Db { $script:migCalls += 'stop'; return $true }
    function Start-Db($cfg) { $script:migCalls += 'start'; return $true }
    function Cmd-Status { }
    function Start-Process {
        param([string]$FilePath, [string[]]$ArgumentList, [string]$RedirectStandardOutput, [string]$RedirectStandardInput,
              [string]$RedirectStandardError, [switch]$Wait, [switch]$PassThru, [switch]$NoNewWindow)
        $script:migCalls += [pscustomobject]@{ Exe = $FilePath; Args = @($ArgumentList); Out = $RedirectStandardOutput; In = $RedirectStandardInput }
        if ($RedirectStandardOutput -and $RedirectStandardOutput -like '*migrate-*.sql') {
            [IO.File]::WriteAllText($RedirectStandardOutput, ('-- dump' + ('x' * 300)))
        }
        return [pscustomobject]@{ ExitCode = 0 }
    }
    Cmd-Migrate 'mysql' '11.4.14' | Out-Null
    $dumps = @($script:migCalls | Where-Object { $_ -is [pscustomobject] -and $_.Out -like '*migrate-*.sql' })
    $restores = @($script:migCalls | Where-Object { $_ -is [pscustomobject] -and $_.In -like '*migrate-*.sql' })
    Check 'migrate: dump + restore executed' ($dumps.Count -eq 1 -and $restores.Count -eq 1)
    Check 'migrate: stop + start executed' (($script:migCalls | Where-Object { $_ -eq 'stop' }).Count -eq 1 -and ($script:migCalls | Where-Object { $_ -eq 'start' }).Count -eq 1)
    CheckEq 'migrate: config switched to target' '11.4.14' (Get-Config).mysql
    $allArgs = @($dumps.Args) + @($restores.Args)
    Check 'migrate: no -p<password> in argv' (-not (@($allArgs | Where-Object { "$_" -match '^-p\S' })).Count)
    Check 'migrate: password not in argv' (-not (@($allArgs | Where-Object { "$_" -like "*$dbPass*" })).Count)
    $cnfArgs = @($allArgs | Where-Object { "$_" -match '^"?--defaults-extra-file=' })
    Check 'migrate: --defaults-extra-file used for both dump and restore' ($cnfArgs.Count -eq 2)
    $cnfFiles = @($cnfArgs | ForEach-Object { "$_" -replace '^"?--defaults-extra-file=', '' -replace '"$', '' })
    Check 'migrate: temp credential files cleaned up' (@($cnfFiles | Where-Object { Test-Path $_ }).Count -eq 0)
    Check 'migrate: quoted defaults-file arg with spaces' (@($cnfArgs | Where-Object { "$_" -match '^"--defaults-extra-file=.*"$' }).Count -eq 2)

    # ---- #12: zip-slip ----
    Add-Type -AssemblyName System.IO.Compression
    $badZip = Join-Path $tmp 'evil.zip'
    $fs = [IO.File]::Create($badZip)
    try {
        $z = New-Object System.IO.Compression.ZipArchive($fs, [IO.Compression.ZipArchiveMode]::Create, $true)
        try { [void]$z.CreateEntry('../outside.txt') } finally { $z.Dispose() }
    } finally { $fs.Dispose() }
    $slipThrew = $false
    try { Assert-ZipSafe $badZip $sandboxRoot } catch { $slipThrew = $true }
    Check 'Assert-ZipSafe rejects .. entry' $slipThrew
    $okZip = Join-Path $tmp 'good.zip'
    $fs = [IO.File]::Create($okZip)
    try {
        $z = New-Object System.IO.Compression.ZipArchive($fs, [IO.Compression.ZipArchiveMode]::Create, $true)
        try { [void]$z.CreateEntry('app/index.php') } finally { $z.Dispose() }
    } finally { $fs.Dispose() }
    $okThrew = $false
    try { Assert-ZipSafe $okZip $sandboxRoot } catch { $okThrew = $true }
    Check 'Assert-ZipSafe accepts safe entry' (-not $okThrew)

    # ---- #13: vhosts.json custom port emits Listen ----
    $vDir = Join-Path $Script:P.Versions 'hello-1.0.0'
    New-Item -ItemType Directory -Path $vDir -Force | Out-Null
    [IO.File]::WriteAllText((Join-Path $vDir 'index.php'), '<?php')
    [IO.File]::WriteAllText((Join-Path $Script:P.ConfigDir 'vhosts.json'),
        '[{"host":"demo.local","app":"hello-1.0.0","port":8099}]')
    $snippet = Get-VhostsSnippet ([pscustomobject]@{ httpPort = 8077; httpsPort = 8443; httpsEnabled = $false; app = 'hello-1.0.0' })
    Check 'Get-VhostsSnippet emits Listen for custom port' ($snippet -match '(?m)^Listen 127\.0\.0\.1:8099\s*$')
    Check 'Get-VhostsSnippet emits VirtualHost for custom port' ($snippet -match '<VirtualHost \*:8099>')

    # ---- #14: update backup covers templates\ ----
    $tplDir = Join-Path $sandboxRoot 'templates'
    New-Item -ItemType Directory -Path $tplDir -Force | Out-Null
    [IO.File]::WriteAllText((Join-Path $tplDir 'php-hardening.ini'), 'short_open_tag = Off')
    $bakDir = Join-Path $sandboxRoot 'logs\update-bak-test'
    $nBak = Backup-UpdateTree $bakDir
    Check 'Backup-UpdateTree includes customized template' `
        ((Test-Path (Join-Path $bakDir 'templates\php-hardening.ini')) -and $nBak -ge 1)
}
finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host ''
Write-Host ("RESULT: PASS={0} FAIL={1} TOTAL_FAIL={2}" -f $pass, $fail, $fail) -ForegroundColor $(if ($fail -eq 0) { 'Green' } else { 'Red' })
if ($fail -gt 0) { exit 1 }
