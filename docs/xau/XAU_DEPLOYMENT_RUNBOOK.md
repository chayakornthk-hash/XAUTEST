# XAU Deployment Runbook v0.1

> เอกสารสำหรับการ Deploy XAU Gold Trading Analysis บนเครื่อง Target
> 
> จัดทำโดย: Planning Team (คลิโอ)
> วันที่: 2026-03-24
> สถานะ: Draft v0.1 - รอข้อมูลเพิ่มเติมจากทีมต่างๆ

---

## 1. ภาพรวมการ Deploy

### 1.1 โปรเจกต์ Overview
- **ชื่อโปรเจกต์:** XAU Gold Trading Analysis Platform
- **รายละเอียด:** เว็บ AI วิเคราะห์กราฟทองคำแบบ real-time
- **Target Machine:** เครื่องปัจจุบัน (Local Deployment)

### 1.2 Architecture สำหรับ Local Deploy

```
┌─────────────────────────────────────────────────────────────────┐
│                         Users                                  │
│              (Browser - Chrome/Firefox/Edge)                   │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                    Nginx Reverse Proxy                         │
│              (Port 80/443 → Port 3000/8790)                    │
└─────────────────────────────────────────────────────────────────┘
                              │
              ┌───────────────┴───────────────┐
              ▼                               ▼
┌──────────────────────────┐    ┌──────────────────────────┐
│   Frontend (React/Vite)  │    │   Backend API (Node.js)  │
│      Port: 3000         │    │      Port: 8790         │
└──────────────────────────┘    └──────────────────────────┘
                                         │
                                         ▼
                              ┌─────────────────────┐
                              │   SQLite Database   │
                              │   (Local File)      │
                              └─────────────────────┘
```

---

## 2. Infrastructure Checklist

### 2.1 Runtime Environment (DevSecOps)

| รายการ | สถานะ | ผู้รับผิดชอบ |
|--------|-------|-------------|
| Docker Engine ติดตั้งแล้ว | ⏳ รอตรวจสอบ | DevSecOps |
| Docker Compose ติดตั้งแล้ว | ⏳ รอตรวจสอบ | DevSecOps |
| Node.js >= 22 ติดตั้งแล้ว | ⏳ รอตรวจสอบ | DevSecOps |
| Ports 80, 443, 3000, 8790 เปิดแล้ว | ⏳ รอตรวจสอบ | DevSecOps |
| SSL Certificate พร้อม | ⏳ รอตรวจสอบ | DevSecOps |
| Nginx ติดตั้งแล้ว | ⏳ รอตรวจสอบ | DevSecOps |

### 2.2 Network Configuration

```yaml
Required Ports:
  - 80:   HTTP (redirect to HTTPS)
  - 443:  HTTPS (Production)
  - 3000: Frontend Development
  - 8790: Backend API

Firewall Rules:
  - Allow inbound 80/tcp from anywhere
  - Allow inbound 443/tcp from anywhere
  - Allow inbound 3000/tcp from localhost only (dev)
  - Allow inbound 8790/tcp from localhost only (dev)
```

---

## 3. Dependency Matrix

### 3.1 System Dependencies

| Component | Version | Required By | Install Method |
|-----------|---------|-------------|----------------|
| Node.js | >= 22 | Frontend + Backend | Docker / nvm |
| pnpm | >= 10.30.1 | Package Management | npm install -g |
| Docker | >= 24.0 | Containerization | Official repo |
| Docker Compose | >= 2.20 | Multi-container | Bundled with Docker |
| Nginx | >= 1.24 | Reverse Proxy | apt/yum |
| Git | >= 2.40 | Source Control | apt/yum |

### 3.2 Application Dependencies

```yaml
Frontend:
  Framework: React 19 + Vite 7
  Styling: Tailwind CSS 4
  Icons: Lucide React
  Routing: React Router 7
  State: (TBD - Zustand/Redux)

Backend:
  Runtime: Node.js 22
  Framework: Express.js 5
  Database: SQLite (better-sqlite3)
  WebSocket: ws library
  Validation: Zod 4
  
AI/ML: (Future)
  Python: >= 3.11
  Framework: FastAPI / Flask
  ML Library: TensorFlow.js / PyTorch
```

### 3.3 External Services

| Service | Purpose | Status |
|---------|---------|--------|
| Gold Price API | Real-time XAU/USD data | ⏳ รอตัดสินใจ (Yahoo Finance / Alpha Vantage / อื่นๆ) |
| News API | ข่าวสารตลาดทองคำ | ⏳ Optional |
| OAuth Provider | Authentication (GitHub/Google) | ⏳ รอ Configuration |

---

## 4. Deployment Steps

### Phase 1: Pre-deployment (ทีมละ 20-30 นาที)

#### Development Team
- [ ] ตรวจสอบ source code ให้สมบูรณ์
- [ ] สร้าง/อัปเดต Dockerfile
- [ ] สร้าง/อัปเดต docker-compose.yml
- [ ] รัน build ทดสอบ locally
- [ ] สร้าง .env.example พร้อมค่า default

#### Design Team
- [ ] Optimize UI assets (images, icons, fonts)
- [ ] สร้าง design handoff document
- [ ] ระบุ responsive breakpoints
- [ ] ระบุ dark/light mode specs

#### QA/QC Team
- [ ] สร้าง smoke test suite
- [ ] API health check script
- [ ] Page load validation script
- [ ] Critical user flow tests

#### DevSecOps Team
- [ ] ตรวจสอบ runtime environment
- [ ] Verify ports 80/443/3000/8790
- [ ] สร้าง nginx configuration
- [ ] เตรียม SSL certificate
- [ ] Security baseline scan

#### Operations Team
- [ ] ตรวจสอบ monitoring stack
- [ ] สร้าง health check endpoints
- [ ] เตรียม alerting rules
- [ ] Verify backup/restore procedure

### Phase 2: Deployment Execution

```bash
# 1. Clone/Update Repository
git clone <repository-url> /opt/xau
cd /opt/xau

# 2. Environment Setup
cp .env.example .env
# แก้ไข .env ตาม environment จริง

# 3. Build Application
pnpm install --frozen-lockfile
pnpm build

# 4. Start Services (Docker Mode)
docker-compose up -d

# หรือ Start Services (Native Mode)
pnpm start

# 5. Verify Deployment
curl http://localhost:8790/api/health
curl http://localhost:3000
```

### Phase 3: Post-deployment Verification

- [ ] Smoke tests ผ่านทั้งหมด
- [ ] API health check ผ่าน
- [ ] Frontend load ได้ปกติ
- [ ] WebSocket connection ทำงาน
- [ ] Database connection ปกติ
- [ ] SSL certificate ถูกต้อง
- [ ] Logs ไม่มี error ร้ายแรง

---

## 5. Rollback Procedure

### 5.1 Automatic Rollback Triggers

```yaml
Triggers:
  - Health check failures > 10%
  - Error rate > 5% นาน 5 นาที
  - Response time > 10 วินาที นาน 3 นาที
  - Memory usage > 90% นาน 5 นาที
  - CPU usage > 95% นาน 5 นาที
```

### 5.2 Manual Rollback Steps

```bash
# Docker Mode
# 1. Stop current version
docker-compose down

# 2. Switch to previous image tag
docker-compose pull <previous-tag>
docker-compose up -d

# Native Mode
# 1. Stop current process
pkill -f "node.*xau"

# 2. Checkout previous version
git checkout <previous-commit>

# 3. Rebuild and restart
pnpm install
pnpm build
pnpm start
```

### 5.3 Rollback Verification

- [ ] ระบบกลับมาทำงานปกติ
- [ ] Health check ผ่าน
- [ ] Error rate กลับสู่ปกติ
- [ ] แจ้งทีมผ่าน Slack/Discord

---

## 6. Monitoring & Alerting

### 6.1 Health Check Endpoints

```yaml
Endpoint: GET /api/health
Response:
  status: "healthy" | "degraded" | "unhealthy"
  timestamp: ISO8601
  version: string
  checks:
    database: "ok" | "error"
    api: "ok" | "error"
    websocket: "ok" | "error"
```

### 6.2 Key Metrics

| Metric | Warning | Critical |
|--------|---------|----------|
| CPU Usage | > 70% | > 90% |
| Memory Usage | > 80% | > 95% |
| Disk Usage | > 80% | > 90% |
| Response Time | > 3s | > 10s |
| Error Rate | > 1% | > 5% |
| Active Connections | > 500 | > 1000 |

---

## 7. Action Items จากทีมต่างๆ

### Development (อาเรีย)
- [ ] สร้าง Dockerfile สำหรับ XAU project
- [ ] สร้าง docker-compose.yml
- [ ] จัดทาง environment variables list
- [ ] สร้าง health check endpoints
- [ ] เวลา: 30 นาที

### Design (พิกเซล)
- [ ] Optimize UI assets
- [ ] สร้าง design handoff document
- [ ] ระบุ responsive breakpoints
- [ ] ระบุ dark/light mode specs
- [ ] เวลา: 20 นาที

### QA/QC (ฮอว์ก)
- [ ] สร้าง smoke test suite
- [ ] API health check script
- [ ] Page load validation
- [ ] Health check script
- [ ] เวลา: 25 นาที

### DevSecOps (วอลต์)
- [ ] ตรวจสอบ runtime environment
- [ ] Verify ports
- [ ] สร้าง nginx config
- [ ] SSL certificate
- [ ] เวลา: 20 นาที

### Operations (แอตลาส)
- [ ] ตรวจสอบ monitoring stack
- [ ] Health check endpoints
- [ ] Alerting rules
- [ ] Backup/restore procedure
- [ ] เวลา: 25 นาที

---

## 8. Checklist ก่อน Deploy

### 8.1 Code & Build
- [ ] Source code อยู่บน repository
- [ ] Dockerfile สมบูรณ์
- [ ] docker-compose.yml สมบูรณ์
- [ ] Build ผ่าน locally
- [ ] .env.example อัปเดตล่าสุด

### 8.2 Security
- [ ] ไม่มี hardcoded secrets
- [ ] Environment variables ถูกต้อง
- [ ] SSL certificate พร้อม
- [ ] Firewall rules ถูกต้อง

### 8.3 Testing
- [ ] Smoke tests ผ่าน
- [ ] API tests ผ่าน
- [ ] Integration tests ผ่าน

### 8.4 Operations
- [ ] Monitoring พร้อม
- [ ] Logs rotation ตั้งค่าแล้ว
- [ ] Backup schedule ตั้งค่าแล้ว
- [ ] Rollback plan พร้อม

---

## 9. Timeline สรุป

| Phase | Duration | ทีมที่เกี่ยวข้อง |
|-------|----------|-----------------|
| Pre-deployment | 30 นาที | ทุกทีม (ขนานกัน) |
| Deployment | 10-15 นาที | DevSecOps + Development |
| Verification | 10 นาที | QA/QC |
| **รวม** | **~50-55 นาที** | |

---

## 10. Dependencies ข้ามทีม

### รอจาก Development
- [ ] Docker image
- [ ] Environment variables list
- [ ] Health check endpoints

### รอจาก Design
- [ ] Optimized assets
- [ ] Design handoff document

### รอจาก QA/QC
- [ ] Smoke test suite
- [ ] Test scripts

### รอจาก DevSecOps
- [ ] Infrastructure checklist
- [ ] Nginx config
- [ ] SSL certificate

### รอจาก Operations
- [ ] Monitoring config
- [ ] Alerting rules
- [ ] Runbook

---

**เอกสารจัดทำโดย:** Planning Team (คลิโอ)  
**วันที่จัดทำ:** 2026-03-24  
**เวอร์ชัน:** v0.1  
**สถานะ:** Draft - รอข้อมูลจากทีมต่างๆ

---

## ภาคผนวก: คำสั่งด่วนสำหรับ Deploy

```bash
# Quick Deploy (หลังจากมี Dockerfile + docker-compose.yml)
git pull origin main
docker-compose pull
docker-compose up -d
docker-compose ps
curl http://localhost:8790/api/health

# View Logs
docker-compose logs -f

# Restart
docker-compose restart

# Stop
docker-compose down
```
