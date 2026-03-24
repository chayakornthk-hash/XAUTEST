# Docker Desktop Setup Guide for Windows

## สำหรับโปรเจกต์ XAU (AI Gold Chart Analysis)

---

## ขั้นตอนการติดตั้ง (Installation Steps)

### Step 1: ตรวจสอบความต้องการระบบ

| Requirement | Minimum | Recommended |
|-------------|---------|-------------|
| Windows Version | Windows 10/11 (64-bit) | Windows 11 Pro/Enterprise |
| RAM | 4GB | 8GB+ |
| Disk Space | 10GB free | 50GB+ SSD |
| CPU | 64-bit processor | Multi-core with virtualization |

### Step 2: เปิดใช้งาน Virtualization

1. **เปิด BIOS/UEFI settings** ระหว่าง boot
2. **Enable** ตัวเลือกเหล่านี้:
   - Intel VT-x หรือ AMD-V
   - Virtualization Technology
   - Hyper-V (ถ้ามี)

### Step 3: ติดตั้ง WSL2 (Windows Subsystem for Linux)

```powershell
# เปิด PowerShell ด้วยสิทธิ Administrator
# ติดตั้ง WSL พร้อม Ubuntu
wsl --install

# หรือติดตั้งเฉพาะ WSL2
wsl --set-default-version 2

# ตรวจสอบเวอร์ชัน
wsl --version
```

**หมายเหตุ**: รีสตาร์ทเครื่องหลังติดตั้ง WSL

### Step 4: ติดตั้ง Docker Desktop

1. **ดาวน์โหลด**: [Docker Desktop for Windows](https://www.docker.com/products/docker-desktop)
2. **ติดตั้ง**: รัน installer และทำตามขั้นตอน
3. **เลือก WSL2 backend**: เมื่อถามให้เลือก Use WSL 2 instead of Hyper-V
4. **รอการติดตั้ง**: อาจใช้เวลา 5-10 นาที
5. **รีสตาร์ท**: ตามที่ระบบแจ้ง

### Step 5: กำหนดค่า Docker Desktop

1. เปิด **Docker Desktop**
2. ไปที่ **Settings** (เฟืองมุมบนขวา)
3. **General**:
   - ✅ Use WSL 2 based engine
   - ✅ Start Docker Desktop when you log in
4. **Resources > WSL Integration**:
   - ✅ Enable integration with my default WSL distro
   - หรือเลือก distro ที่ต้องการ (Ubuntu)
5. **Resources > Memory**: ปรับเป็น 4GB (หรือมากกว่าสำหรับ ML)
6. **Apply & Restart**

### Step 6: ตรวจสอบการติดตั้ง

```powershell
# ตรวจสอบ Docker version
docker --version
# ผลลัพธ์: Docker version 24.x.x, build xxxxx

# ตรวจสอบ Docker Compose
docker-compose --version
# ผลลัพธ์: Docker Compose version v2.x.x

# ทดสอบรัน container
docker run hello-world
```

---

## การตั้งค่าโปรเจกต์ XAU

### Step 1: Clone Project (ถ้ายังไม่มี)

```powershell
# ใน WSL2 terminal (recommended)
cd ~
git clone <repository-url>
cd xau

# หรือใน PowerShell ธรรมดา
cd C:\Projects
git clone <repository-url>
cd xau
```

### Step 2: สร้าง Environment File

```powershell
cd apps\xau\backend

# Copy example environment file
copy .env.example .env

# แก้ไข .env ด้วย API keys ของคุณ
notepad .env
```

**ตัวอย่าง .env**:
```env
ALPHA_VANTAGE_API_KEY=your_key_here
YAHOO_FINANCE_ENABLED=true
REDIS_URL=redis://redis:6379/0
LOG_LEVEL=info
```

### Step 3: Build และ Run

```powershell
# ไปที่โฟลเดอร์ xau
cd apps\xau

# Build images
docker-compose -f docker-compose.xau.yml build

# Start services in background
docker-compose -f docker-compose.xau.yml up -d

# ตรวจสอบสถานะ
docker-compose -f docker-compose.xau.yml ps

# ดู logs
docker-compose -f docker-compose.xau.yml logs -f backend
docker-compose -f docker-compose.xau.yml logs -f frontend
```

### Step 4: ทดสอบการทำงาน

| Service | URL | Description |
|---------|-----|-------------|
| Backend API | http://localhost:8000/api/v1/health | Health check |
| API Docs | http://localhost:8000/docs | Swagger UI |
| Frontend | http://localhost:5173 | React dev server |
| Redis | localhost:6379 | Cache service |

---

## คำสั่งที่ใช้บ่อย (Common Commands)

```powershell
# Start services
docker-compose -f docker-compose.xau.yml up -d

# Stop services
docker-compose -f docker-compose.xau.yml down

# Stop and remove volumes (reset data)
docker-compose -f docker-compose.xau.yml down -v

# Restart specific service
docker-compose -f docker-compose.xau.yml restart backend

# View logs
docker-compose -f docker-compose.xau.yml logs -f

# Execute command in container
docker-compose -f docker-compose.xau.yml exec backend bash

# Rebuild specific service
docker-compose -f docker-compose.xau.yml build --no-cache backend
```

---

## แก้ไขปัญหาที่พบบ่อย (Troubleshooting)

### ปัญหา: Docker Desktop ไม่ start

**วิธีแก้**:
```powershell
# รีเซ็ต WSL
wsl --shutdown

# ตรวจสอบ WSL status
wsl --list --verbose

# รีสตาร์ท Docker Desktop ด้วยสิทธิ Administrator
```

### ปัญหา: Port ถูกใช้งานแล้ว

**วิธีแก้**:
```powershell
# หา process ที่ใช้ port 8000
netstat -ano | findstr :8000

# หรือเปลี่ยน port ใน docker-compose.xau.yml
# ports:
#   - "8001:8000"  # เปลี่ยนจาก 8000 เป็น 8001
```

### ปัญหา: File permission บน Windows

**วิธีแก้**:
```powershell
# ใน WSL2 terminal
sudo chown -R 10001:10001 ./backend/models
sudo chown -R 10001:10001 ./backend/data
```

### ปัญหา: Image build ล้มเหลว

**วิธีแก้**:
```powershell
# Clear build cache
docker builder prune -f

# หรือ rebuild โดยไม่ใช้ cache
docker-compose -f docker-compose.xau.yml build --no-cache
```

### ปัญหา: Out of memory

**วิธีแก้**:
1. ไปที่ Docker Desktop > Settings > Resources > Memory
2. เพิ่ม Memory limit (แนะนำ 4GB+)
3. Apply & Restart

---

## Security Best Practices

1. **ไม่เก็บ secrets ใน image**:
   - ใช้ `.env` file หรือ Docker secrets
   - อย่า commit `.env` ขึ้น git

2. **ใช้ non-root user**:
   - Images ที่สร้างใช้ user `app` (UID 10001)
   - ไม่ต้องรัน container ด้วย `--privileged`

3. **จำกัด resources**:
   ```yaml
   deploy:
     resources:
       limits:
         cpus: '2'
         memory: 2G
   ```

4. **อัพเดท images อยู่เสมอ**:
   ```powershell
   docker-compose -f docker-compose.xau.yml pull
   docker-compose -f docker-compose.xau.yml up -d
   ```

---

## ขั้นตอนถัดไป

หลังติดตั้ง Docker Desktop เสร็จ:

1. ✅ ทดสอบ API endpoints ที่ http://localhost:8000/docs
2. ✅ ตรวจสอบการเชื่อมต่อกับ data sources (Yahoo Finance, Alpha Vantage)
3. ✅ ทดสอบ ML model inference
4. ✅ ตั้งค่า CI/CD pipeline (ถ้ามี)

---

## เอกสารอ้างอิง

- [Docker Desktop Windows Docs](https://docs.docker.com/desktop/install/windows-install/)
- [WSL2 Documentation](https://docs.microsoft.com/en-us/windows/wsl/)
- [Docker Compose Reference](https://docs.docker.com/compose/)
- [FastAPI Docker Deployment](https://fastapi.tiangolo.com/deployment/docker/)
