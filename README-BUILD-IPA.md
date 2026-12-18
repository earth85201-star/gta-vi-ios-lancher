# GTA VI iOS — iOS .ipa Project (Xbox Scarlett Port)

โปรเจกต์ SwiftUI + Objective-C++ Native iOS สำหรับคอมไพล์เป็นไฟล์ **`GTAVI-iOS-Launcher.ipa`** เพื่อติดตั้งลง iPhone / iPad ผ่าน **SideStore / AltStore / TrollStore**

## วิธีสร้างไฟล์ `.ipa` ฟรีโดยไม่ต้องมีเครื่อง Mac (ผ่าน GitHub Actions)
1. แตกไฟล์ ZIP นี้แล้วอัปโหลดทั้งหมดขึ้น Repository บน GitHub ของคุณ
2. เข้าแท็บ **Actions** บน GitHub → เลือก **Build iOS IPA (GTAVILauncher)** → กด **Run workflow**
3. รอประมาณ 2–3 นาที GitHub (macOS runner) จะคอมไพล์และให้ดาวน์โหลดไฟล์ **`GTAVI-iOS-Launcher.ipa`** ในส่วน Artifacts
4. นำไฟล์ `.ipa` ติดตั้งลง iPhone/iPad ผ่าน **SideStore**, **AltStore**, หรือ **TrollStore**

## วิธีสร้างไฟล์ `.ipa` บนเครื่อง Mac (Xcode)
```bash
brew install xcodegen
xcodegen generate
open GTAVILauncher.xcodeproj
```

## หมายเหตุสำคัญเรื่องการรันไบนารี Xbox/Windows
- แอปนี้เปิดอ่านโฟลเดอร์ไฟล์เกมจริงบน iOS Files / USB-C SSD, แสดง `xbs_splash.png`, แก้ไข `controls.ini` / `bindings.ini`, เช็คสถานะ iOS JIT (`csops`) และส่งคำสั่งเปิดสตรีมผ่าน **Moonlight** (`192.168.1.100`) ได้ทันที
- สำหรับการรัน `darner.exe` / `game_scarlett_master.exe` แบบ Native บนชิป ARM64 โดยไม่ผ่าน PC ต้องวางไลบรารีแปลคำสั่ง ARM64 (`D3D12/libdarner_ios_arm64.dylib`) ที่คอมไพล์สำหรับ iOS และเปิด JIT ก่อนใช้งาน
