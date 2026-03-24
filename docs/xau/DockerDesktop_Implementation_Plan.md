# Docker Desktop Implementation Plan for Windows

> แผนการติดตั้ง Docker Desktop บน Windows สำหรับโปรเจกต์ XAU (Gold Trading Analysis Platform)
>
> จัดทำโดย: Planning Team (คลิโอ)  
> วันที่: 2026-03-24  
> เวอร์ชัน: v1.0  
> กลุ่มเป้าหมาย: Development, QA/QC, DevSecOps, Operations Teams

---

## 📋 สารบัญ

1. [ภาพรวมโครงการ](#1-ภาพรวมโครงการ)
2. [ข้อกำหนดระบบ](#2-ข้อกำหนดระบบ)
3. [การเตรียมตัวก่อนติดตั้ง](#3-การเตรียมตัวก่อนติดตั้ง)
4. [ขั้นตอนการติดตั้ง](#4-ขั้นตอนการติดตั้ง)
5. [การตรวจสอบหลังติดตั้ง](#5-การตรวจสอบหลังติดตั้ง)
6. [การตั้งค่า Docker สำหรับ XAU Project](#6-การตั้งค่า-docker-สำหรับ-xau-project)
7. [Troubleshooting Guide](#7-troubleshooting-guide)
8. [Timeline และ Dependency Mapping](#8-timeline-และ-dependency-mapping)
9. [Subtasks ข้ามทีม](#9-subtasks-ข้ามทีม)
10. [Checklist สรุป](#10-checklist-สรุป)

---

## 1. ภาพรวมโครงการ

### 1.1 วัตถุประสงค์

ติดตั้ง Docker Desktop บน Windows เพื่อรองรับการพัฒนาและทดสอบ XAU Gold Trading Analysis Platform ด้วย containerization technology

### 1.2 ขอบเขต (Scope)

- ✅ ติดตั้ง Docker Desktop บน Windows 10/11
- ✅ เปิดใช้งาน WSL2 (Windows Subsystem for Linux)
- ✅ ตั้งค่า Hyper-V (หรือ WSL2 backend)
- ✅ ตรวจสอบความพร้อมของระบบ
- ✅ กำหนดค่า Docker สำหรับโปรเจกต์ XAU
- ❌ ไม่รวมการติดตั้งบน macOS หรือ Linux
- ❌ ไม่รวมการ deploy ไป production server

### 1.3 ทีมที่เกี่ยวข้อง

| ทีม | บทบาท | ผู้รับผิดชอบ |
|-----|-------|------------|
| Planning | วางแผนและจัดทำเอกสาร | คลิโอ |
| Development | ตรวจสอบ Docker image requirements | อาเรีย |
| Design | สร้าง Visual Guide | พิกเซล |
| QA/QC | สร้าง Installation Checklist | ฮอว์ก |
| DevSecOps | Security best practices | วอลต์ |
| Operations | Installation automation script | แอตลาส |

---

## 2. ข้อกำหนดระบบ

### 2.1 System Requirements

|  component | Minimum | Recommended |
|------------|---------|-------------|
| Windows Version | Windows 10 21H2+ / Windows 11 | Windows 11 23H2+ |
| Processor | 64-bit dual-core | 64-bit quad-core |
| RAM | 4 GB | 8 GB+ |
| Disk Space | 10 GB | 50 GB+ SSD |
| Virtualization | Enabled in BIOS | Enabled in BIOS |
| WSL2 | Required | Required |

### 2.2 Windows Editions ที่รองรับ

- ✅ Windows 11 Home/Pro/Enterprise/Education
- ✅ Windows 10 Home (Build 19041+)  
- ✅ Windows 10 Pro/Enterprise/Education (Build 19041+)
- ❌ Windows 10 S mode (ไม่รองรับ)

### 2.3 Prerequisites Check

```powershell
# ตรวจสอบเวอร์ชัน Windows
winver

# ตรวจสอบ Virtualization
systeminfo | findstr /i "Hyper-V"

# ตรวจสอบ RAM
systeminfo | findstr /i "Total Physical Memory"

# ตรวจสอบ Disk Space
wmic logicaldisk get size,freespace,caption
```

---

## 3. การเตรียมตัวก่อนติดตั้ง

### 3.1 Pre-Installation Checklist

| # | รายการ | คำสั่งตรวจสอบ | สถานะ |
|---|--------|--------------|-------|
| 3.1.1 | Windows 10 version >= 21H2 (Build 19041+) | `winver` | ⬜ |
| 3.1.2 | Virtualization enabled in BIOS | Task Manager > Performance > CPU | ⬜ |
| 3.1.3 | Hyper-V feature available | `optionalfeatures` | ⬜ |
| 3.1.4 | WSL2 สามารถติดตั้งได้ | `wsl --status` | ⬜ |
| 3.1.5 | RAM >= 4GB | `systeminfo` | ⬜ |
| 3.1.6 | Disk space >= 10GB free | `wmic logicaldisk` | ⬜ |

### 3.2 เปิดใช้งาน Virtualization

#### วิธีที่ 1: ผ่าน Windows Features

```powershell
# เปิด Windows Features
optionalfeatures

# หรือผ่าน PowerShell (Admin)
dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
```

#### วิธีที่ 2: ผ่าน BIOS/UEFI

1. Restart เครื่อง
2. เข้า BIOS (ปกติกด F2, F10, F12, หรือ Del)
3. หา Virtualization Technology (Intel VT-x หรือ AMD-V)
4. Enable แล้ว Save & Exit

### 3.3 ติดตั้ง WSL2

```powershell
# ติดตั้ง WSL (รวมถึง Ubuntu เริ่มต้น)
wsl --install

# ตั้งค่า WSL2 เป็น default
wsl --set-default-version 2

# ตรวจสอบสถานะ WSL
wsl --status
wsl --list --verbose
```

---

## 4. ขั้นตอนการติดตั้ง

### 4.1 ดาวน์โหลด Docker Desktop

1. ไปที่ https://www.docker.com/products/docker-desktop/
2. เลือก "Download for Windows - AMD64"
3. หรือใช้ direct link:
```powershell
# ดาวน์โหลดผ่าน PowerShell
Invoke-WebRequest -Uri "https://desktop.docker.com/win/main/amd64/Docker%20Desktop%20Installer.exe" -OutFile "DockerDesktopInstaller.exe"
```

### 4.2 ติดตั้ง Docker Desktop

#### Interactive Installation

1. ดับเบิลคลิก `Docker Desktop Installer.exe`
2. เลือก:
   - ✅ Use WSL 2 instead of Hyper-V (แนะนำ)
   - ✅ Add shortcut to desktop
3. กด OK รอติดตั้ง (ประมาณ 5-10 นาที)
4. Restart เครื่องถ้าถูกขอ

#### Silent Installation (สำหรับ Automation)

```powershell
# Silent install with WSL2
DockerDesktopInstaller.exe install --quiet --accept-license --backend=wsl-2

# หรือด้วย Hyper-V
DockerDesktopInstaller.exe install --quiet --accept-license --backend=windows
```

### 4.3 เริ่มต้น Docker Desktop

1. เปิด Docker Desktop จาก Start Menu
2. ยอมรับ License Agreement
3. เข้าสู่ระบบ (หรือ Skip)
4. รอให้ Docker Engine start (แถบสีเขียว "Engine running")

### 4.4 Configuration เริ่มต้น

```powershell
# ตรวจสอบ Docker version
docker --version
docker-compose --version

# ทดสอบรัน container แรก
docker run hello-world
```

---

## 5. การตรวจสอบหลังติดตั้ง

### 5.1 Post-Installation Verification

| # | รายการ | คำสั่ง/วิธีตรวจสอบ | เกณฑ์ผ่าน | สถานะ |
|---|--------|-------------------|----------|-------|
| 5.1.1 | Docker service running | `docker info` | ไม่มี error | ⬜ |
| 5.1.2 | Docker CLI ทำงาน | `docker --version` | แสดง version | ⬜ |
| 5.1.3 | Docker Compose ทำงาน | `docker compose version` | แสดง version | ⬜ |
| 5.1.4 | WSL2 integration | `wsl -l -v` | Docker Desktop WSL distro มี | ⬜ |
| 5.1.5 | Container รันได้ | `docker run hello-world` | Hello from Docker | ⬜ |
| 5.1.6 | Network connectivity | `docker run alpine ping -c 3 google.com` | 3 packets received | ⬜ |
| 5.1.7 | Volume mounting | `docker run -v ${PWD}:/test alpine ls /test` | แสดงไฟล์ | ⬜ |

### 5.2 Quick Test Suite

```powershell
# Test 1: Basic Container
Write-Host "Test 1: Basic Container" -ForegroundColor Cyan
docker run --rm alpine echo "Docker is working!"

# Test 2: Network Connectivity  
Write-Host "Test 2: Network Connectivity" -ForegroundColor Cyan
docker run --rm alpine ping -c 3 8.8.8.8

# Test 3: Volume Mount
Write-Host "Test 3: Volume Mount" -ForegroundColor Cyan
docker run --rm -v "${PWD}:/workspace" alpine ls /workspace

# Test 4: Multi-container (Compose)
Write-Host "Test 4: Docker Compose" -ForegroundColor Cyan
@"
version: '3'
services:
  test:
    image: alpine
    command: echo "Compose works!"
"@ | Set-Content docker-compose.test.yml
docker compose -f docker-compose.test.yml up
docker compose -f docker-compose.test.yml down
Remove-Item docker-compose.test.yml

Write-Host "All tests passed!" -ForegroundColor Green
```

---

## 6. การตั้งค่า Docker สำหรับ XAU Project

### 6.1 Resource Configuration

แนะนำให้ตั้งค่าใน Docker Desktop > Settings > Resources:

| Setting | Value | เหตุผล |
|---------|-------|--------|
| CPUs | 2-4 cores | AI model inference |
| Memory | 4-8 GB | TensorFlow/PyTorch |
| Swap | 2 GB | Memory overflow |
| Disk image location | D:\Docker (ถ้ามี SSD สองลูก) | Performance |

### 6.2 WSL2 Integration

```powershell
# เปิดใช้งาน WSL2 backend
# Docker Desktop > Settings > General
# ✅ Use the WSL 2 based engine

# Enable integration กับ distro ที่ต้องการ
# Docker Desktop > Settings > Resources > WSL Integration
# ✅ Enable integration with my default WSL distro
# ✅ Ubuntu (หรือ distro ที่ใช้)
```

### 6.3 Docker Daemon Configuration

```json
// %USERPROFILE%\.docker\daemon.json
{
  "builder": {
    "gc": {
      "defaultKeepStorage": "20GB",
      "enabled": true
    }
  },
  "experimental": false,
  "features": {
    "buildkit": true
  },
  "log-driver": "json-file",
  "log-opts": {
    "max-file": "5",
    "max-size": "10m"
  }
}
```

### 6.4 XAU Project Docker Setup

```powershell
# 1. Clone repository (ถ้ายังไม่มี)
git clone <xau-repo-url> xau-project
cd xau-project

# 2. Copy environment file
Copy-Item .env.example .env

# 3. Build images
docker-compose -f deploy/docker-compose.prod.yml build

# 4. Start services
docker-compose -f deploy/docker-compose.prod.yml up -d

# 5. Verify
docker-compose -f deploy/docker-compose.prod.yml ps
curl http://localhost:8790/api/health
```

---

## 7. Troubleshooting Guide

### 7.1 ปัญหาที่พบบ่อย

| อาการ | สาเหตุ | วิธีแก้ไข |
|-------|--------|----------|
| Docker Desktop ไม่ start | Virtualization ปิด | เปิด VT-x/AMD-V ใน BIOS |
| WSL2 installation failed | Windows เก่าไป | อัปเดต Windows 21H2+ |
| Out of memory | RAM ไม่พอ | เพิ่ม Swap หรือ RAM |
| Container ไม่มี internet | Firewall/Network | ตรวจสอบ Windows Firewall |
| Permission denied | User ไม่มีสิทธิ | เพิ่ม user ใน docker-users group |

### 7.2 Diagnostic Commands

```powershell
# ตรวจสอบ Docker status
docker info
docker version

# ตรวจสอบ WSL
wsl --status
wsl --list --verbose

# ตรวจสอบ Logs
# Docker Desktop > Troubleshoot > Get support
# หรือดูที่: %LOCALAPPDATA%\Docker\log\host\com.docker.backend.exe.log

# Reset Docker (ถ้ามีปัญหา)
# Docker Desktop > Troubleshoot > Clean / Purge data
```

### 7.3 Reset Docker Desktop

```powershell
# Option 1: Restart Docker
# Docker Desktop > Troubleshoot > Restart

# Option 2: Reset to factory defaults
# Docker Desktop > Troubleshoot > Reset to factory defaults

# Option 3: Complete uninstall & reinstall
# Settings > Apps > Docker Desktop > Uninstall
# ลบ %USERPROFILE%\.docker
# ลบ %LOCALAPPDATA%\Docker
# ติดตั้งใหม่
```

---

## 8. Timeline และ Dependency Mapping

### 8.1 Implementation Timeline

```
[Day 1] ทีม DevSecOps + QA/QC
├── [0-1h] ตรวจสอบ Security Best Practices
└── [1-2h] สร้าง Installation Checklist

[Day 1] ทีม Operations + Development  
├── [2-3h] รอรับ Checklist จาก QA/QC
└── [3-5h] พัฒนา Automation Script

[Day 2] ทีม Design
├── [0-2h] ออกแบบ Visual Guide
└── [2h] ส่งมอบให้ Documentation

[Day 2] Testing & Validation
└── [2-3h] ทดสอบบน Windows Environment
```

### 8.2 Dependency Graph

```
Planning (Implementation Plan) ✅
    ├── DevSecOps ──► Security Baseline ──┐
    │                                      ▼
    ├── QA/QC ──────► Checklist ─────────► Operations Automation
    │                                      ▼
    ├── Development ─► Image Requirements ─┘
    │
    └── Design ──────► Visual Guide ─────► Documentation
```

### 8.3 Critical Path

1. **สำคัญที่สุด**: Security Baseline (DevSecOps) → ต้องเสร็จก่อน Automation
2. **รองลงมา**: Checklist (QA/QC) → Operations ต้องการเป็นข้อกำหนด
3. **แบบขนาน**: Visual Guide (Design) → ไม่ block ทีมอื่น

---

## 9. Subtasks ข้ามทีม

### 9.1 DevSecOps - วอลต์

| # | Subtask | Deliverable | ETA | Dependency |
|---|---------|-------------|-----|------------|
| 9.1.1 | ตรวจสอบ Docker Desktop security best practices | Security Assessment Report | 1h | - |
| 9.1.2 | กำหนด hardening recommendations | Hardening Guide | 30m | 9.1.1 |
| 9.1.3 | ตรวจสอบ WSL2 integration security | WSL2 Security Notes | 30m | 9.1.1 |

### 9.2 QA/QC - ฮอว์ก

| # | Subtask | Deliverable | ETA | Dependency |
|---|---------|-------------|-----|------------|
| 9.2.1 | สร้าง Installation Checklist | Windows_Docker_Checklist.md | 1h | - |
| 9.2.2 | กำหนด Verification Steps | Verification Script | 30m | 9.2.1 |
| 9.2.3 | สร้าง Test Cases | Test Suite Document | 30m | 9.2.1 |

### 9.3 Operations - แอตลาส

| # | Subtask | Deliverable | ETA | Dependency |
|---|---------|-------------|-----|------------|
| 9.3.1 | สร้าง PowerShell automation script | install-docker-windows.ps1 | 2h | 9.1, 9.2 |
| 9.3.2 | Pre-flight check script | preflight-check.ps1 | 1h | 9.3.1 |
| 9.3.3 | Documentation สำหรับ script | Script_Usage_Guide.md | 30m | 9.3.1 |

### 9.4 Development - อาเรีย

| # | Subtask | Deliverable | ETA | Dependency |
|---|---------|-------------|-----|------------|
| 9.4.1 | ตรวจสอบ Docker image requirements | Image_Requirements.md | 2h | - |
| 9.4.2 | รวบรวม base image recommendations | Base_Image_Analysis.md | 1h | 9.4.1 |
| 9.4.3 | Resource requirements for AI models | AI_Resource_Specs.md | 30m | 9.4.1 |

### 9.5 Design - พิกเซล

| # | Subtask | Deliverable | ETA | Dependency |
|---|---------|-------------|-----|------------|
| 9.5.1 | ออกแบบ Docker Desktop quick start visual | docker-guide-wireframe.png | 1h | - |
| 9.5.2 | สร้าง step-by-step infographic | docker-install-infographic.png | 1h | 9.5.1 |
| 9.5.3 | Iconography สำหรับ documentation | docker-icons.zip | 30m | - |

---

## 10. Checklist สรุป

### 10.1 สำหรับผู้ใช้งาน (End User)

```
□ Windows 10 version 21H2+ หรือ Windows 11
□ Virtualization enabled in BIOS
□ WSL2 ติดตั้งแล้ว
□ Docker Desktop ดาวน์โหลดแล้ว
□ ติดตั้ง Docker Desktop สำเร็จ
□ Docker service running
□ ทดสอบ hello-world container ผ่าน
□ XAU Project Docker Compose รันได้
```

### 10.2 สำหรับทีมพัฒนา (Cross-Team Deliverables)

```
[Planning]
□ Docker Desktop Implementation Plan v1.0 ✅

[DevSecOps]  
□ Security Assessment Report
□ Hardening Recommendations
□ WSL2 Security Notes

[QA/QC]
□ Windows Docker Installation Checklist
□ Verification Test Script
□ Test Cases Document

[Operations]
□ PowerShell Automation Script
□ Pre-flight Check Script
□ Script Usage Guide

[Development]
□ Docker Image Requirements
□ Base Image Analysis
□ AI Resource Specifications

[Design]
□ Docker Quick Start Wireframe
□ Step-by-step Infographic
□ Iconography Assets
```

---

## เอกสารอ้างอิง

- [Docker Desktop Windows Documentation](https://docs.docker.com/desktop/install/windows-install/)
- [WSL2 Installation Guide](https://docs.microsoft.com/en-us/windows/wsl/install)
- [XAU Master Deployment Checklist](./MASTER_DEPLOYMENT_CHECKLIST.md)
- [XAU Infrastructure Checklist](./checklists/INFRASTRUCTURE_CHECKLIST.md)

---

**จัดทำโดย:** Planning Team (คลิโอ)  
**วันที่:** 2026-03-24  
**เวอร์ชัน:** v1.0  
**สถานะ:** ✅ Ready for Team Execution
