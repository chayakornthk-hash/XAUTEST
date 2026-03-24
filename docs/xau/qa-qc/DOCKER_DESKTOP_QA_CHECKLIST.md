# Docker Desktop Installation QA Checklist - Windows

> เอกสารตรวจสอบคุณภาพการติดตั้ง Docker Desktop บน Windows สำหรับโปรเจกต์ XAU
> 
> จัดทำโดย: โดโร (QA/QC Team - Junior)  
> วันที่: 2026-03-24  
> สถานะ: ✅ พร้อมใช้งาน  
> เวอร์ชัน: 1.0

---

## 📋 สารบัญ

1. [Pre-Installation System Requirements](#1-pre-installation-system-requirements)
2. [Windows Features Verification](#2-windows-features-verification)
3. [WSL2 Installation & Configuration](#3-wsl2-installation--configuration)
4. [Docker Desktop Installation Steps](#4-docker-desktop-installation-steps)
5. [Post-Installation Verification](#5-post-installation-verification)
6. [XAU Project Specific Tests](#6-xau-project-specific-tests)
7. [Troubleshooting Guide](#7-troubleshooting-guide)

---

## 1. Pre-Installation System Requirements

### 1.1 Hardware Requirements Check

| รายการ | ขั้นต่ำ | แนะนำ | สถานะ |
|--------|---------|-------|--------|
| Windows Version | Windows 10 64-bit (Build 19041+) หรือ Windows 11 | Windows 11 Pro/Enterprise | ☐ |
| Processor | 64-bit processor (4 cores) | 8 cores ขึ้นไป | ☐ |
| RAM | 8 GB | 16 GB ขึ้นไป | ☐ |
| Storage | 20 GB available | 50 GB+ SSD | ☐ |
| Virtualization | Enabled in BIOS | Enabled + VT-d/IOMMU | ☐ |

### 1.2 BIOS/UEFI Verification Checklist

```
┌─────────────────────────────────────────────────────────────┐
│  🔧 BIOS/UEFI PRE-FLIGHT CHECK                              │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  □ 1. Restart เครื่องและเข้า BIOS (กด F2/Del/F10/F12)       │
│                                                             │
│  □ 2. ตรวจสอบ Virtualization Technology (VT-x/AMD-V)      │
│        Status: [ ] Enabled  [ ] Disabled                    │
│                                                             │
│  □ 3. ตรวจสอบ Hyper-V Support                              │
│        Status: [ ] Enabled  [ ] Disabled                    │
│                                                             │
│  □ 4. ตรวสอบ VT-d (Intel) หรือ IOMMU (AMD) - Optional      │
│        Status: [ ] Enabled  [ ] Disabled  [ ] N/A           │
│                                                             │
│  □ 5. Save & Exit BIOS                                      │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### 1.3 Windows Edition Verification

```powershell
# รันคำสั่งเพื่อตรวจสอบ Windows Edition
winver
# หรือ
systeminfo | findstr /B /C:"OS Name" /C:"OS Version"
```

**Acceptance Criteria:**
- [ ] Windows 10 version 19041 หรือสูงกว่า
- [ ] Windows 11 ทุกเวอร์ชัน
- [ ] 64-bit Operating System

---

## 2. Windows Features Verification

### 2.1 Required Windows Features

```
┌─────────────────────────────────────────────────────────────┐
│  ⚙️ WINDOWS FEATURES CHECKLIST                              │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  เปิด "Turn Windows features on or off":                   │
│  (Control Panel → Programs → Turn Windows features on/off)  │
│                                                             │
│  REQUIRED (ต้องเปิดทั้งหมด):                                │
│  ☐ Windows Subsystem for Linux                              │
│  ☐ Virtual Machine Platform                                 │
│                                                             │
│  REQUIRED สำหรับ Windows Pro/Enterprise:                    │
│  ☐ Hyper-V                                                  │
│  ☐ Windows Hypervisor Platform                              │
│  ☐ Containers                                               │
│                                                             │
│  OPTIONAL แต่แนะนำ:                                         │
│  ☐ Windows Hypervisor Platform                              │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### 2.2 PowerShell Verification Commands

```powershell
# ตรวจสอบ Windows Features ที่เปิดอยู่
Get-WindowsOptionalFeature -Online | Where-Object { $_.FeatureName -match "Hyper-V|Microsoft-Windows-Subsystem-Linux|VirtualMachinePlatform" }

# เปิด WSL
wsl --status

# ตรวจสอบ virtualization
systeminfo | findstr /C:"Hyper-V Requirements"
```

**Expected Output:**
```
Hyper-V Requirements:      VM Monitor Mode Extensions: Yes
                           Virtualization Enabled In Firmware: Yes
                           Second Level Address Translation: Yes
                           Data Execution Prevention Available: Yes
```

---

## 3. WSL2 Installation & Configuration

### 3.1 WSL2 Installation Steps

```
┌─────────────────────────────────────────────────────────────┐
│  🐧 WSL2 INSTALLATION CHECKLIST                             │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  Step 1: เปิด WSL                                           │
│  ☐ รันคำสั่งใน PowerShell (Admin):                         │
│     wsl --install                                           │
│                                                             │
│  Step 2: รีสตาร์ทเครื่อง                                      │
│  ☐ Restart Windows                                          │
│                                                             │
│  Step 3: ตั้งค่า WSL2 เป็น Default                           │
│  ☐ wsl --set-default-version 2                              │
│                                                             │
│  Step 4: ติดตั้ง Linux Distribution                           │
│  ☐ ติดตั้ง Ubuntu (แนะนำ) ผ่าน Microsoft Store               │
│     หรือ: wsl --install -d Ubuntu                            │
│                                                             │
│  Step 5: ตั้งค่า Username/Password                           │
│  ☐ สร้าง user account สำหรับ WSL                            │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### 3.2 WSL2 Configuration Verification

```powershell
# ตรวจสอบ WSL version
wsl --version
# หรือ
wsl --list --verbose
```

**Expected Output:**
```
  NAME      STATE           VERSION
* Ubuntu    Running         2
```

### 3.3 WSL2 Kernel Update

```powershell
# อัพเดท WSL2 kernel
wsl --update

# ตรวจสอบอีกครั้ง
wsl --status
```

---

## 4. Docker Desktop Installation Steps

### 4.1 Download Verification

| รายการ | ตรวจสอบ | สถานะ |
|--------|---------|--------|
| ดาวน์โหลดจาก official source (docker.com) | ตรวจสอบ URL | ☐ |
| ตรวจสอบ checksum (SHA256) | เปรียบเทียบกับเว็บ | ☐ |
| ขนาดไฟล์ ~500MB - 1GB | ตรวจสอบ | ☐ |

### 4.2 Installation Checklist

```
┌─────────────────────────────────────────────────────────────┐
│  🐳 DOCKER DESKTOP INSTALLATION CHECKLIST                   │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  Pre-Install:                                               │
│  ☐ ปิด antivirus ชั่วคราว (ถ้ามีปัญหา)                      │
│  ☐ ปิด VPN ชั่วคราว (ถ้ามีปัญหา)                           │
│  ☐ มีสิทธิ์ Administrator                                   │
│                                                             │
│  Installation Steps:                                        │
│  ☐ 1. รัน Docker Desktop Installer (.exe)                  │
│  ☐ 2. ยอมรับ License Agreement                              │
│  ☐ 3. เลือก "Use WSL 2 instead of Hyper-V" (แนะนำ)         │
│  ☐ 4. ยินยอมให้ติดตั้ง WSL2 components ถ้าถาม               │
│  ☐ 5. รอ installation เสร็จสิ้น                            │
│  ☐ 6. Restart ถ้าถาม                                        │
│                                                             │
│  Post-Install Setup:                                        │
│  ☐ 1. เปิด Docker Desktop                                  │
│  ☐ 2. ยอมรับ Terms of Service                              │
│  ☐ 3. Skip หรือ Login ด้วย Docker ID (optional)            │
│  ☐ 4. เลือก "Continue without signing in" ถ้าไม่ต้องการ   │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### 4.3 Docker Desktop Configuration

```
Settings → General:
☑ Start Docker Desktop when you log in
☑ Use WSL 2 based engine
☑ Add the .docker directory to PATH (optional)

Settings → Resources → WSL Integration:
☑ Enable integration with my default WSL distro
☑ [ชื่อ distro อื่นๆ] (ถ้ามี)

Settings → Docker Engine (Optional - สำหรับ XAU Project):
{
  "builder": {
    "gc": {
      "defaultKeepStorage": "20GB",
      "enabled": true
    }
  },
  "experimental": false
}
```

---

## 5. Post-Installation Verification

### 5.1 Basic Docker Commands Test

```powershell
# Test 1: Docker Version
 docker --version
# Expected: Docker version 24.x.x or higher

# Test 2: Docker Compose Version
 docker compose version
# Expected: Docker Compose version v2.x.x or higher

# Test 3: Docker Info
 docker info
# Expected: Server running, no errors

# Test 4: Run Hello World
 docker run hello-world
# Expected: "Hello from Docker!" message
```

### 5.2 Docker Desktop Dashboard Verification

```
┌─────────────────────────────────────────────────────────────┐
│  🖥️  DOCKER DESKTOP DASHBOARD VERIFICATION                  │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ☐ 1. Docker Desktop เปิดได้โดยไม่มี error                 │
│                                                             │
│  ☐ 2. แสดงสถานะ "Docker Desktop is running"                │
│       (สัญลักษณ์ 🐳 สีขาว/สีฟ้าใน system tray)              │
│                                                             │
│  ☐ 3. เข้า Dashboard ได้ (http://localhost:5050)           │
│                                                             │
│  ☐ 4. แสดงเมนู:                                             │
│       - Containers (ว่าง หรือแสดง hello-world ที่รันไป)    │
│       - Images (มี hello-world image)                       │
│       - Volumes                                              │
│       - Dev Environments                                     │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### 5.3 WSL Integration Test

```powershell
# เข้า WSL
wsl

# ตรวจสอบว่า Docker ใช้งานได้ใน WSL
which docker
docker --version

# ทดสอบรัน container จาก WSL
docker run hello-world

# ออกจาก WSL
exit
```

### 5.4 Resource Allocation Check

```
Docker Desktop → Settings → Resources:

☑ CPUs: 4 (หรือมากกว่า)
☑ Memory: 8.00 GB (หรือมากกว่า)  
☑ Swap: 1 GB
☑ Disk image size: 64 GB

Advanced:
☑ Limit resources for Docker Desktop
```

---

## 6. XAU Project Specific Tests

### 6.1 XAU Docker Environment Test

```powershell
# Test 1: Pull XAU base images
 docker pull node:18-alpine
 docker pull python:3.11-slim
 docker pull nginx:alpine
 docker pull postgres:15-alpine

# Test 2: ตรวจสอบว่า images ดาวน์โหลดสำเร็จ
 docker images

# Test 3: ทดสอบ network
 docker network create xau-test-network
 docker network ls
 docker network rm xau-test-network
```

### 6.2 Volume Mount Test (สำคัญสำหรับ Development)

```powershell
# สร้าง test directory
mkdir C:\xau-docker-test
cd C:\xau-docker-test

# สร้าง test file
echo "XAU Project Test" > test.txt

# ทดสอบ volume mount
 docker run --rm -v C:\xau-docker-test:/data alpine cat /data/test.txt

# Expected output: "XAU Project Test"

# Cleanup
 cd ..
 rmdir /s /q C:\xau-docker-test
```

### 6.3 Port Mapping Test

```powershell
# ทดสอย port mapping ที่จะใช้ใน XAU project
# Frontend: 3000, Backend: 8080, AI Model: 5000, Database: 5432

# Test port 3000
 docker run -d -p 3000:80 --name port-test nginx:alpine
# เปิด browser ไปที่ http://localhost:3000
# ควรเห็น "Welcome to nginx!"
 docker stop port-test && docker rm port-test

# Test port 8080  
 docker run -d -p 8080:80 --name port-test nginx:alpine
# เปิด browser ไปที่ http://localhost:8080
 docker stop port-test && docker rm port-test

# Test port 5000
 docker run -d -p 5000:80 --name port-test nginx:alpine
# เปิด browser ไปที่ http://localhost:5000
 docker stop port-test && docker rm port-test
```

### 6.4 XAU Services Simulation Test

```yaml
# ทดสอบด้วย docker-compose.yml ง่ายๆ
version: '3.8'
services:
  frontend-test:
    image: nginx:alpine
    ports:
      - "3000:80"
    
  backend-test:
    image: nginx:alpine
    ports:
      - "8080:80"
    
  ai-model-test:
    image: python:3.11-slim
    command: python -c "print('AI Model Test OK')"
```

```powershell
# ทดสอบ docker-compose
docker-compose up -d
docker-compose ps
docker-compose down
```

---

## 7. Troubleshooting Guide

### 7.1 Common Issues & Solutions

| ปัญหา | สาเหตุ | แก้ไข |
|-------|--------|--------|
| Docker Desktop เปิดไม่ติด | WSL2 ไม่ทำงาน | รัน `wsl --update` แล้ว restart |
| Port ถูกใช้แล้ว | โปรแกรมอื่นใช้ port | หาโปรแกรมด้วย `netstat -ano \| findstr :3000` |
| Virtualization disabled | BIOS setting | เข้า BIOS เปิด VT-x/AMD-V |
| Out of memory | RAM ไม่พอ | เพิ่ม RAM หรือลด Memory limit ใน Docker |
| Slow performance | ไม่ใช้ WSL2 | ตรวจสอบ "Use WSL 2 based engine" |

### 7.2 Diagnostic Commands

```powershell
# Check Docker service status
Get-Service docker

# Check WSL status
wsl --status
wsl --list --verbose

# Check Docker context
 docker context ls

# Reset Docker Desktop (ถ้ามีปัญหา)
# Settings → Troubleshoot → Reset to factory defaults
```

### 7.3 Reset Procedures

```
┌─────────────────────────────────────────────────────────────┐
│  🔄 DOCKER DESKTOP RESET PROCEDURES                         │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  Soft Reset (Keep Data):                                    │
│  1. Docker Desktop → Settings → Troubleshoot               │
│  2. Click "Restart Docker Desktop"                         │
│                                                             │
│  Hard Reset (Factory Reset - ลบข้อมูลทั้งหมด):             │
│  1. Docker Desktop → Settings → Troubleshoot               │
│  2. Click "Reset to factory defaults"                      │
│  3. ยืนยันการ reset                                        │
│                                                             │
│  WSL Reset (ถ้า WSL มีปัญหา):                              │
│  1. wsl --shutdown                                         │
│  2. wsl --unregister Ubuntu (ลบ distro)                   │
│  3. wsl --install                                          │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## 8. Sign-off Checklist

### 8.1 QA/QC Sign-off

| รายการ | ผลการตรวจสอบ | ลายเซ็น | วันที่ |
|--------|--------------|---------|--------|
| System Requirements ผ่าน | ☐ Pass ☐ Fail | _______ | _______ |
| Windows Features ผ่าน | ☐ Pass ☐ Fail | _______ | _______ |
| WSL2 Installation ผ่าน | ☐ Pass ☐ Fail | _______ | _______ |
| Docker Desktop Install ผ่าน | ☐ Pass ☐ Fail | _______ | _______ |
| Post-Install Verification ผ่าน | ☐ Pass ☐ Fail | _______ | _______ |
| XAU Specific Tests ผ่าน | ☐ Pass ☐ Fail | _______ | _______ |

### 8.2 Final Status

```
┌─────────────────────────────────────────────────────────────┐
│  ✅ QA/QC FINAL SIGN-OFF                                    │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  Installation Status: [ ] APPROVED  [ ] REJECTED           │
│                                                             │
│  Remarks:                                                   │
│  _________________________________________________________ │
│  _________________________________________________________ │
│                                                             │
│  QA/QC Inspector: _________________  Date: ____________    │
│  (โดโร - QA/QC Junior)                                      │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## 9. References

- [Design] Docker Desktop Visual Guide: `docs/xau/design/docker-desktop/DOCKER_DESKTOP_VISUAL_GUIDE.md`
- [Development] Docker Image Requirements: อ้างอิงจาก Development deliverable
- Docker Official Docs: https://docs.docker.com/desktop/install/windows-install/
- WSL Documentation: https://docs.microsoft.com/en-us/windows/wsl/

---

**เอกสารจัดทำโดย:** โดโร (QA/QC Team - Junior)  
**ตรวจสอบโดย:** ฮอว์ก (QA/QC Lead)  
**วันที่จัดทำ:** 2026-03-24  
**เวอร์ชัน:** 1.0  
**สถานะ:** ✅ พร้อมใช้งาน
