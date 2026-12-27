# aptstack — portable PHP / MariaDB / จัดการเวอร์ชันแอป สำหรับ Windows

**ไม่ต้องติดตั้ง** — copy โฟลเดอร์ไปเครื่อง server ก็ใช้ได้ · **ติดตั้งเป็น Windows Service ได้** ·
**สลับเวอร์ชันแอป / PHP ด้วยคำสั่งเดียว** แล้วย้อนกลับได้ทันที

ทำแบบ XAMPP / Laragon แต่เพิ่ม 2 อย่างที่ของเดิมไม่มี:
**สลับเวอร์ชันแอป** ได้ และ **ลง Windows Service** ได้

> คู่มือทั้งหมด:
> 🚀 **[Scenario ยาว — แตก ZIP จนใช้จริง](docs/SCENARIO.md)** ·
> [ไดอะแกรม/ภาพรวมระบบ](docs/diagrams.md) ·
> [ประวัติการพัฒนา / ไทม์ไลน์](apphistory.md) ·
> [คู่มือใช้งาน](docs/คู่มือ.md) · [คู่มือ (HTML)](docs/คู่มือ.html) ·
> [แบบ offline/intranet](docs/OFFLINE-DEPLOY.md) ·
> [เทียบกับ devstack](docs/เปรียบเทียบ-devstack.md) · [ความปลอดภัย](SECURITY.md) ·
> [ตรวจงาน / บั๊คที่เจอ](review.md) · [ตรวจความปลอดภัย](audit.md) ·
> [แนวคิด+สถาปัตยกรรม](concept.md) · [จิตวิญญาณ+เครดิต](soul.md) · [คู่มือสำหรับ AI](ai.md) ·
> [เกี่ยวกับโปรเจกต์ / เครดิต + ความเห็น](docs/ABOUT-TH.md) ·
> [README ภาษาอังกฤษ](README.md)

---

## 🧠 แผ่นจำ (จำแค่นี้ก็ใช้ได้)

| จำอะไร | ค่า |
|---|---|
| พอร์ต | web **8077** · MySQL **3307** · HTTPS **8443** |
| PHP ปลอดภัย | **8.3.36 / 8.4.27 / 8.5.12 / 8.2.35** (ต่ำกว่านี้ = ห้ามใช้) |
| โฟลเดอร์ | `stack`=binary · `versions`=โค้ดแอป · `data`=ฐานข้อมูล · `config`=ค่า |
| สลับแอป | `use <ชื่อ>` · ย้อนกลับ `use -` |
| เรียกคำสั่ง | **ต้องใช้ `aptstack.cmd`** (ห้ามเรียก `.ps1` ตรง ๆ) |
| ตรวจก่อนขึ้นจริง | `aptstack doctor` ต้องไม่มี **[ERR]** |

**5 คำสั่งที่ใช้ทุกวัน**

```cmd
aptstack list       :: มีอะไร / ใช้อันไหนอยู่
aptstack start      :: เปิด stack
aptstack use <ชื่อ> :: สลับ
aptstack doctor     :: ปลอดภัยไหม
aptstack report     :: สรุปเป็น HTML (พิมพ์ได้)
```

**deploy / ต้นทาง (1.3.6)**

```cmd
aptstack dist <app>     :: copy ทั้งก้อน → dist_paste\ (ติดตั้งใหม่)
aptstack diff [app]     :: เทียบต้นทาง vs versions\ → เฉพาะไฟล์ที่ต่าง (patch)
aptstack import-origin  :: ดูว่าแต่ละ app import มาจากไหน
aptstack db-list        :: ชื่อ DB + user ทั้งหมด (สั้น)
```

**อัปเดตโค้ดตัวเอง (1.3.7+)**

```cmd
aptstack update         :: ดึง release ใหม่จาก GitHub → patch เฉพาะโค้ด
                         :: ไม่แตะ stack\ versions\ config\ data\ (ดูหัวข้อ "อัปเดตจากเวอร์ชันเก่า")
aptstack version | -v   :: เวอร์ชันแพ็กเกจ (สั้น ใช้ใน script ได้)
aptstack info           :: root + app ที่ใช้ + php/apache/mysql ที่ติดตั้ง + พอร์ต
```

> **dist vs diff** — `dist` = เอาชุดสมบูรณ์ไปวาง server ใหม่ ·
> `diff` = เอาเฉพาะ patch ไป overwrite server เดิม (ดู `aptstack help`)

> จำไม่ได้? พิมพ์ `aptstack help` หรือ `-h` ได้ทุกเมื่อ

---

## Use Case Diagram (ใครเรียกคำสั่งอะไร)

![Use Case Diagram](docs/diagrams/usecase.svg)

Actor หลัก: **Developer/Admin (CLI)** · **SysAdmin/Deployer** · **ผู้ใช้ Web Console (`127.0.0.1`)** · **Windows SCM / Task Scheduler** · **GitHub Releases**
สีฟ้า = Use Case เดิม · สีส้ม = จุดที่พบ/แก้บั๊กในรอบ audit (`record/play`, `Web Console`)
ดูไดอะแกรมอื่น ๆ + Mermaid ได้ที่ [docs/diagrams.md](docs/diagrams.md) · แก้ภาพได้จาก [`docs/diagrams/usecase.dot`](docs/diagrams/usecase.dot)

---

## เริ่มใช้ 4 คำสั่ง

```cmd
cd /d D:\aptstack
aptstack init             :: สร้างโครงสร้าง + ติดตั้ง "ตัวอย่าง 3 แอป" ให้เอง
aptstack seed             :: import database ตัวอย่าง (greetings + todo_items)
aptstack import dump.sql  :: import .sql / .sql.zip ของตัวเอง (สร้าง DB ให้ · ไทยไม่พัง)
aptstack start            :: เปิด database + web (+ health probe จริง)
aptstack doctor           :: ตรวจสุขภาพ + ช่องโหว่
```

เปิดเบราว์เซอร์ → **http://127.0.0.1:8077/app/** แล้วสลับดูได้เลย:

```cmd
aptstack list             :: เห็น path เต็มของทุก app
aptstack use todo-app     :: Todolist (ใช้ database จริง)
aptstack use sysinfo-app  :: inventory เครื่อง (IPv4/subnet/CPU/RAM/disk)
aptstack next | prev      :: วนดู · aptstack use - = ย้อนกลับแอป · use php - / mysql - / apache - = ย้อนกลับ component
```

| ตัวอย่าง | พิสูจน์ |
|---|---|
| `hello-app` | web+PHP+DB เชื่อมกัน (ตาราง `greetings`) |
| `todo-app` | **ใช้ database ได้จริง** (CRUD ลง `todo_items`) |
| `sysinfo-app` | อ่าน IP/subnet/CPU/RAM/disk ของเครื่องที่รันได้ |

phpMyAdmin → **http://127.0.0.1:8077/phpmyadmin/** (ถ้ามีใน `www\`)

> **บน release ที่ดาวน์โหลดมา** จะมีแค่ scripts/templates/docs + `examples\`
> ต้องใส่ binary เอง — **ใส่แค่เลขเวอร์ชันก็ได้**:
> `aptstack add php 8.3.36` หรือ `aptstack add apache 2.4.69`
> (ระบบเติม URL ทางการ + โหลด + ติดตั้งให้ — Apache ไปดึงจาก Apache Lounge
> ซึ่งเก็บเฉพาะ build ล่าสุด ส่วน `add mysql 11.4.13` ใช้ archive.mariadb.org)
> ไม่รู้จะใส่เลขอะไร → **ดูรายการที่โหลดได้ก่อน**: `aptstack list --available php`
> แล้ว `aptstack list` จะโชว์ `from: <url>` ให้ copy โหลดเองภายหลังได้
> (สายที่ปลอดภัย: 8.3.36 / 8.4.27 / 8.5.12 / 8.2.35)
>
> 📌 **ทุกโฟลเดอร์อยู่ในโฟลเดอร์ที่แตก** — `stack\`, `versions\`, `config\`, **`data\`**, `logs\`
> ไม่มีการเขียนออกนอกนั้น (ยกเว้น `stack\` ที่ต้องใส่ binary ตอนแรก)
>
> ⚠️ **ต้องอยู่โฟลเดอร์เดียวกับ `aptstack` เท่านั้น (และ drive เดียวกัน)**
> โค้ดแอป, PHP, ฐานข้อมูล **ห้ามชี้ไปโฟลเดอร์/drive อื่น** — เพราะ aptstack
> สร้าง `php.ini`/`my.ini`/`httpd.conf` ใหม่ทุกครั้งที่ `start` โดยชี้เข้าไปในตัวเอง
> ของที่อยู่ข้างนอกจะถูกเมิน (ยังไม่มีฟีเจอร์ external path)

> ✅ **ตรวจ SHA256 อัตโนมัติ:** `aptstack add php 8.3.36` (โหลดจาก URL ทางการ) จะเทียบ
> hash ของ zip กับ `sha256sum.txt` / CycloneDX SBOM ของ php.net ก่อนติดตั้ง — ถ้าไม่ตรงจะปฏิเสธไฟล์ทันที
> (ส่วนไฟล์ offline ที่ copy เข้ามาเอง ให้เทียบ checksum ตาม [docs/OFFLINE-DEPLOY.md](docs/OFFLINE-DEPLOY.md))

### โหลด binary แบบ offline / intranet (server ไม่มีเน็ต)

`add` **รับ path ท้องถิ่นอยู่แล้ว** — เตรียม zip บนเครื่องที่มีเน็ต แล้ว copy เข้า server:

```cmd
:: บนเครื่องมีเน็ต: โหลด zip + sha256sum.txt ไว้ใน D:\staging\
:: ย้ายเข้า server ด้วย USB / share / RDP copy-paste

cd /d E:\aptstack
aptstack add php     D:\staging\php-8.3.36-Win32-vs16-x64.zip
aptstack add apache  D:\staging\httpd-2.4.69-261002-Win64-VS18.zip
aptstack add mysql   D:\staging\mariadb-11.4.13-winx64.zip
aptstack use php 8.3.36
aptstack start
aptstack doctor
```

- หรือ**วางไฟล์เอง**ใน `stack\php\<ver>\` / `stack\apache\<name>\` / `stack\mysql\<name>\` ก็ได้
- `add` ยังรับ **URL mirror ภายใน** ได้: `aptstack add php http://pkg.internal/apt/php.zip`
- อย่าลืม `vc_redist_x64.exe` ถ้าเครื่อง server ยังไม่มี VC++ runtime
- ขั้นตอนเต็ม + checksum + checklist → **[docs/OFFLINE-DEPLOY.md](docs/OFFLINE-DEPLOY.md)**

---

## อัปเดตจากเวอร์ชันเก่า (ไม่ต้องโหลดใหม่ทั้งหมด)

ใช้ aptstack เวอร์ชันเก่าอยู่แล้ว อยากได้**โค้ดใหม่**อย่างเดียว?
**ไม่ต้องดาวน์โหลดใหม่ทั้งชุด** — `stack\` (binary), `versions\` (โค้ดแอป), `config\`,
`data\` (ฐานข้อมูล) และ junction ที่ `www\` **อยู่ครบเหมือนเดิมทุกอย่าง**
ระบบจะ** patch เฉพาะไฟล์โค้ด** เท่านั้น

### 1.3.7 ขึ้นไป — คำสั่งเดียว

```cmd
cd /d D:\aptstack
aptstack update           :: ดึง release ใหม่จาก GitHub (zip + sha256) แล้ว apply
aptstack update check     :: ดู local vs remote อย่างเดียว (ไม่เขียนไฟล์)
aptstack restart          :: ใช้ templates/โค้ด ใหม่
aptstack doctor           :: ตรวจสุขภาพ
```

`aptstack update` **เขียนทับเฉพาะโค้ด** (`.ps1` / `.cmd` / `templates\` / `docs\` /
`tools\` / `examples\` / `service\` / `VERSION` / README …) — **ไม่แตะ**:

| เก็บไว้เหมือนเดิม | คือ |
|---|---|
| `stack\` | PHP / Apache / MariaDB ที่คุณลงไว้ |
| `versions\` | โค้ดแอปของคุณ |
| `config\` | `stack.json`, cert, ini ที่ generate |
| `data\` | ฐานข้อมูล + dumps |
| `downloads\`, `logs\`, `bin\` | cache, log, service ที่ compile แล้ว |
| junction ที่ `www\` | `www\app` → `versions\<active>` (และ alias ตัวอื่น) |

โค้ดเดิมถูก backup ไว้ที่ `logs\update-bak-*` — ย้อนได้ถ้าพัง

โหมดอื่น: `aptstack update zip` · `aptstack update git` (ถ้าโฟลเดอร์นี้ clone จาก repo นี้) ·
`aptstack update force` — ดูเพิ่ม: `aptstack update -h`

### เก่ากว่า 1.3.7 — bootstrap ครั้งเดียว

เวอร์ชันเก่ายัง**ไม่มี**คำสั่ง `aptstack update` — ทำครั้งเดียว ครั้งต่อไปใช้คำสั่งได้เลย:

1. โหลด `aptstack-<version>.zip` (+ `.sha256`) จาก
   [GitHub Releases](https://github.com/tps2015gh/aptstack/releases) (~300 KB — มีแต่โค้ด)
2. **แตกแล้ว copy ทับโฟลเดอร์เดิม** — ตัว zip มี**เฉพาะไฟล์ที่ git track** (โฟลเดอร์บนสุดชื่อ
   `aptstack\`) ไม่มี `stack\`, `versions\`, `config\`, `data\` อยู่ในนั้น → ของคุณไม่มีทางถูกลบ:

   ```powershell
   # PowerShell — $old = path ของ aptstack เดิม
   Expand-Archive .\aptstack-1.3.7.zip -DestinationPath .\_upd -Force
   Copy-Item .\_upd\aptstack\* $old -Recurse -Force
   Remove-Item .\_upd -Recurse -Force
   ```

   ทางลัด: ถ้าโฟลเดอร์เดิม**ชื่อ `aptstack`** อยู่แล้ว → แตก**ลงโฟลเดอร์แม่** ทับด้วย `-Force`
   (โฟลเดอร์บนสุดของ zip จะ merge ลงของเดิม):

   ```powershell
   # เช่น โฟลเดอร์คือ D:\aptstack → รันจาก D:\
   Expand-Archive .\aptstack-1.3.7.zip -DestinationPath .\ -Force
   ```

3. เสร็จแล้ว — โค้ดใหม่ + **binary/แอป/DB อยู่ครบ** จากนี้ไปใช้ `aptstack update`
   patch ทับได้เรื่อย ๆ **ไม่ต้องโหลดชุดเต็มอีกเลย**

```cmd
aptstack doctor            :: เช็ค junction www\app + ความปลอดภัย
aptstack restart
```

---

## งานที่ใช้บ่อย

### 1) เปลี่ยนเวอร์ชันแอป (copy ลง แล้วสั่งเดียว)

```cmd
:: copy เวอร์ชันใหม่ลง server
aptstack add app C:\deploy\myapp-1.2.0.zip     :: หรือชี้ไปโฟลเดอร์

aptstack use 1.2.0        :: สลับ + restart ให้เอง
aptstack use -            :: ย้อนกลับแอปเท่านั้น · ใช้ php - / mysql - / apache - สำหรับ component อื่น
aptstack next             :: วนดูหลายเวอร์ชัน
```

ที่อยู่ข้างหลัง: `www\app` เป็น **junction** ชี้ไป `versions\<เวอร์ชัน>`
→ ของเก่าไม่หาย ย้อนกลับได้เสมอ

**ตั้งชื่อ version อย่างไร?** → **ชื่อ = ชื่อโฟลเดอร์ใน `versions\`** ตั้งเองอิสระ 100%
ไม่มี format บังคับ ไม่ได้อ่านจาก manifest ที่ไหน

| อยากได้ชื่อแบบ | ตัวอย่าง | ทำยังไง |
|---|---|---|
| release | `1.2.0` | `aptstack add app C:\deploy\myapp.zip myapp-1.2.0` |
| build รายวัน | `build-1022` | `aptstack add app \\share\build-1022` |
| สถานะ | `uat`, `staging-hotfix` | ตั้งชื่อโฟลเดอร์แล้ว `add app <path>` |
| ชื่อโปรเจกต์ | `todo-app`, `sysinfo-app` | `aptstack samples` ตั้งให้เอง |

กติกา: ไม่เว้นวรรค · อย่าชื่อซ้ำ · อย่า rename ตัวที่กำลังใช้อยู่ · prefix สั้นอาจชน
(`use 1.2` ถ้ามี `1.2.0`+`1.2.1` → เอาตัวใหม่สุด) · ยืนยันด้วย `aptstack list`
→ รายละเอียด: [docs/SCENARIO.md](docs/SCENARIO.md) ข้อ 6

### 2) เปลี่ยน PHP (เรื่องความปลอดภัย)

```cmd
aptstack add php https://windows.php.net/downloads/releases/php-8.3.36-Win32-vs16-x64.zip
aptstack use php 8.3.36
aptstack doctor
```

| สาย PHP | ต้องใช้ |
|---|---|
| 8.5 | **8.5.12+** |
| 8.4 | **8.4.27+** |
| 8.3 | **8.3.36+** |
| 8.2 | **8.2.35+** |
| 8.1 และต่ำกว่า | ❌ หมด support ไม่มี patch — ห้ามใช้ production |

> เลือกตัวไหน? → **8.3.36** (ปลอดภัย + กระโดดจาก 8.1 ไม่มาก โค้ด CodeIgniter เก่าไม่พัง)
> โหลดแบบ **Thread Safe x64** (`php-x.y.z-Win32-vs16-x64.zip`)

### 3) เปลี่ยน Apache / MySQL

> **⚠️ สำคัญ (1.4.0):** `aptstack use mysql <ver>` **เริ่มด้วย datadir ว่าง** — ไม่ได้ก็อปข้อมูลเดิมมา
> ถ้าต้องการย้ายข้อมูลจริง: `aptstack backup` → `aptstack migrate mysql <ver>` → ตรวจ → ย้อนกลับด้วย `aptstack use mysql <ver เก่า>`

```cmd
aptstack add apache C:\Downloads\httpd-2.4.69-261002-Win64-VS18.zip
aptstack use apache 2.4.69        :: สลับ Apache + restart

aptstack add mysql  C:\Downloads\mariadb-11.4.13-winx64.zip
aptstack use mysql  11.4.13       :: สลับ MySQL (datadir ใหม่ = ว่าง! ใช้ migrate ถ้าต้องการข้อมูลเดิม)
```

web server ที่ใช้ตอนนี้ดูที่ `webMode` ใน `config\stack.json`:
`"auto"` (มี Apache ใช้ Apache) · `"apache"` · `"builtin"` (PHP built-in)

### 4) เปิด / ปิด

```cmd
aptstack start | stop | restart | status | list
```

### 5) ติดตั้งเป็น Windows Service

```cmd
:: รัน cmd/PowerShell ในโหมด administrator
aptstack service install
aptstack service start
aptstack service status
aptstack service uninstall     :: ถอน (ไม่เหลืออะไรค้าง)
```

ไม่ต้องโหลด NSSM/WinSW — ตัว service compile ให้เองด้วย `csc.exe` ที่มากับ Windows

### 6) backup ก่อนเปลี่ยนเวอร์ชัน

```cmd
aptstack backup            :: dump ทุก database -> data\dumps\
```

### 7) จัดการ version: clone / remove / migrate / report

```cmd
:: ก้อปปี้ app 1.0 -> 1.1 (ยังไม่สลับให้ -> use เอง · DB ใช้ตัวเดิม)
aptstack clone app 1.0 1.1

:: คัดลอก datadir (ต้อง stop ก่อน — ไฟล์ InnoDB ห้าม copy ตอนเปิด)
aptstack stop
aptstack clone mysql mariadb-11.4.13 mariadb-11.4.14

:: โยกข้อมูล DB ไป engine ใหม่ (dump -> switch -> restore · ของเดิมไม่ถูกแตะ)
aptstack migrate mysql mariadb-10.11.19

:: ลบ (ถามยืนยันเสมอ · ตัวที่ใช้อยู่ลบไม่ได้)
aptstack remove app 1.0
aptstack remove php 8.1.34
aptstack remove mysql mariadb-11.4.13          :: เก็บ data ไว้
aptstack remove mysql mariadb-11.4.13 data     :: ลบทั้งคู่ (ต้องพิมพ์ DELETE)

:: สรุปสถานะทั้งหมดเป็น HTML เปิดดู/พิมพ์ได้ (Ctrl+P A4)
aptstack report
```

> `help` ทุกคำสั่ง: `aptstack help` (หรือ `-h` / `--help` / `/?`) — แต่**ต้องเรียกผ่าน `.cmd`**
> (`.\aptstack.ps1` ตรง ๆ จะโดน ExecutionPolicy บล็อก)

---

## โครงสร้าง (แก้ตรงไหน?)

```
aptstack\
├── aptstack.cmd, as.cmd      ตัวเรียกใช้ (พิมพ์ aptstack / as)
├── aptstack.ps1              ตรรกะทั้งหมด
├── setup.ps1                 wizard ติดตั้งครั้งแรก
├── service.ps1               ติดตั้ง/ถอน Windows Service
├── service\AptStackService.cs  source ของ service host (compile เองตอน install)
│
├── examples\                 ✅ ตัวอย่าง 3 แอป + seed.sql (commit ลง git)
│   ├── hello-app\              โชว์ PHP + ตาราง greetings
│   ├── todo-app\               Todolist CRUD (ใช้ database จริง)
│   ├── sysinfo-app\            inventory เครื่อง (IP/subnet/CPU/RAM)
│   ├── seed.sql                รันด้วย: aptstack seed
│   └── vhosts.sample.json      ตัวอย่าง virtual host
│
├── templates\                ✅ แก้ที่นี่ (ถาวร, commit ลง git)
│   ├── php-extensions.ini      รายการ extension ที่เปิด
│   ├── php-hardening.ini       ค่าความปลอดภัย
│   ├── my.ini.tpl              template ของ MariaDB
│   ├── httpd.conf.tpl          (webMode=apache)
│   └── ssl.conf.tpl            (httpsEnabled=true)
│
├── config\                   ⚠️ config อยู่ที่เดียว (ห้าม commit)
│   ├── stack.json               ★ เลือก version + port + httpsEnabled
│   ├── vhosts.json              ★ virtual host หลายชื่อ host/หลายแอป
│   ├── certs\                   ★ cert/key TLS (aptstack tls init | tls import)
│   ├── php.ini, my.ini, httpd.conf  generate ใหม่ทุกครั้งที่ start (ห้ามแก้)
│   └── pids\, tmp\, stop.flag
│
├── stack\                    binary (ห้าม commit)
│   ├── php\8.3.36\, php\8.1.34\
│   ├── apache\httpd-2.4.69\
│   └── mysql\mariadb-11.4.13-winx64\
│
├── versions\                 โค้ดแอป (ห้าม commit)  hello-app\ todo-app\ sysinfo-app\ 1.1.0\
├── data\                     ฐานข้อมูล (ห้าม commit)
│   ├── mariadb-11.4.13-winx64\   datadir จริง
│   └── dumps\                    *.sql
│
├── www\                      docroot
│   ├── router.php                ✅ commit
│   ├── phpmyadmin\
│   └── app                 junction -> versions\<เวอร์ชันที่ใช้>
│
├── logs\  downloads\  bin\
└── docs\                     คู่มือ
```

### `versions\` ต่างจาก `www\` ต่างจาก `app` อย่างไร

- **`versions\`** — ทุกเวอร์ชันของแอปอยู่ที่นี่ **ไม่ว่าจะมี 1 เวอร์ชันหรือ 10 เวอร์ชัน
  ก็อยู่โฟลเดอร์เดียวกัน** รูปแบบเดียวคือ `versions\<ชื่อเวอร์ชัน>\` ไม่มีย้ายไปที่อื่น
- **`www\`** — docroot จริงที่ web server ชี้ (`php -S … -t www` และ Apache `DocumentRoot`)
  ข้างในมีแค่ `index.php`, `router.php`, `phpmyadmin\` กับ junction — **ไม่เคยเก็บโค้ดแอปจริง**
- **`app`** — **ไม่ใช่โฟลเดอร์** แต่เป็นค่า `appAlias` ใน `config\stack.json`
  (ค่าเริ่มต้น `app`) คือ *ชื่อ* ของ junction ใน `www\` และเป็น URL path `/app/`

สลับเวอร์ชัน = ชี้ junction ใหม่เท่านั้น (`www\app -> versions\<ที่ใช้อยู่>`)
เวอร์ชันเดิมยังอยู่บนดิสก์ครบ → ย้อนกลับแอปด้วย `aptstack use -` · ย้อนกลับ PHP/Apache/MySQL ด้วย `aptstack use php -` / `use apache -` / `use mysql -`
ดูคู่มือทดสอบข้าม 2 PHP: [docs/PHP-SWITCH-TEST.md](docs/PHP-SWITCH-TEST.md)

**กฎสั้น ๆ**

| โฟลเดอร์ | คืออะไร | แก้ได้? |
|---|---|---|
| `templates\` | ต้นฉบับ | ✅ แก้ตรงนี้ |
| `config\stack.json` | ค่าจริง (version, port) | ✅ แก้ได้ |
| `config\php.ini`, `my.ini` | ของ generate | ❌ ห้ามแก้ (หายทุก restart) |
| `stack\` | binary | ❌ |
| `versions\` | โค้ดแอป | ✅ |
| `www\` | docroot (มีแค่ router/index/phpmyadmin + junction `app`) | ❌ ไม่เก็บโค้ดแอป |
| `data\` | ฐานข้อมูล | ❌ ยกเว้น backup |

---

## ใช้ MySQL ของ XAMPP แทน MariaDB ใน bundle

ได้ — ตั้ง `config\stack.json`:

```json
"dbMode": "external",
"dbPort": 3306
```

แล้ว `aptstack restart` → aptstack จะ**ไม่ start และไม่ stop** MySQL ของ XAMPPเลย
(ปลอดภัย ไม่ kill ของคนอื่น) ส่วน web + phpMyAdmin ยังรันจาก aptstack ที่ port 8077

> phpMyAdmin ใน `www\phpmyadmin\` ชี้ `127.0.0.1:3306` ให้ตรงกับ `dbPort` ที่ใช้จริง

---

## พอร์ต production (80/443)

ค่าเริ่มต้น aptstack **ฟังเฉพาะ loopback** (`bindAddress` = `127.0.0.1`) ที่พอร์ต 8077/8443/3307
— ไม่เปิดสู่อื่นบน network ถ้าจะให้บริการจากเครื่องอื่นด้วยพอร์ตมาตรฐานต้อง**เลือกเองชัดเจน**:

```cmd
aptstack config port 80 3306 443   :: http / db / https (ค่าที่ 3 = httpsPort)
aptstack config bind 0.0.0.0       :: ฟังทุก interface (alias: all)
aptstack restart                   :: ใช้พอร์ต + bind ใหม่
aptstack doctor                    :: รายงาน bind address + เตือนถ้าเป็น 0.0.0.0
```

- พอร์ตต่ำกว่า 1024 (80/443) **ต้องมีสิทธิ์ administrator** บน Windows — CLI จะเตือนถ้าไม่ได้รัน as admin
- `0.0.0.0` = เปิด web server ทุก interface → ตั้ง **firewall** + **authentication** เอง
  · **ห้ามเปิด phpMyAdmin/console ออกสู่ network โดยไม่มี auth**
- HTTPS ต้องใช้ **cert จริง**: `aptstack tls import fullchain.pem privkey.pem`
- กลับไป loopback: `aptstack config bind 127.0.0.1` (alias `local`) แล้ว `aptstack restart`

---

## HTTPS / Virtual host / log (เพิ่มใหม่)

```cmd
:: HTTPS (ใช้ได้กับ webMode=apache)
aptstack tls init                      :: สร้าง self-signed + เปิด 8443 + trust ให้เลย
aptstack tls import fullchain.pem privkey.pem   :: ใช้ SSL cert จริง
aptstack tls status | tls off

:: virtual host (แยกหลายแอป/หลายชื่อ host)
:: แก้ config\vhosts.json แล้ว aptstack restart
::   [ { "host": "demo.local", "app": "hello-1.0.0" },
::     { "host": "apt.local",  "app": "1.1.0" } ]

:: log
aptstack logs apache | mysql | php     :: ดูท้ายไฟล์ (ใส่ตัวเลข = กี่บรรทัด)
aptstack logs all
```

- **health probe หลัง start** — ไม่รอแบบ blind อีกต่อไป:
  `start` จะยิง HTTP จริง (และ HTTPS ถ้าเปิด) + `ping` database แล้วรายงาน
  `health: https -> 200 OK (660 ms)` ถ้า fail จะบอกให้เปิด `aptstack logs <ตัว>`
- `tls init` ใช้ `openssl.exe` ที่มากับ Apache (ไม่ต้องติดตั้งอะไรเพิ่ม)
  และ**ใส่ cert เข้า Trusted Root ของผู้ใช้ให้** ไม่งั้น .NET/browser ปฏิเสธ
- ดูรายละเอียด: [docs/คู่มือ.md](docs/คู่มือ.md) ข้อ 5a และ 5b

---

## Web console (localhost เท่านั้น)

เปิดเบราว์เซอร์บนเครื่องที่รัน → **http://127.0.0.1:8077/aptstack-console/**

![aptstack web console](docs/screenshots/console.png)

สั่ง start/stop/restart · ดู status/doctor/list/size · สลับ app/PHP · seed/samples/report/logs
ได้จากหน้าเว็บ **ไม่ต้องเปิด terminal**

| ปลอดภัยอย่างไร | |
|---|---|
| จำกัด IP | REMOTE_ADDR ต้องเป็น 127.0.0.1/::1 (จากนอกเครื่อง = 403) |
| CSRF | ทุก POST ต้องมี session token |
| whitelist | สั่งได้เฉพาะคำสั่งที่อนุญาต · ชื่อ app/PHP ต้องอยู่ใน `versions\` / `stack\php\` จริง |
| คำสั่งอันตราย | remove / clone / migrate / service / tls import → **ใช้ CLI เท่านั้น** |

- หลาย app เปิดพร้อมกันได้: /app/ /todo-app/ /sysinfo-app/ (junction ต่อ path บน listener เดียว)
- detail: [docs/คู่มือ.md](docs/คู่มือ.md) ข้อ 7c

## แก้ปัญหาบ่อย

| อาการ | ทำอะไร |
|---|---|
| หน้าแอปขาว / ขึ้น `mysqli_connect() ไม่มี` | `aptstack restart` (php.ini generate ใหม่) |
| CI3 ขึ้น `Unclosed {` / แอป `<?` เก่าพัง | `aptstack shorttag on` แล้ว `aptstack restart` |
| พอร์ตชน | `aptstack ports` ดู exe path → `aptstack stop <port>` (ถามก่อนถ้าของคนอื่น) หรือแก้ port ใน `config\stack.json` แล้ว restart |
| อยากดู log | `logs\php-error.log`, `logs\mariadb-error.log` |
| `aptstack` ไม่รู้จัก | ต้อง `cd` อยู่ที่โฟลเดอร์นี้ก่อน หรือใช้ `as` |
| เปลี่ยน php.ini แล้วหาย | ถูกต้อง — ให้แก้ที่ `templates\php-extensions.ini` / `php-hardening.ini` |
| Service start ไม่ขึ้น | `aptstack service status` แล้วดู `logs\` (ต้องรัน as admin) |
| copy ไปเครื่องอื่นแล้วพัง | ไม่ควรถ้าใช้ `aptstack start` — ทุก path generate ใหม่เอง (เช็คด้วย `doctor`) |

---

## ความปลอดภัย

`aptstack doctor` ตรวจให้ครบ:

- PHP ตรงเกณฑ์ patch ช่องโหว่ RCE แล้วหรือยัง
- `session.upload_progress` ปิด (หนึ่งในทางเข้าช่องโหว่)
- `expose_php` / `allow_url_include` / `display_errors` ปิด
- path ใน `my.ini` / `php.ini` ไม่ชี้ออกจากโฟลเดอร์ (copy ไปเครื่องอื่นได้จริง)
- MariaDB bind `127.0.0.1` และ `local_infile=0`
- **ไม่มีไฟล์ .sql / binary / โค้ดแอป ถูก track ใน git**

รายละเอียด → [SECURITY.md](SECURITY.md)

---

## License

MIT — **ใช้เชิงพาณิชย์ได้** (ขาย/ใช้ในองค์กร/ดัดแปลง แค่คง copyright notice) · รายละเอียดใน [LICENSE](LICENSE)
