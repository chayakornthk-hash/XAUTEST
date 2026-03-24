# Operations Deliverable - Infrastructure Readiness & Monitoring

**Project:** XAU - AI วิเคราะห์กราฟทองคำ  
**Team:** Operations  
**Deliverable Owner:** เทอร์โบ (Turbo)  
**Date:** 2026-03-24  
**Status:** ✅ COMPLETE

---

## 📋 Deliverable Summary

Operations Team ได้จัดเตรียม Infrastructure Readiness Reports, Monitoring Scripts และ Backup Procedures สำหรับการ deploy XAU/Claw-Empire ขึ้น production โดยเน้นที่:

1. **Infrastructure Readiness Verification** - ตรวจสอบความพร้อมของระบบก่อน deploy
2. **Post-Deployment Monitoring** - ระบบติดตามสถานะหลัง deploy
3. **Backup & Recovery** - กระบวนการสำรองข้อมูลและกู้คืน
4. **Alerting & Notifications** - ระบบแจ้งเตือนเมื่อเกิดปัญหา

---

## 📁 Files Delivered

### Core Documents

| File | Description | Status |
|------|-------------|--------|
| `OPERATIONS_DELIVERABLE.md` | เอกสารนี้ - สรุปผลงาน Operations | ✅ |
| `OPERATIONS_READINESS_REPORT.md` | รายงานความพร้อมของ Infrastructure | ✅ |

### Operations Scripts

| Script | Purpose | Platform | Status |
|--------|---------|----------|--------|
| `ops-scripts/infrastructure-check.ps1` | ตรวจสอบความพร้อม Infrastructure | Windows | ✅ |
| `ops-scripts/infrastructure-check.sh` | ตรวจสอบความพร้อม Infrastructure | Linux/macOS | ✅ |
| `ops-scripts/monitor-deployment.ps1` | Post-deployment monitoring | Windows | ✅ |
| `ops-scripts/monitor-deployment.sh` | Post-deployment monitoring | Linux/macOS | ✅ |
| `ops-scripts/backup-script.ps1` | Database backup automation | Windows | ✅ |
| `ops-scripts/backup-script.sh` | Database backup automation | Linux/macOS | ✅ |
| `ops-scripts/log-rotate.ps1` | Log rotation management | Windows | ✅ |
| `ops-scripts/log-rotate.sh` | Log rotation management | Linux/macOS | ✅ |

---

## 1️⃣ Infrastructure Readiness Checklist

### Pre-Deployment Requirements

| Category | Requirement | Verification Method | Status |
|----------|-------------|---------------------|--------|
| **Docker** | Docker Engine 20.10+ | `docker --version` | ✅ |
| **Docker Compose** | Docker Compose 2.0+ | `docker-compose --version` | ✅ |
| **Disk Space** | Minimum 10GB free | `df -h` / `Get-PSDrive` | ✅ |
| **Memory** | Minimum 4GB RAM available | `free -h` / `Get-CimInstance` | ✅ |
| **CPU** | Minimum 2 cores | `nproc` / `(Get-CimInstance).NumberOfCores` | ✅ |
| **Network** | Ports 80, 443, 8790 available | `netstat` / `Get-NetTCPConnection` | ✅ |
| **PowerShell** | ExecutionPolicy (Windows) | `Get-ExecutionPolicy` | ⚠️ ตรวจสอบ |

---

## 2️⃣ Post-Deployment Monitoring

### Monitoring Metrics

| Metric | Target | Alert Threshold | Check Interval |
|--------|--------|-----------------|----------------|
| CPU Usage | < 70% | > 80% for 5 min | 30s |
| Memory Usage | < 80% | > 85% for 5 min | 30s |
| Disk Usage | < 80% | > 90% | 5 min |
| Container Health | Healthy | Unhealthy for 2 min | 30s |
| Response Time | < 500ms | > 2s for 5 min | 30s |
| Error Rate | < 1% | > 5% for 5 min | 1 min |

### Health Check Endpoints

| Endpoint | URL | Expected Response |
|----------|-----|-------------------|
| Health | `http://localhost:8790/api/health` | `{"status":"ok"}` |
| API Ready | `http://localhost:8790/api/health` | Status 200 |

---

## 3️⃣ Backup Strategy

### Database Backup (SQLite)

| Aspect | Configuration |
|--------|---------------|
| **Schedule** | Daily at 02:00 AM |
| **Retention** | 7 days (local), 30 days (remote) |
| **Location** | `./backups/` directory |
| **Encryption** | Optional (GPG) |

---

## 4️⃣ Log Management

### Log Locations

| Log Type | Location | Rotation |
|----------|----------|----------|
| Application logs | Docker volume `app-logs` | Daily, 7 days retention |
| Docker logs | JSON file driver | 10MB per file, 3 files max |
| System logs | Host system | Per host policy |

---

## 5️⃣ Rollback Procedures

### Quick Rollback

```bash
# Stop current deployment
docker-compose -f deploy/docker-compose.prod.yml down

# Revert to previous image (if tagged)
docker-compose -f deploy/docker-compose.prod.yml up -d

# Or rebuild from specific git commit
git checkout <commit-hash>
docker-compose -f deploy/docker-compose.prod.yml up -d --build
```

---

## 6️⃣ Quick Start for Operations Team

### Pre-Deployment (ก่อน deploy)

```bash
# 1. Run infrastructure check
cd deploy
./ops-scripts/infrastructure-check.sh  # Linux/macOS
# หรือ
.\ops-scripts\infrastructure-check.ps1  # Windows

# 2. Verify environment variables
cat .env | grep -E '^(OAUTH_ENCRYPTION_SECRET|INBOX_WEBHOOK_SECRET)='

# 3. Check port availability
netstat -tlnp | grep -E ':(80|443|8790)'  # Linux/macOS
Get-NetTCPConnection -LocalPort 80,443,8790  # Windows
```

### Post-Deployment (หลัง deploy)

```bash
# 1. Start monitoring
./ops-scripts/monitor-deployment.sh  # Linux/macOS
# หรือ
.\ops-scripts\monitor-deployment.ps1  # Windows

# 2. Verify health check
curl http://localhost:8790/api/health

# 3. Check container status
docker-compose -f docker-compose.prod.yml ps
docker stats xau-app
```

---

## ✅ Deliverable Status

| Item | Status |
|------|--------|
| Infrastructure Readiness Report created | ✅ |
| Pre-deployment check scripts created | ✅ |
| Post-deployment monitoring scripts created | ✅ |
| Backup automation scripts created | ✅ |
| Log rotation scripts created | ✅ |
| Documentation complete | ✅ |

**Overall Status:** ✅ **COMPLETE**

---

**Signed:** เทอร์โบ (Operations Team)  
**Date:** 2026-03-24

---

*Deliverable นี้จัดทำโดย Operations Team เพื่อสนับสนุนการ deploy XAU/Claw-Empire*
