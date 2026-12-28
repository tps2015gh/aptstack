# Issue Tracking — aptstack

> เอกสารรวมสถานะ issue ทั้งหมดของ repo · อัปเดตล่าสุด **2026-12-28** (`main = 0670d02`, `VERSION = 1.4.2`)
> **แหล่งความจริง:** [GitHub Issues](https://github.com/tps2015gh/aptstack/issues) — เอกสารนี้เป็นภาพรวมสำหรับอ่าน/ส่งต่อ
> แผนการทำงานและ guardrails เมื่อเปลี่ยนโค้ด → [WORK-STATE.md](WORK-STATE.md)
> สรุปการแก้ไขรอบ 44 issue → [FIX-SUMMARY-20261228.html](FIX-SUMMARY-20261228.html)

---

## 1. ภาพรวมตัวเลข

| สถานะ | จำนวน | ช่วงเลข |
|---|---:|---|
| ปิดแล้ว (แก้แล้ว) | **44** | #5–#19, #21–#45 |
| เปิด — roadmap feature | **1** | #20 |
| เปิด — production gate (ยังไม่แก้โค้ด) | **11** | #47–#57 |
| รวม | **56** | (ไม่นับ PR #46) |

> หมายเหตุ: #46 เป็น **Pull Request** (merged `bcbeb15`) ไม่ใช่ issue

---

## 2. Issue ที่ปิดแล้ว (44 รายการ)

| ช่วง | หัวข้อโดยสังเขป | หลักฐาน |
|---|---|---|
| **#5–#19** (ยกเว้น #11, #16, #17 ที่ปิดก่อนหน้า; ที่ปิดในรอบนี้: #5–#10, #12–#15, #18–#19) | service account สิทธิ์ต่ำ, SCM restart จริง + ปลุก MariaDB, shutdown ปลอดภัย, console PHP floor + `consolePass`, sysinfo loopback+opt-in, PAT ไม่ค้าง `.git/config`, zip-slip, vhost `Listen`, backup `templates\`, hardening defaults, อัปเดตเอกสาร, provenance | commit `48a3485` · `tests/test_all.ps1` 40/40 |
| **#21–#39** | security + stability + UseCase diagram (19 รายการจาก audit 1.4.1) | PR #46 (`e9928ee`) merged `bcbeb15` |
| **#40–#45** | `Quote-Arg` ทุกจุด, `.aptstack-version`, `clone mysql` ที่ `data\`, UNC, `--defaults-extra-file`, SHA256 auto-verify + mock E2E `migrate` | commit `e7b3ad1` · `tests/test_all.ps1` |

รายละเอียดแต่ละข้อ → [CHANGELOG.md](../CHANGELOG.md) §1.4.2

---

## 3. Issue ที่เปิดอยู่ (12 รายการ)

### 3.1 Roadmap (ยังไม่ implement)

| # | ระดับ | หัวข้อ | สถานะ |
|---|---|---|---|
| [#20](https://github.com/tps2015gh/aptstack/issues/20) | Enhancement | nginx เป็น optional reverse proxy (`stack\nginx`, `add/use nginx`, `config proxy`) | เปิดไว้เป็น roadmap หลังรอบ production gate — **ไม่ได้ปิดเป็น "แก้แล้ว"** |

### 3.2 Production Gate — เปิดใหม่ 2026-12-28 (ยังไม่แก้โค้ด)

ทุก issue มี `- [ ]` ในรายการด้านล่าง → เมื่อแก้เสร็จ **ต้องอัปเดตช่องนี้เป็น `[x]` พร้อมเลข commit และผลทดสอบ** แล้วปิด issue บน GitHub พร้อมคอมเมนต์หลักฐาน

#### P0 — ต้องปิดก่อนรับงาน production จริง

- [ ] **[#47](https://github.com/tps2015gh/aptstack/issues/47)** `aptstack init` ยังสร้าง DB `root/root` (`aptstack.ps1:178`; `setup.ps1` สุ่มแค่ wizard)
- [ ] **[#48](https://github.com/tps2015gh/aptstack/issues/48)** `doctor` ยังไม่ fail บน credential อ่อน / `bind` เปิดโดยไม่มี `consolePass` / phpMyAdmin / ACL หลวม (`Cmd-Doctor`)
- [ ] **[#49](https://github.com/tps2015gh/aptstack/issues/49)** ไม่มี GitHub Actions CI + ยังไม่ผ่านทดสอบ Windows Server 2019/2022 + service boot จริง
- [ ] **[#50](https://github.com/tps2015gh/aptstack/issues/50)** `migrate mysql` ยังไม่ทดสอบ engine ที่สองของจริง + restore ใช้ `--force` ไม่ verify ข้อมูลหลัง import

#### P1 — Hardening / ความเสถียร

- [ ] **[#51](https://github.com/tps2015gh/aptstack/issues/51)** ตรวจ SHA256 อัตโนมัติสำหรับ Apache/MariaDB ให้ครบเหมือน PHP (`Get-ExpectedPhpSha256`)
- [ ] **[#52](https://github.com/tps2015gh/aptstack/issues/52)** ล็อกสิทธิ์ bundle + ตรวจ ACL/LocalSystem ใน `doctor --prod`
- [ ] **[#53](https://github.com/tps2015gh/aptstack/issues/53)** `disable_functions` สำหรับ prod + ไม่ติดตั้ง `sysinfo-app` อัตโนมัติ (`templates/php-hardening.ini:57`)
- [ ] **[#54](https://github.com/tps2015gh/aptstack/issues/54)** TLS ตรวจ cert/key คู่กัน + production gate ปฏิเสธ self-signed
- [ ] **[#55](https://github.com/tps2015gh/aptstack/issues/55)** `vhosts.json` validate hostname/directive injection + แยก bind ต่อ vhost
- [ ] **[#56](https://github.com/tps2015gh/aptstack/issues/56)** log rotation / dump retention

#### P2 — โครงสร้าง / อนาคต

- [ ] **[#57](https://github.com/tps2015gh/aptstack/issues/57)** ย้ายเกณฑ์ advisory ออกจาก hardcode (`$Script:PatchedPhp`, console `php_is_supported()`) + ลบข้อความอ้าง `security-php.txt` ที่ค้างใน `Cmd-Doctor:2979`

---

## 4. ลำดับการทำงานที่แนะนำ

```
#47 (รหัสผ่านเริ่มต้น) → #48 (doctor --prod ตรวจจับได้) → #49 (CI + Server E2E) → #50 (migrate จริง)
   → #51/#52/#53/#54/#55/#56 (hardening) → #57 (advisory แหล่งเดียว)
```

เมื่อปิด P0 ครบ → อัปเดต `review.md` §6 และ `audit.md` §7 ใหม่ได้ และพิจารณา bump `VERSION`

---

## 5. วิธีอัปเดตเอกสารนี้เมื่อมี issue ใหม่/ปิด issue

1. เพิ่มแถวในตาราง §3 พร้อมลิงก์ GitHub issue และระดับ P0/P1/P2
2. ใส่ `- [ ]` ในหมวดลำดับความสำคัญ และเปลี่ยนเป็น `- [x] <commit> <ผล test>` เมื่อแก้จริง
3. ปิด issue บน GitHub พร้อมคอมเมนต์: เลข commit + ผล `tests/test_all.ps1` / หลักฐานรันจริง
4. ตรวจว่า `docs/WORK-STATE.md`, `review.md`, `audit.md` ไม่ขัดแย้งกับตารางนี้
