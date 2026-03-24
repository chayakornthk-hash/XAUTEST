# Docker Deployment Guide - Windows

> คู่มือการ Deploy Docker สำหรับ XAU/Claw-Empire บน Windows
> จัดทำโดย: Operations Team (เทอร์โบ)
> วันที่: 2026-03-24
> เวอร์ชัน: 2.0 (พร้อม Health Check & Rollback)

---

## สิ่งที่จัดเตรียมแล้ว

| รายการ | สถานะ | รายละเอียด |
|--------|-------|------------|
| `deploy-windows.ps1` | ✅ | PowerShell deployment script (พร้อม Health Check & Rollback) |
| `deploy-windows.bat` | ✅ | Batch wrapper สำหรับรันง่าย |
| `docker-compose.yml` | ✅ | Development compose file |
| `deploy/docker-compose.prod.yml` | ✅ | Production compose file |
| `deploy/Dockerfile.prod` | ✅ | Production Dockerfile |

---

## ฟีเจอร์หลัก

### 🔍 Health Check Functions
- ตรวจสอบสถานะ container หลัง deploy
- ตรวจสอบ health endpoint (HTTP 200)
- Timeout ปรับได้ผ่าน `-HealthCheckTimeout` (ค่าเริ่มต้น 60 วินาที)

### 🔄 Rollback Functions
- `Save-RollbackState` - บันทึกสถานะ container/image ก่อน deploy
- `Invoke-Rollback` - หยุด deployment ล้มเหลว และ restart container เดิม
- State เก็บใน `.deploy-rollback-state.json` (ลบอัตโนมัติเมื่อสำเร็จ)

---

## ขั้นตอนการ Deploy

### 1. ตรวจสอบ Docker Desktop

```powershell
# ตรวจสอบว่า Docker พร้อมใช้งาน
docker --version
docker compose version
docker ps
```

### 2. Deploy ด้วยสคริปต์ (แนะนำ)

```powershell
# โหมด Development (ค่าเริ่มต้น)
.\deploy\deploy-windows.ps1

# หรือใช้ batch file
.\deploy\deploy-windows.bat

# โหมด Production
.\deploy\deploy-windows.ps1 -Production

# โหมด XAU Development
.\deploy\deploy-windows.ps1 -XAU

# Build only (ไม่รัน)
.\deploy\deploy-windows.ps1 -BuildOnly

# หยุด services
.\deploy\deploy-windows.ps1 -Stop
```

### 3. Deploy พร้อมตัวเลือกเพิ่มเติม

```powershell
# ข้าม health check
.\deploy\deploy-windows.ps1 -SkipHealthCheck

# ปิด rollback อัตโนมัติ
.\deploy\deploy-windows.ps1 -SkipRollback

# กำหนด health check timeout (วินาที)
.\deploy\deploy-windows.ps1 -HealthCheckTimeout 120

# ใช้ไฟล์ environment อื่น
.\deploy\deploy-windows.ps1 -EnvFile ".env.production"

# รวมตัวเลือกหลายอย่าง
.\deploy\deploy-windows.ps1 -Production -HealthCheckTimeout 90
```

### 4. Deploy ด้วยคำสั่ง Docker โดยตรง

```powershell
# Development mode
docker compose -f docker-compose.yml up -d

# Production mode
docker compose -f deploy/docker-compose.prod.yml up -d

# XAU Development mode
docker compose -f apps/xau/docker-compose.xau.yml up -d
```

---

## ตรวจสอบสถานะหลัง Deploy

```powershell
# ดู services ที่กำลังทำงาน
docker ps

# ดู logs
docker compose logs -f

# Health check
curl http://localhost:8790/api/health
```

---

## URLs หลัง Deploy

| โหมด | URL | รายละเอียด |
|------|-----|------------|
| Development | http://localhost:8790 | Claw-Empire App |
| Development | http://localhost:8790/api/health | Health Check |
| Production | http://localhost:8790 | Claw-Empire App (hardened) |
| Production | http://localhost:8790/api/health | Health Check |
| XAU Dev | http://localhost:5173 | XAU Frontend |
| XAU Dev | http://localhost:8000 | XAU Backend API |
| XAU Dev | http://localhost:8000/health | Health Check |
| XAU Dev | localhost:6379 | Redis |

---

## การจัดการ Services

```powershell
# หยุด services
.\deploy\deploy-windows.ps1 -Stop

# หรือใช้ docker compose โดยตรง
docker compose down

# รีสตาร์ท
docker compose restart

# ดู logs
docker compose logs -f

# เข้าไปใน container
docker exec -it claw-empire bash
```

---

## Parameters ทั้งหมด

| Parameter | ค่าเริ่มต้น | รายละเอียด |
|-----------|-------------|------------|
| `-Production` | $false | โหมด Production |
| `-XAU` | $false | โหมด XAU Development |
| `-BuildOnly` | $false | Build อย่างเดียว ไม่รัน |
| `-Stop` | $false | หยุด services |
| `-SkipHealthCheck` | $false | ข้าม health check |
| `-SkipRollback` | $false | ปิด rollback อัตโนมัติ |
| `-HealthCheckTimeout` | 60 | Timeout สำหรับ health check (วินาที) |
| `-EnvFile` | ".env.docker" | ชื่อไฟล์ environment |

---

## การทำ Rollback ด้วยตนเอง

หากต้องการ rollback ด้วยตนเอง (กรณีที่ต้องการกลับไปยังเวอร์ชันก่อนหน้า):

```powershell
# 1. ตรวจสอบว่ามีไฟล์ rollback state อยู่หรือไม่
Test-Path .deploy-rollback-state.json

# 2. อ่านข้อมูล state
cat .deploy-rollback-state.json | ConvertFrom-Json

# 3. หยุด deployment ปัจจุบัน
docker compose -f deploy/docker-compose.prod.yml down

# 4. รัน container เวอร์ชันก่อนหน้า (ถ้ามี)
docker start <container_id>

# 5. ลบไฟล์ state หลังจาก rollback เสร็จ
Remove-Item .deploy-rollback-state.json
```

---

## ไฟล์ที่สร้าง/แก้ไข

```
.climpire-worktrees/b42ce7d2/
├── deploy/
│   ├── deploy-windows.ps1               # ✅ สร้างใหม่ (พร้อม Health Check & Rollback)
│   ├── deploy-windows.bat               # ✅ สร้างใหม่
│   └── DOCKER_DEPLOYMENT_GUIDE.md       # ✅ สร้างใหม่
```

---

## หมายเหตุ

- หาก Docker Desktop ยังไม่ได้ติดตั้ง ให้ติดตั้งจาก https://docs.docker.com/desktop/install/windows-install/
- แนะนำให้ใช้ WSL2 backend สำหรับประสิทธิภาพที่ดีกว่า
- ไฟล์ `.env.docker` ควรสร้างจาก `.env.example` ก่อน deploy

### Residual Risks

| Risk | ผลกระทบ | การแก้ไข |
|------|---------|----------|
| Docker Desktop ไม่ได้ติดตั้ง | Deploy ไม่ได้ | ติดตั้ง Docker Desktop ก่อน |
| PowerShell Execution Policy | สคริปต์ไม่รัน | ใช้ `powershell -ExecutionPolicy Bypass` |
| Container resource limits | Performance ไม่ดี | ปรับ settings ใน Docker Desktop |

---

**เสร็จสมบูรณ์** ✅
