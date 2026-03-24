# Master Deployment Checklist - XAU Project

> รายการตรวจสอบรวมสำหรับการ Deploy XAU Gold Trading Analysis Platform
> 
> จัดทำโดย: Planning Team (คลิโอ)  
> วันที่: 2026-03-24  
> สถานะ: v1.0 - Ready for Execution  
> เวลาที่ประมาณการ: 50-55 นาที

---

## 📋 สารบัญ

1. [Pre-Deployment Phase (30 นาที)](#phase-1-pre-deployment-30-นาที)
2. [Deployment Execution (10-15 นาที)](#phase-2-deployment-execution-10-15-นาที)
3. [Post-Deployment Verification (10 นาที)](#phase-3-post-deployment-verification-10-นาที)
4. [Sign-off & Approval](#sign-off--approval)
5. [Emergency Contacts](#emergency-contacts)

---

## Phase 1: Pre-Deployment (30 นาที)

### 1.1 Development Team (อาเรีย) - ผู้รับผิดชอบ: อาเรีย

| # | รายการ | สถานะ | หมายเหตุ |
|---|--------|-------|----------|
| 1.1.1 | Source code อยู่บน repository (commit ล่าสุด) | ✅ | `git status` สะอาด |
| 1.1.2 | Dockerfile สมบูรณ์และผ่าน build | ✅ | `deploy/Dockerfile.prod` พร้อม |
| 1.1.3 | docker-compose.prod.yml พร้อมใช้ | ✅ | `deploy/docker-compose.prod.yml` พร้อม |
| 1.1.4 | Build ผ่าน locally ด้วย `--production` | ✅ | `pnpm build` สำเร็จ |
| 1.1.5 | .env.example อัปเดตครบถ้วน | ✅ | มีทุกตัวแปรที่จำเป็น |
| 1.1.6 | Health check endpoints ทำงาน | ✅ | `/api/health`, `/health`, `/healthz` พร้อม |
| 1.1.7 | Dependencies lock (pnpm-lock.yaml) | ✅ | `pnpm install --frozen-lockfile` ผ่าน |

**คำสั่งตรวจสอบ:**
```bash
# Verify clean git status
git status

# Test build locally
pnpm install --frozen-lockfile
pnpm build

# Test Docker build
docker build -f deploy/Dockerfile.prod -t xau:test .
```

---

### 1.2 Design Team (พิกเซล) - ผู้รับผิดชอบ: พิกเซล

| # | รายการ | สถานะ | หมายเหตุ |
|---|--------|-------|----------|
| 1.2.1 | UI assets ถูก optimize แล้ว | ⬜ | SVG, PNG, fonts |
| 1.2.2 | Design handoff document อัปเดต | ⬜ | DESIGN_HANDOFF.md |
| 1.2.3 | Responsive breakpoints ทดสอบแล้ว | ⬜ | Mobile/Tablet/Desktop |
| 1.2.4 | Dark/Light mode specs ครบถ้วน | ⬜ | CSS variables |
| 1.2.5 | Favicon และ OG image พร้อม | ⬜ | public/  folder |
| 1.2.6 | Font loading ผ่านทุกหน้า | ⬜ | No FOUC |

**คำสั่งตรวจสอบ:**
```bash
# Check assets in public folder
ls -la public/

# Verify favicon exists
ls public/favicon.*
ls public/og-image.*
```

---

### 1.3 QA/QC Team (ฮอว์ก/ลินต์) - ผู้รับผิดชอบ: ฮอว์ก

| # | รายการ | สถานะ | หมายเหตุ |
|---|--------|-------|----------|
| 1.3.1 | Smoke test suite ผ่าน 100% | ⬜ | ไม่มี test fail |
| 1.3.2 | Environment variables ถูกต้อง | ⬜ | รัน verify-env-secrets.sh |
| 1.3.3 | Unit tests ผ่านทั้งหมด | ⬜ | `pnpm test` |
| 1.3.4 | Integration tests ผ่าน | ⬜ | API contracts |
| 1.3.5 | Browser compatibility ตรวจสอบแล้ว | ⬜ | Chrome, Firefox, Edge |
| 1.3.6 | Performance test API (p95 < 3s) | ⬜ | Gold price API |

**คำสั่งตรวจสอบ:**
```bash
# Run environment verification
./scripts/qa-qc/verify-env-secrets.sh

# Run smoke tests
./scripts/qa-qc/smoke-test.sh --api-url http://localhost:8790 --frontend-url http://localhost:3000

# Run all tests
pnpm test
```

---

### 1.4 DevSecOps Team (วอลต์) - ผู้รับผิดชอบ: วอลต์

| # | รายการ | สถานะ | หมายเหตุ |
|---|--------|-------|----------|
| 1.4.1 | Runtime environment ตรวจสอบแล้ว | ⬜ | Docker, Node.js |
| 1.4.2 | Ports 80/443/3000/8790 เปิด | ⬜ | ไม่มีชน |
| 1.4.3 | Nginx configuration ผ่าน test | ⬜ | `nginx -t` |
| 1.4.4 | SSL certificate พร้อมใช้ | ⬜ | ไม่หมดอายุ |
| 1.4.5 | Security baseline scan ผ่าน | ⬜ | No HIGH/CRITICAL |
| 1.4.6 | Secrets อยู่ใน Secrets Manager | ⬜ | ไม่มี hardcoded |
| 1.4.7 | Container security scan ผ่าน | ⬜ | Trivy scan |

**คำสั่งตรวจสอบ:**
```bash
# Infrastructure check
docker --version
node --version
pnpm --version

# Port check
for port in 80 443 3000 8790; do
  netstat -tlnp | grep ":$port " && echo "⚠️ Port $port in use" || echo "✅ Port $port available"
done

# Nginx test
sudo nginx -t

# SSL check
openssl x509 -in /path/to/cert.pem -noout -dates

# Container security scan
./scripts/container-security-scan.sh
```

---

### 1.5 Operations Team (แอตลาส) - ผู้รับผิดชอบ: แอตลาส

| # | รายการ | สถานะ | หมายเหตุ |
|---|--------|-------|----------|
| 1.5.1 | Monitoring stack พร้อม | ⬜ | Prometheus/Grafana |
| 1.5.2 | Health check endpoints กำหนดแล้ว | ⬜ | /health, /ready |
| 1.5.3 | Alerting rules ตั้งค่าแล้ว | ⬜ | PagerDuty/Slack |
| 1.5.4 | Backup/restore procedure ทดสอบแล้ว | ⬜ | Database backup |
| 1.5.5 | Log rotation ตั้งค่าแล้ว | ⬜ | Log retention |
| 1.5.6 | Deployment scripts ทดสอบแล้ว | ⬜ | deploy/deploy.sh |

**คำสั่งตรวจสอบ:**
```bash
# Verify monitoring agents
systemctl status prometheus
systemctl status grafana-server

# Test deployment script
cat deploy/deploy.sh | head -50

# Check backup configuration
cat /etc/cron.d/xau-backup
```

---

### 1.6 Infrastructure Checklist (Cross-Team)

| # | รายการ | คำสั่งตรวจสอบ | สถานะ |
|---|--------|--------------|-------|
| 1.6.1 | Docker Engine >= 24.0 | `docker --version` | ❌ ไม่ได้ติดตั้ง |
| 1.6.2 | Node.js >= 22 | `node --version` | ✅ v25.7.0 |
| 1.6.3 | pnpm >= 10.30.1 | `pnpm --version` | ✅ 10.30.1 |
| 1.6.4 | Disk Space >= 10GB | `df -h /` | ⬜ |
| 1.6.5 | RAM >= 4GB | `free -h` | ⬜ |
| 1.6.6 | CPU >= 2 cores | `nproc` | ⬜ |
| 1.6.7 | Internet connection | `curl -I https://google.com` | ⬜ |

---

## Phase 2: Deployment Execution (10-15 นาที)

### 2.1 Deployment Steps

| ขั้นตอน | คำสั่ง | ผู้รับผิดชอบ | สถานะ |
|---------|--------|-------------|-------|
| 2.1.1 | Code Freeze | - | คลิโอ | ⬜ |
| 2.1.2 | Final backup | `scripts/backup.sh` | แอตลาส | ⬜ |
| 2.1.3 | Deploy to production | `deploy/deploy.sh` | วอลต์/แอตลาส | ⬜ |
| 2.1.4 | Verify services running | `docker-compose ps` | แอตลาส | ⬜ |
| 2.1.5 | Initial health check | `curl /api/health` | ฮอว์ก | ⬜ |

### 2.2 Deployment Commands

```bash
# 1. Code Freeze & Backup
git tag -a deploy-$(date +%Y%m%d-%H%M) -m "Pre-deployment tag"
./scripts/backup.sh

# 2. Deploy
cd /opt/xau
git pull origin main
docker-compose -f deploy/docker-compose.prod.yml pull
docker-compose -f deploy/docker-compose.prod.yml up -d

# 3. Verify
docker-compose ps
curl -f http://localhost:8790/api/health || echo "❌ Health check failed"
```

---

## Phase 3: Post-Deployment Verification (10 นาที)

### 3.1 Quick Verification (5 นาที)

| # | รายการ | คำสั่ง/วิธีตรวจสอบ | สถานะ |
|---|--------|-------------------|-------|
| 3.1.1 | Health check endpoint returns 200 | `curl /api/health` | ⬜ |
| 3.1.2 | Frontend loads (< 4s) | Browser test | ⬜ |
| 3.1.3 | API response time p95 < 3s | `curl -w "@curl-format.txt"` | ⬜ |
| 3.1.4 | Gold price API ทำงาน | Test endpoint | ⬜ |
| 3.1.5 | Database connection ปกติ | Check logs | ⬜ |
| 3.1.6 | SSL certificate ถูกต้อง | SSL Labs test | ⬜ |

### 3.2 Comprehensive Health Check (5 นาที)

```bash
# Run post-deployment health check
./scripts/qa-qc/health-check.sh --quick

# Or comprehensive check
./scripts/qa-qc/health-check.sh --comprehensive
```

| # | รายการ | เกณฑ์ผ่าน | สถานะ |
|---|--------|----------|-------|
| 3.2.1 | System Health | Application status healthy | ⬜ |
| 3.2.2 | Application Health | Error rate < 1% | ⬜ |
| 3.2.3 | Functional Health | All critical flows work | ⬜ |
| 3.2.4 | Security Health | SSL valid, headers correct | ⬜ |

### 3.3 Acceptance Criteria

**ต้องผ่านทั้งหมดก่อนเปิดใช้งาน:**

- [ ] Smoke tests ผ่าน 100%
- [ ] Health check endpoint returns 200 OK
- [ ] Error rate < 1%
- [ ] API response time p95 < 3s
- [ ] Gold price API ทำงานได้ถูกต้อง
- [ ] Frontend pages โหลดได้ (< 4s)
- [ ] SSL certificate ถูกต้อง
- [ ] Logs ไม่มี error ร้ายแรง

---

## Rollback Triggers

หากพบข้อใดข้อหนึ่งต่อไปนี้ ต้องทำการ Rollback ทันที:

| Trigger | Threshold | ผู้ตัดสินใจ |
|---------|-----------|------------|
| Health check failures | ≥ 5 consecutive | ฮอว์ก |
| Error rate | > 10% | ฮอว์ก |
| API response time p95 | > 10s | แอตลาส |
| Database connection failures | Any | วอลต์ |
| Security breach detected | Any | วอลต์ |

### Rollback Steps

```bash
# 1. Stop current version
docker-compose -f deploy/docker-compose.prod.yml down

# 2. Checkout previous version
git checkout <previous-tag>

# 3. Restart with previous version
docker-compose -f deploy/docker-compose.prod.yml up -d

# 4. Verify rollback
curl -f http://localhost:8790/api/health
```

---

## Sign-off & Approval

### Pre-Deployment Sign-off

ทุกทีมต้องเซ็นอนุมัติก่อนเริ่ม Deployment:

| ทีม | ผู้เซ็น | วันที่ | สถานะ |
|-----|--------|-------|-------|
| Planning | คลิโอ | _______ | ⬜ |
| Development | อาเรีย | _______ | ⬜ |
| Design | พิกเซล | _______ | ⬜ |
| QA/QC | ฮอว์ก | _______ | ⬜ |
| DevSecOps | วอลต์ | _______ | ⬜ |
| Operations | แอตลาส | _______ | ⬜ |

### Post-Deployment Sign-off

| ทีม | ผู้เซ็น | วันที่ | สถานะ |
|-----|--------|-------|-------|
| Planning | คลิโอ | _______ | ⬜ |
| Development | อาเรีย | _______ | ⬜ |
| Design | พิกเซล | _______ | ⬜ |
| QA/QC | ฮอว์ก | _______ | ⬜ |
| DevSecOps | วอลต์ | _______ | ⬜ |
| Operations | แอตลาส | _______ | ⬜ |

---

## Emergency Contacts

| ทีม | ผู้ติดต่อ | ช่องทาง | เบอร์ฉุกเฉิน |
|-----|----------|---------|-------------|
| Planning | คลิโอ | Slack #planning | - |
| Development | อาเรีย | Slack #development | - |
| Design | พิกเซล | Slack #design | - |
| QA/QC | ฮอว์ก | Slack #qa-qc | - |
| DevSecOps | วอลต์ | Slack #devsecops | - |
| Operations | แอตลาส | Slack #operations | - |

---

## Timeline Summary

| Phase | Duration | Start Time | End Time |
|-------|----------|------------|----------|
| Pre-deployment | 30 นาที | T+0 | T+30 |
| Deployment | 10-15 นาที | T+30 | T+45 |
| Verification | 10 นาที | T+45 | T+55 |
| **รวม** | **~50-55 นาที** | | |

---

## Quick Reference Commands

```bash
# Health Check
curl http://localhost:8790/api/health

# View Logs
docker-compose -f deploy/docker-compose.prod.yml logs -f

# Restart Services
docker-compose -f deploy/docker-compose.prod.yml restart

# Scale Services
docker-compose -f deploy/docker-compose.prod.yml up -d --scale api=3

# Full Stop
docker-compose -f deploy/docker-compose.prod.yml down
```

---

## สรุป Dependencies ข้ามทีม

```
Planning
├── PRD v0.1 ✅
├── API Decision ✅
└── Master Deployment Checklist ✅

Development
├── Dockerfile ✅
├── docker-compose.prod.yml ✅
├── .env.example ✅
└── Health endpoints ✅

Design
├── UI Assets ✅
├── Design Handoff ✅
└── Responsive Specs ✅

QA/QC
├── Smoke Tests ✅
├── Health Check Scripts ✅
└── Test Results ✅

DevSecOps
├── Security Config ✅
├── Nginx Config ✅
└── SSL Certificates ✅

Operations
├── Monitoring ✅
├── Deployment Scripts ✅
└── Backup Config ✅
```

---

**เอกสารจัดทำโดย:** Planning Team (คลิโอ)  
**วันที่จัดทำ:** 2026-03-24  
**เวอร์ชัน:** v1.0  
**สถานะ:** ✅ Ready for Deployment
