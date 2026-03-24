# Development Deliverable - XAU/Claw-Empire Production Deployment

**Team:** Development (โบลต์)  
**Date:** 2026-03-24  
**Task:** สร้าง Dockerfile และ docker-compose.yml สำหรับ production deployment

---

## 1. สรุปงานที่ทำ

Development Team ได้สร้าง production-ready deployment configuration สำหรับโปรเจกต์ XAU/Claw-Empire ประกอบด้วย:

### 1.1 Files Delivered

| File | Description |
|------|-------------|
| `Dockerfile` | Multi-stage Dockerfile สำหรับ simple deployment (root level) |
| `docker-compose.yml` | Docker Compose สำหรับพัฒนาและทดสอบ |
| `docker-compose.override.yml` | Development overrides |
| `.env.docker.example` | Template สำหรับ environment variables |
| `deploy/Dockerfile.prod` | Multi-stage Dockerfile สำหรับ production build |
| `deploy/docker-compose.prod.yml` | Docker Compose สำหรับ production deployment |
| `deploy/docker-compose.nginx.yml` | Nginx reverse proxy configuration (ports 80/443) |
| `deploy/.env.prod.example` | Template สำหรับ environment variables |
| `deploy/nginx/nginx.conf` | Nginx configuration พร้อม WebSocket support |
| `deploy/deploy.sh` | Automated deployment script |
| `deploy/DEVELOPMENT_DELIVERABLE.md` | เอกสารนี้ |

---

## 2. Dockerfile.prod

### Key Features
- **Multi-stage build**: Builder + Production stages ลด image size
- **Non-root user**: รันด้วย user `app` (UID 10001) เพื่อ security
- **Production dependencies only**: ติดตั้งเฉพาะ dependencies ที่จำเป็น
- **Health check**: Built-in health check endpoint `/api/health`
- **Security hardening**: Read-only root filesystem, no new privileges

### Ports
- `8790` - Main application port

### Build Commands
```bash
cd deploy
docker build -f Dockerfile.prod -t xau-app:latest ..
```

---

## 3. docker-compose.prod.yml

### Services
- **app**: Main application container

### Security Features
- Non-root user (10001:10001)
- `no-new-privileges:true`
- Read-only root filesystem
- Capability dropping (drop ALL, add only NET_BIND_SERVICE)
- tmpfs for temporary files
- Resource limits (CPU: 2.0, Memory: 2G)

### Volumes
- `app-data`: SQLite database persistence
- `app-logs`: Application logs persistence

### Required Environment Variables
```bash
OAUTH_ENCRYPTION_SECRET  # Required - 32 bytes hex
INBOX_WEBHOOK_SECRET     # Required - webhook auth
```

### Optional Environment Variables
```bash
API_AUTH_TOKEN           # API authentication
ALLOWED_ORIGINS          # CORS origins
ALLOWED_ORIGIN_SUFFIXES  # CORS suffixes (default: .ts.net)
OAUTH_GITHUB_CLIENT_ID   # GitHub OAuth
OAUTH_GITHUB_CLIENT_SECRET
OAUTH_GOOGLE_CLIENT_ID   # Google OAuth
OAUTH_GOOGLE_CLIENT_SECRET
OPENAI_API_KEY           # OpenAI integration
GOOGLE_CLOUD_PROJECT     # Google Cloud
GOOGLE_CLOUD_PROJECT_ID
```

---

## 4. Nginx Configuration (docker-compose.nginx.yml)

รองรับการรัน Nginx เป็น reverse proxy สำหรับ ports 80 และ 443

### Usage
```bash
cd deploy
docker-compose -f docker-compose.prod.yml -f docker-compose.nginx.yml up -d
```

### Features
- WebSocket support (`/ws`)
- Reverse proxy to app:8790
- Ready for SSL/TLS configuration

---

## 5. Quick Start (Deployment Steps)

### 5.1 Prepare Environment
```bash
cd deploy
cp .env.prod.example .env
# Edit .env and set required secrets
```

### 5.2 Generate Secrets
```bash
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
```

### 5.3 Deploy
```bash
# Option 1: Using deploy script (Unix/Mac)
./deploy.sh

# Option 2: Manual (Windows/Linux/Mac)
docker-compose -f docker-compose.prod.yml up -d --build

# Option 3: With Nginx (ports 80/443)
docker-compose -f docker-compose.prod.yml -f docker-compose.nginx.yml up -d --build
```

### 5.4 Verify
```bash
# Check health
curl http://localhost:8790/api/health

# View logs
docker-compose -f docker-compose.prod.yml logs -f

# Check container status
docker-compose -f docker-compose.prod.yml ps
```

---

## 6. Dependencies Summary

### Runtime Dependencies (from package.json)
- Node.js >= 22
- pnpm 10.30.1
- Express 5.x
- React 19.x
- WebSocket (ws)
- SQLite (via better-sqlite3)

### Build Dependencies
- TypeScript 5.9.x
- Vite 7.x
- Tailwind CSS 4.x

### External Services (Optional)
- GitHub OAuth
- Google OAuth
- OpenAI API
- Telegram/Discord webhooks

---

## 7. Testing Checklist

Development Team ขอส่งต่อ checklist ให้ QA/QC:

- [ ] ตรวจสอบ Docker build ผ่าน
- [ ] ตรวจสอบ container start ได้
- [ ] ตรวจสอบ health check endpoint
- [ ] ตรวจสอบ API endpoints ทำงาน
- [ ] ตรวจสอบ WebSocket connections
- [ ] ตรวจสอบ database persistence
- [ ] ตรวสอบ log files เขียนได้
- [ ] ตรวจสอบ security configurations

---

## 8. Notes for DevSecOps

1. **SSL Certificates**: Nginx config พร้อมสำหรับ SSL, ต้อง mount certificates ที่ `./nginx/ssl/`
2. **Firewall**: ต้องเปิด ports 80, 443, 8790
3. **Secrets Management**: ควรใช้ Docker secrets หรือ external vault สำหรับ production
4. **Backup**: SQLite database อยู่ที่ volume `app-data`

---

## 9. Rollback Plan

```bash
# Stop current deployment
docker-compose -f docker-compose.prod.yml down

# Revert to previous image (if tagged)
docker-compose -f docker-compose.prod.yml up -d

# Or rebuild from specific git commit
git checkout <commit-hash>
docker-compose -f docker-compose.prod.yml up -d --build
```

---

## 10. Deliverable Status

| Item | Status |
|------|--------|
| Source code verified | ✅ |
| Dependencies checked | ✅ |
| Dockerfile created | ✅ |
| docker-compose.yml created | ✅ |
| Nginx config created | ✅ |
| Deployment script created | ✅ |
| Documentation complete | ✅ |

**Status: COMPLETE** - พร้อมส่งมอบให้ Planning และ DevSecOps ดำเนินการต่อ

---

**Signed:** โบลต์ (Development Team)  
**Date:** 2026-03-24
