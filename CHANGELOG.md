# Changelog

## 1.4.2 — 2026-12-28

### Fixed — audit issues #21-#45

- **Security (#21-#25)**: escaped PHP literals in generated phpMyAdmin config; stopped recording DB
  passwords in `record`/`play`; hardened `Guard-Name` (control chars, Windows device names);
  validated SQL identifiers in `Get-DatabaseTables`; fixed sibling-directory path-prefix bypass
  (`C:\aptstack2`).
- **Web console (#26-#27)**: throw `RuntimeException` objects instead of strings under PHP 8;
  create `config\sessions` before `session_start()` so the CSRF token stays stable.
- **Config / CLI (#28-#30)**: validate port range 1–65535; quote/spaces-safe `record`/`play`
  including the 4th `httpsPort` argument; `Test-PortUp` now calls `EndConnect` on timeout.
- **Download / paths (#31-#34)**: index dump filenames per step + `utf8mb4`; correct VS17 compiler
  for PHP 8.4/8.5; bracket IPv6 `::1` for Apache `Listen` and PHP `-S`; reject aptstack bundle
  root as `add app` source.
- **Stability (#35-#38)**: ignore non-numeric PID files; recreate missing `www\app` junction on
  `Switch-App`; add Git for Windows to `PATH` when running as a service; strict `[version]::TryParse`
  in `Test-VersionNewer`.
- **Docs (#39)**: UseCase diagram (`docs/diagrams/usecase.svg`, `.dot`, `.mmd`).
- **Spaces & credentials (#40, #44)**: `Quote-Arg` / `Quote-ArgList` for every
  `Start-Process -ArgumentList` call; MySQL clients now use a user-only `--defaults-extra-file`
  instead of `-p<password>` in the process list.
- **Clone / UNC (#41-#43)**: `.aptstack-version` stores the numeric version, not the folder name;
  `clone mysql` auto-names against `data\` (and fixes numeric version bump); UNC paths accepted
  with `..` traversal still blocked.
- **Verification (#45)**: `add php <version>` automatically checks SHA256 against official
  `sha256sum.txt` / CycloneDX SBOM; added `tests\test_all.ps1` including a mock E2E of
  `migrate mysql` (dump -> stop -> switch -> start -> restore).

### Fixed — earlier audit issues #5-#18 (remaining)

- **#5 service account** — `service.ps1 install` warns loudly about LocalSystem and accepts
  `-ServiceUser` (`aptstack service install <DOMAIN\User>`), prompting a `SecureString` password
  and installing via `New-Service -Credential` (no PAT/password in `sc.exe` argv).
- **#6 watchdog + DB supervision** — unexpected runner exit sets `ExitCode=1` and exits the
  service process so SCM failure actions fire; `service-run` now restarts a dead MariaDB too.
- **#7 safe service shutdown** — `AptStackService.cs` parses `stack.json` with regex key match,
  calls `RequestAdditionalTime()`, and only terminates owned processes inside the bundle
  (via `-EncodedCommand`), never unrelated apps listening on the same port.
- **#8 console auth** — optional `consolePass` in `config\stack.json` enables HTTP Basic auth
  (in addition to the PHP security floor and CSRF token).
- **#9 sysinfo sample** — loopback-only gate; IP/subnet/DNS and `SHOW DATABASES` gated behind
  explicit `"sysinfoFull": true` / `APTSTACK_SYSINFO_FULL=1`.
- **#10 push-github.ps1** — `git -c url.<auth>.insteadOf=... push` so the PAT never enters
  `.git/config`, even when the push fails.
- **#12 zip safety** — `Assert-ZipSafe` rejects zip-slip entries in `add`/`Expand-AndFlatten`
  and `tools/make-deploy-diff.ps1`; picker only offers `.zip` and `Guard-Name` + resolved
  destination check applied to `add app`.
- **#13 vhosts port** — emits matching `Listen <bind>:<port>` for custom vhost ports.
- **#14 update backup** — `Backup-UpdateTree` backs up all root files and `docs\`, `examples\`,
  `service\`, `templates\`, `tools\`, `tests\` before overwriting.
- **#15 hardening defaults** — `cgi.fix_pathinfo=0`, Xdebug 2/3 off, TLS protocol/cipher floor,
  user-only `--defaults-extra-file` in `db_manager.go`, deploy-diff excludes secret paths and
  hard-fails on `config\stack.json`, random DB password in `setup.ps1`.
- **#18 docs** — reconciled `SECURITY.md` / `audit.md` mod_php and advisory references.

### Added

- `tests/test_all.ps1` — 40 checks (plus `-Live` upstream SHA256 check), runs on Windows
  PowerShell 5.1 and PowerShell 7.

## 1.4.1 — 2026-12-14

### Fixed — issue #11 (blocked the cross-version PHP test flow)

- `Invoke-HttpProbe` no longer treats every HTTP response as healthy. 2xx/3xx (and 401/403,
  which only mean "login required") are still healthy, but **404/5xx are now unhealthy**:
  `Wait-Healthy`, `start`, `restart` and `doctor` report the status code instead of a green
  "OK". A PHP fatal error on the newly selected PHP version is therefore visible immediately.
- Added `Get-ProbeHealth` as the single source of truth for this classification.

## 1.4.0 — 2026-12-14

### Fixed — audit issues #1-#4, #8, #16, #17

- **#1 rollback** — `use -` only restored the app, while docs taught it as PHP rollback. Added
  `use php -`, `use mysql -`, `use apache -`; bare `use php` now toggles back to `phpPrev`.
  Help text and handbooks updated.
- **#2 switch safety** — switch commands now check the restart result and restore the previous
  config on failure instead of silently leaving the stack down. `Switch-Apache` validates that
  the active PHP is Thread Safe (mod_php) *before* changing `webMode`; `Switch-App` returns early
  when the version is already active; the script-level `-NoRestart` flag is now forwarded.
- **#3 `doctor`** — no longer crashes when `config\php.ini` is missing or has no `memory_limit`
  line (common right after `use php` and before the first `start`).
- **#4 network exposure** — Apache and HTTPS now bind `127.0.0.1` and use `Require local` by
  default. Exposing the stack to the LAN now requires an explicit `aptstack config bind 0.0.0.0`
  (or a template edit) plus firewall/auth, and `SECURITY.md` / `audit.md` were corrected to match reality.
- **#8 web console** — enforces the same PHP security floor as `doctor` (8.2.35 / 8.3.36 /
  8.4.27 / 8.5.12; EOL <= 8.1 rejected), so a single POST can no longer downgrade to a
  vulnerable PHP. Command execution also works when the bundle path contains spaces.
- **#16 documentation** — added `docs/PHP-SWITCH-TEST.md`: a full workflow for testing one app
  across two PHP versions (backup, add with the correct zip, switch, doctor, extension check,
  composer/base_url checks, one-command rollback).
- **#17 MySQL switching** — `use mysql <ver>` now warns loudly that the new engine starts with an
  empty datadir; docs give the data-preserving path `backup` -> `migrate mysql <ver>`.

### Added — production ports

- **`aptstack config bind <127.0.0.1|0.0.0.0>`** (aliases `local` / `all`) — sets the new `bindAddress`
  key (default `127.0.0.1`). `0.0.0.0` makes the web server listen on every interface; apply with
  `aptstack restart`. Network exposure is now an explicit operator choice (firewall/auth are the
  operator's responsibility).
- **`aptstack config port <httpPort> <dbPort> <httpsPort>`** — now honors the **third** value
  (`httpsPort`); production example `aptstack config port 80 3306 443`. Ports below 1024 require
  administrator rights on Windows; the CLI warns when not elevated.
- **`aptstack doctor`** — now reports the bind address and warns when it is `0.0.0.0`.
- Generated Apache config uses `{{BIND}}` / `{{REQUIRE}}`: loopback emits `Require local`,
  `0.0.0.0` emits `Require all granted`.

### Changed

- Default web/HTTPS bind is loopback-only. Review `templates/httpd.conf.tpl` and
  `templates/ssl.conf.tpl` before exposing to a network.
- `VERSION` bumped to `1.4.0`.

### Still open

Issues #5-#7, #9-#12, #14-#15 and #18 remain open: service privileges/watchdog, sysinfo sample
exposure, zip/path validation, update backups, hardening defaults and stale docs. Issue #20
(nginx reverse proxy) is a roadmap enhancement and is not part of this release.

## 1.3.9 — 2026-11-11

### Added

- **`aptstack clone` UX** — เมนู interactive: เลือก app ต้นทาง + ประเภท clone (app/mysql) พร้อม preview ชื่อเวอร์ชันถัดไป (`Get-NextAppName`)
- **`aptstack clone-tree` / lineage** — รายงานสายสัมพันธ์ clone/import ระหว่าง app versions (`Get-CloneLineage`, `Cmd-CloneTree`, `Cmd-ReportClone`)
- **`tools\db_manager`** — helper Go สำหรับจัดการ database (source + README)
- **`DEPLOY.txt` / `VERSIONS.txt`** — คู่มือ deploy offline + ตัวอย่างรายงาน version ของชุด deploy

### Changed

- **`Invoke-MysqlImportFile`** — บังคับ `USE` / `CREATE DATABASE` ให้ชี้ destination ตอน import dump ที่มีชื่อ DB ต้นทางต่างออกไป
- **`www\app` origin discovery** — ค้นหาต้นทาง app ได้กว้างขึ้น (รวมตัวอย่างใน examples)

### Security

- กัน `*.sql.zip` + `tools\db_manager/*.exe` ไม่ให้หลุดขึ้น repo (runtime dump / binary)
## 1.3.8 — 2026-11-08

### Added

- **`aptstack version`** (alias: `ver` · flag: **`-v` / `-Version`**) — เวอร์ชันแพ็กเกจสั้น
  (version + root + _hint `update check` — ใช้ใน script/CI ได้)
- **`aptstack info`** — สรุป bundle: root/repo/release URL · git head (ถ้ามี) ·
  app ที่ใช้ + สถานะ junction `www\app` · รายชื่อ php/apache/mysql ที่ติดตั้ง ·
  พอร์ต + webMode/dbMode · คำสั่งถัดไป (doctor/update/status)
- `-v` เดิมชน parameter `-Value` ของ PowerShell → alias บน `VersionFlag` รับก่อน

## 1.3.7 — 2026-11-04

### Added

- **`aptstack update`** (alias: `upgrade`) — อัปเดตโค้ดจาก GitHub คล้าย `apt-get update`
  - **release zip + SHA256** (หลัก): ดึง release ล่าสุดจาก GitHub API → ตรวจ `.sha256` →
    แตก → copy **เฉพาะโค้ด** (ps1/cmd/md/templates/docs/tools/…) — **ไม่แตะ** config/data/versions/stack/downloads/logs/www junction
  - **`git pull --ff-only`** (ถ้ามี `.git` + origin = aptstack): ตรวจ dirty tree ก่อน · fetch origin/main
  - **`aptstack update check`** — ดู local vs release vs main อย่างเดียว (ไม่เขียนไฟล์)
  - **`update zip` / `update git` / `update force`** — บังคับวิธี / ข้ามตรวจเวอร์ชัน
  - backup โค้ดเดิม (`aptstack.ps1`/VERSION/…) ไว้ `logs\update-bak-*` ก่อนเขียนทับ
  - ไม่มี release → fallback branch zip ของ `main` (แจ้งว่าไม่มี checksum)

### Fixed

- **`www\<appAlias>` ต้องเป็น junction เท่านั้น** — หลัง copy จากโฟลเดอร์อื่น
  (`aptstack import <old-root>`) ถ้าปลายทางมี `www\app` เป็น **โฟลเดอร์ธรรมดา**
  (copy ทับ / ไม่รักษา junction) → **web จะ 404/500** และสลับเวอร์ชันไม่ได้
  - **`import`**: ตรวจหลังย้ายเสร็จ → เตือน + ยืนยันลบโฟลเดอร์ธรรมดา แล้วสร้าง junction ใหม่
  - **`doctor`**: ตรวจ/ซ่อมเอง — โฟลเดอร์**ว่าง**ลบอัตโนมัติ (ปลอดภัย) ·
    โฟลเดอร์**มีไฟล์**เตือน + ยืนยันก่อนลบ · junction ชี้เป้าตาย → สร้างใหม่จาก config
  - ไม่ต้องลบ `www\app` มืออีกต่อไป (ยัง declined อยู่ = doctor นับเป็นจุดต้องแก้)

## 1.3.6 — 2026-11-03

### Added

- **`aptstack diff [app] [out]`** — เทียบต้นทาง (`.aptstack-source`) vs `versions\<app>` → เฉพาะไฟล์ที่ต่าง
  · เมนูเลือก app + output · แสดง origin path/สถานะ · เรียก `tools\make-deploy-diff.ps1`
  · ต่างจาก `aptstack dist` = copy ทั้งก้อน (ดู help: `dist` vs `diff`)
- **`aptstack import-origin`** (alias: `origin`) — แสดงต้นทาง import ของทุก app + binary (group + OK/MISS)
- **`aptstack db-list`** — ชื่อ database + user ทั้งหมด (สั้น)
- **`aptstack list`** — เพิ่มส่วน Database content: ชื่อ DB + DB users ทั้งหมด
- **`aptstack db list`** — เพิ่มรายการ user (`mysql.user`) ต่อท้ายรายงานขนาด
- **`tools\make-deploy-diff.ps1`** / **`tools\show-app-lineage.ps1`** — deploy-diff + app lineage HTML
- **`LICENSE`** — MIT (ใช้เชิงพาณิชย์ได้)

### Changed

- help แยกชัด **dist vs diff** (copy ทั้งก้อน vs เฉพาะ patch)
- BOM UTF-8 คงไว้ใน `aptstack.ps1` (กัน parse เพี้ยนบน PS 5.1)

## 1.3.4 — 2026-10-24

### Added

- **`aptstack record start|stop|status`** + **`aptstack play <file.ps1>`**
  - บันทึกคำสั่ง (use/start/stop/...) เป็น `scripts\*.ps1` แล้วรันซ้ำได้ (แบบ docker script)
- **`aptstack add pma [ver|latest|url|zip]`** — ติดตั้ง/เปลี่ยน phpMyAdmin → `www\phpmyadmin`
  · generate `config.inc.php` จาก `stack.json` · backup ของเดิมอัตโนมัติ
  · **`aptstack list --available pma`** ดูเวอร์ชันที่โหลดได้
- **`aptstack report`** มีหัวข้อ Database (ก้อน/tables/MB)
- **`aptstack report db [name]`** — inventory database + ตารางใน db + ขนาด datadir/dumps/รวมดิสก์

## 1.3.3 — 2026-10-24

### Added

- **`aptstack import <file.sql|.sql.zip> [dbname]`** — import dump เข้า database
  · สร้าง DB ให้ (`CREATE DATABASE IF NOT EXISTS`) · แตก `.sql.zip` ให้เอง
  · ถ้าไฟล์มี `USE อื่น` / `CREATE DATABASE` อื่น → **บังคับชื่อปลายทาง** (กันลงผิด db)
  · import ผ่าน stdin file (ไม่ pipe) → ตัวหนังสือไทยไม่กลายเป็น `???`
  · verify หลัง import: ต้องเห็นตารางจริงใน db ปลายทาง
  · ต้นแบบ: [db_manager.go](https://github.com/tps2015gh/win-devops-toolkit-2026/blob/main/db_manager.go)
- **`aptstack shorttag [on|off]`** — short_open_tag สำหรับแอป CI3 / โค้ด `<?` เก่า
  · default = On · `start`/`doctor` โชว์สถานะตั้งแต่แรก

## 1.3.2 — 2026-10-23

### Added

- **`aptstack shorttag [on|off]`** — เปิด/ปิด `short_open_tag` ให้แอป CodeIgniter 3 / โค้ด `<?` เก่า
  · **default = On** ใน `templates\php-hardening.ini` · regenerate `config\php.ini` ให้เอง
  · `start` / `doctor` โชว์สถานะ short_open_tag ตั้งแต่แรก กันลืม (แอป CI3 พังแบบ Unclosed brace)

## 1.3.1 — 2026-10-23

### Added

- **`aptstack ports`** — ดูพอร์ตของ stack (HTTP/HTTPS/MySQL) พร้อม **เจ้าของ exe** (PID + path + โฟลเดอร์)
  แยก mark `[ours]` / `[bundle]` / `[other]` → รู้ทันทีว่า port โดนจองโดย program ของ bundle ไหน
- **`aptstack stop <port>`** — หยุด process ที่จองพอร์ตนั้น · โชว์ exe path ก่อน ·
  ถ้า **ไม่ใช่ของ bundle นี้** จะถามยืนยันก่อนเสมอ
- `status` + ข้อความเตือนตอน `start`/`doctor` โชว์ path ของ program ที่จอง port ด้วย

## 1.3.0 — 2026-10-23

คำสั่งจัดการ version/ข้อมูล + รายงานสถานะ + พื้นที่ดิสก์ + ไดอะแกรม + เอกสารแกนกลาง

### Added

- **`aptstack run`** — dev console: start + ค้างหน้าจอ กด Ctrl+C หยุด (**ไม่ต้อง register service**)
- **`aptstack size`** — ตารางพื้นที่ทุกโฟลเดอร์ + breakdown รายตัว (versions/stack/data)
  + **เตือน bundle บวม / disk ใกล้เต็ม** (version>200MB, dumps>100MB, downloads/ชุด deploy ค้าง, free<10GB)
- **`aptstack report`** มีหัวข้อ "พื้นที่/การบวมของดิสก์" แบบพิมพ์ได้ (แทน 3 แถวเดิม)
- **`aptstack dist <app> [out] [nostack]`** — สร้างชุด deploy copy-paste
  (`dist_paste\<app>\` มี **VERSIONS.txt** รายงาน version + **DEPLOY.txt** ขั้นตอน)
- **`aptstack git init|status|clear`** — git ของ bundle บน server (track เฉพาะ scripts/docs)
- **app family manifest** — `versions\<name>\.aptstack-version` (family/version)
  → `list`/`size`/`report` แสดง `[todo] todo-app` vs `[todo] todo-1.1` รู้ทันทีว่า app เดียวกัน
  · `clone` สืบทอด family อัตโนมัติ
- **ไดอะแกรม**: `docs/diagrams.md` (Mermaid) + `docs/diagrams/*.svg` 5 ภาพ (vector เล็ก ~5KB)
- **`docs/คู่มือ.md` ข้อ 7b — โหมด dev vs production** (ไม่ใช้ nginx · dev ไม่ต้อง service ·
  production รัน manual ก่อนแล้ว `service install` ทีหลัง)
- แผ่นจำ (cheat sheet) ใน README-TH
- **`aptstack report`** (รุ่นก่อนหน้า) — หน้า HTML สรุปสถานะทั้งหมด (probe, checks ✓/!/✗,
  เวอร์ชัน, config, vhost, พื้นที่) พิมพ์ได้เลย (Ctrl+P A4)
- **`aptstack clone app <จาก> <เป็น>`** — ก้อปปี้โค้ด app (ยังไม่สลับให้ → `use` เอง · DB ใช้ตัวเดิม)
- **`aptstack clone mysql <จาก> <เป็น>`** — คัดลอก datadir (บังคับ `stop` ก่อน + ยืนยัน)
- **`aptstack remove app|php|apache|mysql <ชื่อ> [data]`** — ลบพร้อมแจ้งเตือน+ยืนยัน ·
  ปฏิเสธตัวที่ active · กัน path traversal · datadir ต้องพิมพ์ `DELETE` (2 ชั้น)
- **`aptstack migrate mysql <ใหม่>`** — โยกข้อมูลไป engine ใหม่ (dump → switch → restore)
- **`-h` / `-?` / `--help`** → โชว์ help
- **`aptstack add apache <version>`** — ใส่แค่เลขเวอร์ชัน (เช่น `2.4.69` หรือ `latest`) ระบบไป
  **scrape หน้า Apache Lounge** แล้วเติม URL + โหลด + ติดตั้งให้ในคำสั่งเดียว
  · ข้อจำกัด: Lounge เก็บ **เฉพาะ build ล่าสุด** และชื่อไฟล์มีเลข build
  (`httpd-2.4.69-261002-Win64-VS18.zip`) → เวอร์ชันเก่าที่เลิกแล้วต้องส่ง URL เต็ม/path เอง
- **`aptstack list --available [php|mysql|apache]`** — ดูรายการเวอร์ชันที่ *ยังโหลดได้* จากเว็บทางการ
  (windows.php.net releases+archives · archive.mariadb.org · Apache Lounge) แสดง **ตัวใหม่สุดต่อสาขา**
  พร้อมแท็กผ่าน/ไม่ผ่านช่องโหว่ RCE (ใช้ `Get-PhpRisk` เดิม) + `* มีในเครื่องแล้ว`
  · ไม่มี kind = โชว์ครบทั้ง 3 · รับทั้ง `--available` กับ `available` (ต้อง declare switch ใน param
  เพราะ PS โยน parameter binding error ก่อนถึง dispatch เหมือนเคส `-h`)
- **Web console** `www/aptstack-console/` (localhost only) — start/stop/status/doctor/list/size/
  samples/seed/report/logs + switch app/PHP จากเบราว์เซอร์ · IP gate + CSRF + command whitelist
  · dangerous cmds (remove/clone/migrate/service/tls import) ใช้ CLI เท่านั้น
  · per-app URL aliases `/app/` `/todo-app/` `/sysinfo-app/` บน listener เดียว
  · screenshot: `docs/screenshots/console.png` · เอกสาร: คู่มือ.md §7c, README-TH, README
- เอกสารแกนกลาง: **`ai.md`** · **`concept.md`** · **`soul.md`** · **`review.md`** · **`audit.md`**

### Fixed

- **`Start-Db`: MariaDB datadir init พัง** — เคยเรียก `mysqld --initialize-insecure` ซึ่งเป็น
  ของ MySQL เท่านั้น → MariaDB ตอบ `unknown option` exit 2 (เจอตอน `migrate` ไป engine ใหม่)
  · ตอนนี้ใช้ `mysql_install_db.exe -d<datadir> -p<password>` ถ้ามี (MariaDB) และ fallback
  `--initialize-insecure` เฉพาะ MySQL · datadir ที่ init ค้างจะถูกล้างก่อน
  · **ทดสอบ end-to-end แล้ว**: `migrate mysql 11.4.13 → 10.11.19` dump/restore ครบ
    (`aptstack_demo`: greetings 3 · todo_items 18) แล้ว `use mysql 11.4.13` rollback ได้

- 🔴 **`.cmd`/`.bat` เป็น LF** → cmd พิมพ์ `'-' is not recognized` ทุกครั้ง → แปลงเป็น CRLF
- `report`: nested function ใช้ `$script:` ผิด scope → `op_Addition` error
- `Confirm-Action`: อ่านคำตอบจาก stdin เมื่อ piped (`echo y | ...`) ได้แล้ว
- prompt แสดงก่อนอ่านคำตอบเสมอ
- `dist <app> <outRoot>`: path สัมพัทธ์ถูก resolve จาก CWD (ผิด) → แก้ให้เป็น root ของ bundle
- `git init`: git เขียน warning ลง stderr → EAP=Stop โยน exception → กด EAP Continue
- `service install`: ตรวจพอร์ตถูกจอง (manual ยังรันอยู่) → เตือน/ถามก่อนติดตั้ง
- `size`: drive free ไม่ขึ้น (Get-PSDrive ต้องตัด `:` ออกจาก drive name)
- `add mysql latest` / `add apache latest`: ค่า default `8.3.36` ของ PHP ถูก apply กับ **ทุก kind**
  → สร้าง URL ผิด (`mariadb-8.3.36-...`) · ย้าย default เข้า branch `php` · `latest` ของ MariaDB
  ตอนนี้ตอบกลับชัดเจนว่าต้องระบุเลขเวอร์ชัน
- **ดาวน์โหลดจาก `apachelounge.com` ล้มเหลว** บน PS5.1 (`Invoke-WebRequest` = "Operation is not
  valid due to the current state of the object") → **fallback ไป `curl.exe`** ทั้งตอน fetch หน้า
  และตอนโหลด zip (ไม่มี stream redirection → ไม่ชน NativeCommandError กับ `EAP=Stop`)
- **release zip ไม่มีโฟลเดอร์บนสุด** → แตกแล้วไฟล์กระจายลง drive (แต่คู่มือสอน `tar -xf ... -C D:\`
  ตามด้วย `cd /d D:\aptstack`) → `make-release.ps1` เพิ่ม `--prefix=aptstack/` ให้แตกได้เป็น
  `D:\aptstack\` ตรงตามทุกคู่มือ · อัปเดตชื่อ zip ใน SCENARIO/OFFLINE-DEPLOY เป็น 1.3.0

---

## 1.2.0 — 2026-10-22

ตัวอย่างแอป + คู่มือ scenario + ติดตั้ง PHP อัตโนมัติ

### Added

- **ตัวอย่างแอปเพิ่ม 2 ตัว** (รวม 3) ติดตั้งด้วย `aptstack samples`
  - `todo-app` — Todolist CRUD ใช้ database จริง (ตาราง `todo_items` ใน `examples/seed.sql`)
  - `sysinfo-app` — inventory เครื่องคร่าว ๆ: hostname/OS/uptime, **IPv4/subnet/gateway/DNS**
    (นับ hosts จาก subnet mask), CPU/cores/threads, RAM, disk free, PHP/Apache/DB version
    (ใช้ `ipconfig` + **PowerShell CIM** — ไม่ใช้ `wmic` ที่ถูกถอดออกจาก Win11 24H2)
- **`aptstack add php <version>`** — ใส่แค่เลขเวอร์ชัน (หรือ `latest`) ระบบเติม URL ทางการเอง
  (releases → fallback archives) แล้ว **โหลด + แตก + ติดตั้ง** ให้ในคำสั่งเดียว
  · `add mysql <version>` ทำได้เช่นกัน (archive.mariadb.org)
- **บันทึก + แสดงแหล่งที่มา** — ทุกครั้งที่ `add` จะเขียน `.aptstack-source` ไว้ในโฟลเดอร์นั้น
  แล้ว `aptstack list` แสดงบรรทัด `from: <url>` → copy ไปโหลดเองภายหลังได้
- **`aptstack samples`** — ติดตั้งตัวอย่างทั้งหมดใน `examples\` (ข้ามตัวที่มีแล้ว)
  · `init` เรียกให้อัตโนมัติเมื่อ `versions\` ยังว่าง
- **`docs/SCENARIO.md`** — walkthrough ยาว: แตก ZIP → ใส่ binary → เริ่ม → เล่น 3 แอป
  → สลับแอป → **ตั้งชื่อ version อย่างไร** → เพิ่มแอปตัวเอง → vhost/HTTPS → Service → backup
- **`aptstack list`** แสดง path เต็มของทุก app + section "โฟลเดอร์" (วาง/ลบอะไรตรงไหน)

### Fixed

- **`Start-Db`: MariaDB datadir init พัง** — เคยเรียก `mysqld --initialize-insecure` ซึ่งเป็น
  ของ MySQL เท่านั้น → MariaDB ตอบ `unknown option` exit 2 (เจอตอน `migrate` ไป engine ใหม่)
  · ตอนนี้ใช้ `mysql_install_db.exe -d<datadir> -p<password>` ถ้ามี (MariaDB) และ fallback
  `--initialize-insecure` เฉพาะ MySQL · datadir ที่ init ค้างจะถูกล้างก่อน
  · **ทดสอบ end-to-end แล้ว**: `migrate mysql 11.4.13 → 10.11.19` dump/restore ครบ
    (`aptstack_demo`: greetings 3 · todo_items 18) แล้ว `use mysql 11.4.13` rollback ได้

- `sysinfo-app`: CPU/RAM ไม่แสดงบนเครื่องที่ไม่มี `wmic` → เปลี่ยนเป็น PowerShell CIM
- seed รายงานเลขแถวสุดท้ายผิด label (มี 2 SELECT ในไฟล์เดียว)

### Docs

- `docs/คู่มือ.md` + `.html`, `README-TH.md`, `README.md` — เพิ่มตัวอย่าง 3 แอป,
  การตั้งชื่อ version, `samples`, `add php <version>`, การยืนยันว่าทุกโฟลเดอร์อยู่ใน ZIP

---

## 1.1.0 — 2026-10-22

เพิ่มฟีเจอร์ตาม `prompt02.txt` (รายการที่ devstack ยังไม่มี)

### Added

- **HTTPS / TLS** — `aptstack tls status | init | import | on | off`
  - `tls init` สร้าง self-signed cert ด้วย `openssl.exe` ที่มากับ Apache
    (ใช้ `mkcert` ถ้ามี) อายุ 365 วัน + SAN อัตโนมัติจาก `vhosts.json`
  - **ใส่ cert เข้า Trusted Root ของผู้ใช้ให้** → .NET/browser เชื่อถือ
    (การปลดด้วย `ServerCertificateValidationCallback` ใช้ไม่ได้จริงบน PS 5.1 — ทดสอบแล้ว)
  - `tls import <cert.pem> <key.pem>` รับ **SSL cert จริง** (Let's Encrypt / พาณิชย์)
  - `doctor` เช็ค cert หมดอายุ / private key / trust / probe HTTPS จริง
- **Virtual hosts** — `config\vhosts.json` → generate `<VirtualHost>` (HTTP + HTTPS)
  - ใส่ default vhost ไว้ก่อนเสมอ จึงไม่ทำให้ `http://127.0.0.1:port/` เพี้ยน
  - `doctor` ตรวจนับ + ตรวจว่า app มีอยู่จริง + บอกบรรทัด hosts file
- **`aptstack logs <apache|mysql|php|all> [จำนวนบรรทัด]`** — ดูท้ายไฟล์ + ไฮไลต์ error
- **health probe หลัง start** — แทนการรอแบบ blind:
  HTTP/HTTPS GET จริง (รายงาน 200 + ms) และ `ping` database ผ่าน client
- `examples/vhosts.sample.json`

### Fixed

- **`Start-Db`: MariaDB datadir init พัง** — เคยเรียก `mysqld --initialize-insecure` ซึ่งเป็น
  ของ MySQL เท่านั้น → MariaDB ตอบ `unknown option` exit 2 (เจอตอน `migrate` ไป engine ใหม่)
  · ตอนนี้ใช้ `mysql_install_db.exe -d<datadir> -p<password>` ถ้ามี (MariaDB) และ fallback
  `--initialize-insecure` เฉพาะ MySQL · datadir ที่ init ค้างจะถูกล้างก่อน
  · **ทดสอบ end-to-end แล้ว**: `migrate mysql 11.4.13 → 10.11.19` dump/restore ครบ
    (`aptstack_demo`: greetings 3 · todo_items 18) แล้ว `use mysql 11.4.13` rollback ได้

- 🔴 **extension โหลดไม่ได้ใต้ Apache** (`curl`/`intl`/`sodium`/`sqlite3` …)
  เพราะ Windows หา dependency DLL จาก PATH ของ process ที่โหลด → prepend PATH ของ PHP
  (ตรวจแล้ว extension ครบ 12/12 ใต้ `apache2handler`)
- `openssl.exe` ค้น config ที่ path compile-time (`C:\Apache24\conf`) → ชี้ `OPENSSL_CONF`
- `SSLSessionCache shmcb:` build นี้ฟ้อง `cache size not numerical` ทุกรูปแบบ → ตัดออก
- `doctor` false positives: เช็ค private key ผิด, flag `examples/seed.sql`, แสดงรายการ vhost ว่าง
- `push-github.ps1` สะดุดเมื่อ git เขียน progress ลง stderr (`EAP=Stop`)

### Docs

- `docs/OFFLINE-DEPLOY.md` **(ใหม่)** — แนวทาง deploy แบบ offline/intranet:
  โหลด PHP/Apache/MariaDB บนเครื่องที่มีเน็ต → ย้ายไฟล์ → `add` จาก local path
  (หรือ manual drop-in / internal mirror) + checksum + VC++ runtime + checklist
- `docs/คู่มือ.md` + `.html`: ข้อ 5a (HTTPS) และ 5b (vhosts), คำสั่ง logs/tls,
  หมายเหตุ offline ในข้อ 1 และข้อ 8
- `README.md` (EN), `README-TH.md`, `SECURITY.md`, `docs/ABOUT-TH.md`,
  `docs/เปรียบเทียบ-devstack.md` (ตารางเทียบฟีเจอร์ปรับเป็นของจริงทั้งหมด)
- ตัดชื่อ/URL ของระบบจริงที่ hardcode อยู่ในเอกสารและโค้ด ออกทั้งหมด
  (default `appAlias` เป็น `app` — ไม่มีชื่อระบบเฉพาะเจาะจงเหลือใน package)

---

## 1.0.0 — 2026-10-22

First public release. Portable PHP / MariaDB stack for Windows with
app-version switching and Windows Service install.

### Added

- **App version switching** — `versions\<ver>` + junction ที่ `www\<appAlias>`
  `aptstack use <ver>` / `use -` / `next` / `prev`
- **PHP switching** — `aptstack add php <zip|url>` + `aptstack use php <ver>` (restart ให้เอง)
- **Apache + mod_php** — `aptstack add apache <zip>` + `aptstack use apache <ver>`
  `webMode`: `auto` | `apache` | `builtin`
- **MySQL/MariaDB switching** — `aptstack add mysql <zip>` + `aptstack use mysql <ver>`
  datadir แยกต่อ version (`data\<engine>`) · `dbMode`: `internal` | `external`
  (`external` = ยืม MySQL ของ XAMPP โดยไม่ start/stop/kill ของคนอื่น)
- **Windows Service** — compile เองด้วย `csc.exe` (ไม่ต้องโหลด NSSM/WinSW)
  `aptstack service install|uninstall|start|stop|status`
- **`aptstack doctor`** — ตรวจตาม `security-php.txt` + `security-php2.txt`
  (เกณฑ์ PHP, mitigation คู่ของ PHP2Shell, path ภายใน bundle, git leak, IOC ใน log)
- **`aptstack seed`** + `examples/hello-app` + `examples/seed.sql`
  ตัวอย่างเล็กพอพิสูจน์ว่า web + PHP + database รันได้
- `aptstack backup [file]` → `data\dumps\`
- คู่มือ: `README.md`, `README-TH.md`, `SECURITY.md`, `docs/คู่มือ.md`, `docs/คู่มือ.html`

### Design

- `templates\` = ต้นฉบับ (commit) · `config\` = ค่าจริง + ของ generate (ไม่ commit)
- `stack\` = binary · `versions\` = โค้ดแอป · `data\` = database — แยกจากกัน
- `php.ini`, `my.ini`, `httpd.conf` **generate ใหม่ทุกครั้งที่ start** → copy ไปเครื่องอื่นไม่พัง
- `config/stack.json` เขียนแบบ UTF-8 ไม่มี BOM (PHP `json_decode()` คืน null ถ้ามี BOM)

### Not included (by design)

- โค้ดแอปจริง / datadir จริง / SQL dump จริง / binary (PHP, MariaDB, Apache, phpMyAdmin)
  → `.gitignore` กันไว้ + `doctor` เช็คซ้ำไม่ให้หลุดขึ้น repo สาธารณะ

