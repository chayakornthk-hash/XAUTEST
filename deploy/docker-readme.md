# XAUUSD AI Gold Analysis - Docker Deployment Guide

## ภาพรวม (Overview)

เอกสารนี้อธิบายวิธีการ deploy XAUUSD AI Gold Analysis ด้วย Docker สำหรับ production environment

## ขั้นตอนการ Deploy

### 1. เตรียม Environment Variables

```bash
# คัดลอกไฟล์ตัวอย่าง
cp .env.docker.example .env.docker

# แก้ไขค่าที่จำเป็น
nano .env.docker
```

**ค่าที่ต้องเปลี่ยน (REQUIRED):**
- `OAUTH_ENCRYPTION_SECRET` - สร้างด้วยคำสั่ง:
  ```bash
  node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
  ```
- `INBOX_WEBHOOK_SECRET` - สร้างด้วยคำสั่งเดียวกัน

### 2. Build และ Run

```bash
# Production mode
docker-compose up -d

# ดู logs
docker-compose logs -f

# หยุด service
docker-compose down
```

### 3. Development Mode

```bash
# Development mode (auto-reload)
docker-compose up -d

# หรือใช้ local development
pnpm dev
```

## โครงสร้างไฟล์

```
.
├── Dockerfile                    # Multi-stage production build
├── docker-compose.yml            # Production configuration
├── docker-compose.override.yml   # Development overrides
├── .env.docker.example           # Environment template
└── deploy/
    └── docker-readme.md          # เอกสารนี้
```

## Security Features

- ✅ Non-root user (UID 10001)
- ✅ No new privileges
- ✅ Multi-stage build (เล็กและปลอดภัย)
- ✅ Health checks
- ✅ Resource limits

## การเข้าถึง

- Web UI: http://localhost:8790
- API: http://localhost:8790/api

## การดูแลรักษา

```bash
# อัพเดท container
 docker-compose pull
 docker-compose up -d

# Backup database
cp -r data data.backup.$(date +%Y%m%d)

# ล้างข้อมูลเก่า
docker system prune -f
```

## ผู้รับผิดชอบ

- **Development**: อาเรีย - สร้าง Dockerfile และ docker-compose
- **DevSecOps**: วอลต์ - Deploy ขึ้น production server
- **Operations**: แอตลาส - Infrastructure และ monitoring
