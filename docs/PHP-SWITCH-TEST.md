# ทดสอบแอปเดิมข้าม 2 PHP version (PHP cross-version test)

> เป้าหมาย: ตอบคำถาม **"เครื่องนี้ใช้ PHP 8.3 แล้วผ่าน แต่ PHP 8.2 (หรือ 7.4) เจอบั๊กโค้ด"**
> โดยไม่ทำลาย app source, database หรือ config เดิม — และย้อนกลับได้หนึ่งคำสั่ง

## หลักการ (อ่านก่อน)

- `use php` เปลี่ยน **เฉพาะ PHP binary** — app code ใน `versions\`, database ใน `data\`
  และ `config\stack.json` (ยกเว้นฟิลด์ `php` / `phpPrev`) **ไม่ถูกแตะ**
- การ restart web จะฆ่า worker เก่า → **opcache ถูกเคลียร์อัตโนมัติ** ไม่ต้องล้างแคชเอง
- **extension ไม่เหมือนกันทุก build** — ตัวที่หายไปจะถูกข้ามแบบเงียบๆ
  (`aptstack.ps1:662-663`) → เช็ค `aptstack logs php` เสมอ
- rollback ใช้ `aptstack use php -` (หรือ `aptstack use php <version เก่า>`)
  **ไม่ใช่** `aptstack use -` (อันนั้นย้อนกลับเฉพาะแอป — ดู issue #1)

## ขั้นตอนที่แนะนำ

```cmd
cd /d D:\aptstack

:: 0) สำรองก่อนเสมอ (โดยเฉพาะถ้าจะเปลี่ยน DB/schema ระหว่างทาง)
aptstack backup

:: 1) เพิ่ม PHP อีกเวอร์ชัน
aptstack add php C:\Downloads\php-8.2.35-Win32-vs16-x64.zip
::    PHP 7.x ให้ส่ง path/url เองเสมอ — URL อัตโนมัติใช้ vs16 ซึ่งไม่มีสำหรับ 7.4
::    (7.4 = php-7.4.33-Win32-vc15-x64.zip + ต้องมี VC++ 2015-2017 runtime)

:: 2) สลับ + restart อัตโนมัติ
aptstack use php 8.2.35

:: 3) ตรวจสุขภาพ
aptstack doctor
aptstack status
aptstack logs php          :: หา 'Unable to load dynamic library'

:: 4) ทดสอบแอปจาก URL เดิม (host/port ไม่เปลี่ยน)
::    http://127.0.0.1:8077/app/

:: 5) ย้อนกลับเมื่อเจอบั๊กหรือต้องการเทียบ
aptstack use php -
::    หรือระบุตรง ๆ: aptstack use php 8.3.36
```

## เช็กลิสต์หลังสลับ PHP (สาเหตุที่ "ขึ้นหน้าว่าง / Call to undefined function")

| เช็ค | ทำไม |
|---|---|
| `aptstack logs php` | extension ที่หายไปจาก build ใหม่ถูกข้ามเงียบๆ |
| `composer check-platform-reqs` / `composer.lock` | `php` platform requirement อาจไม่ตรง |
| `base_url` / vhost / hosts file | ถ้า app ยึด host ชื่อเดิม อาจต้องปรับหลังย้ายเครื่อง |
| `webMode` | `aptstack use apache` จะเปลี่ยน `builtin` → `apache` อัตโนมัติ; กลับด้วย `aptstack config web builtin` |
| ตาราง PHP advisory | `aptstack doctor` แจ้ง `[ERR]` ทันทีที่สลับไป PHP 8.1 หรือต่ำกว่า — ใช้เฉพาะบนเครื่อง dev ที่ไม่เปิดสู่ network |

## ข้อควรระวังเรื่องความปลอดภัย

- ตั้งแต่ **1.4.0** Apache/HTTPS ผูก `127.0.0.1` เท่านั้น และ console ปฏิเสธการสลับไป PHP
  รุ่นที่ยังไม่ patch หรือ EOL — ถ้าจำเป็นต้องเทียบ PHP เก่า ให้ใช้ CLI บนเครื่อง dev ที่ไม่เปิดสู่ LAN
- ถ้า stack ถูก bind `0.0.0.0` สำหรับ production (ตรวจด้วย `aptstack doctor`) — **ห้าม**ทดสอบ PHP ที่มีช่องโหว่/EOL บน listener นั้น ให้ทำบนเครื่อง dev แยกต่างหากที่ไม่เปิดสู่ network เท่านั้น
- ใช้ `aptstack use php -` เพื่อกลับสู่รุ่นที่ patch แล้วทันทีหลังทดสอบ

---

## English quick version

1. `aptstack backup`
2. `aptstack add php <full path to zip>` (PHP 7.x: pass the real `vc15` zip, not the auto URL)
3. `aptstack use php <ver>` (web restarts, opcache is cleared)
4. `aptstack doctor` + `aptstack logs php` (silently skipped extensions)
5. test at the same URL; rollback with **`aptstack use php -`** (NOT `use -`, which is app-only)
