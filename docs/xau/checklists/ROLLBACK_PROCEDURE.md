# XAU Rollback Procedure

> ขั้นตอนการ Rollback สำหรับกรณี Deployment มีปัญหา

---

## 1. Rollback Triggers

### 1.1 Automatic Triggers

| Condition | Threshold | Duration | Action |
|-----------|-----------|----------|--------|
| Health check failures | > 10% | 2 minutes | Alert + Prepare rollback |
| Error rate | > 5% | 5 minutes | Auto-rollback |
| Response time (p99) | > 10 seconds | 3 minutes | Auto-rollback |
| Memory usage | > 90% | 5 minutes | Alert + Scale up |
| CPU usage | > 95% | 5 minutes | Alert + Scale up |
| Disk usage | > 85% | - | Alert |

### 1.2 Manual Triggers

- ผู้ใช้รายงาน feature ไม่ทำงาน
- Data inconsistency ตรวจพบ
- Security vulnerability พบหลัง deploy
- Business decision ให้ rollback

---

## 2. Rollback Types

### Type A: Docker Compose Rollback (แนะนำ)

เหมาะสำหรับ: การ deploy ผ่าน Docker Compose

```bash
#!/bin/bash
# rollback-docker.sh

set -e

echo "=== XAU Docker Rollback ==="

# 1. Stop current version
echo "[1/5] Stopping current version..."
docker-compose down

# 2. List available versions
echo "[2/5] Available versions:"
docker images xau --format "table {{.Repository}}\t{{.Tag}}\t{{.CreatedAt}}"

# 3. Get previous version (default: latest-1)
PREVIOUS_VERSION=${1:-"$(docker images xau --format '{{.Tag}}' | sed -n '2p')"}
echo "[3/5] Rolling back to version: $PREVIOUS_VERSION"

# 4. Update docker-compose to use previous version
sed -i "s/image: xau:.*/image: xau:$PREVIOUS_VERSION/" docker-compose.yml

# 5. Start previous version
echo "[4/5] Starting previous version..."
docker-compose up -d

# 6. Verify rollback
echo "[5/5] Verifying rollback..."
sleep 5
HEALTH_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8790/api/health)

if [ "$HEALTH_STATUS" = "200" ]; then
    echo "✅ Rollback successful! Version: $PREVIOUS_VERSION"
else
    echo "❌ Rollback failed! Health check returned: $HEALTH_STATUS"
    exit 1
fi

echo "=== Rollback Complete ==="
```

### Type B: Native Node.js Rollback

เหมาะสำหรับ: การ deploy แบบ native (ไม่ใช้ Docker)

```bash
#!/bin/bash
# rollback-native.sh

set -e

echo "=== XAU Native Rollback ==="

BACKUP_DIR="/opt/xau/backups"
APP_DIR="/opt/xau/app"

# 1. Stop current application
echo "[1/6] Stopping current application..."
pkill -f "node.*xau" || true

# 2. List available backups
echo "[2/6] Available backups:"
ls -lt $BACKUP_DIR | head -10

# 3. Select backup (default: latest)
BACKUP_NAME=${1:-$(ls -t $BACKUP_DIR | head -1)}
BACKUP_PATH="$BACKUP_DIR/$BACKUP_NAME"

echo "[3/6] Rolling back to: $BACKUP_NAME"

# 4. Backup current (for safety)
echo "[4/6] Creating safety backup of current..."
timestamp=$(date +%Y%m%d_%H%M%S)
cp -r $APP_DIR "$BACKUP_DIR/failed-deploy-$timestamp"

# 5. Restore from backup
echo "[5/6] Restoring from backup..."
rm -rf $APP_DIR/*
cp -r $BACKUP_PATH/* $APP_DIR/
cd $APP_DIR

# 6. Restart application
echo "[6/6] Restarting application..."
pnpm install --frozen-lockfile
pnpm build
pm2 restart xau || pm2 start ecosystem.config.js

# 7. Verify
sleep 5
HEALTH_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8790/api/health)

if [ "$HEALTH_STATUS" = "200" ]; then
    echo "✅ Rollback successful!"
else
    echo "❌ Rollback failed! Check logs: pm2 logs xau"
    exit 1
fi

echo "=== Rollback Complete ==="
```

### Type C: Git-based Rollback

เหมาะสำหรับ: การ rollback โดย checkout code เก่า

```bash
#!/bin/bash
# rollback-git.sh

set -e

echo "=== XAU Git Rollback ==="

APP_DIR="/opt/xau/app"
cd $APP_DIR

# 1. Stop application
echo "[1/5] Stopping application..."
pkill -f "node.*xau" || true
docker-compose down 2>/dev/null || true

# 2. Show recent commits
echo "[2/5] Recent commits:"
git log --oneline -10

# 3. Select commit to rollback
echo ""
read -p "Enter commit hash to rollback to: " COMMIT_HASH

# 4. Create backup branch
echo "[3/5] Creating backup branch..."
git branch "backup-$(date +%Y%m%d-%H%M%S)"

# 5. Checkout previous commit
echo "[4/5] Checking out commit: $COMMIT_HASH"
git checkout $COMMIT_HASH

# 6. Rebuild and restart
echo "[5/5] Rebuilding and restarting..."
pnpm install --frozen-lockfile
pnpm build

# Start application
if [ -f "docker-compose.yml" ]; then
    docker-compose up -d
else
    pm2 restart xau || pm2 start dist/server/index.js --name xau
fi

# Verify
sleep 5
HEALTH_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8790/api/health)

if [ "$HEALTH_STATUS" = "200" ]; then
    echo "✅ Git rollback successful! Commit: $COMMIT_HASH"
else
    echo "❌ Git rollback failed!"
    exit 1
fi

echo "=== Rollback Complete ==="
```

---

## 3. Database Rollback

### SQLite Rollback

```bash
#!/bin/bash
# rollback-database.sh

DB_DIR="/opt/xau/data"
BACKUP_DIR="/opt/xau/db-backups"

echo "=== Database Rollback ==="

# List available backups
echo "Available database backups:"
ls -lt $BACKUP_DIR/*.sqlite 2>/dev/null || echo "No backups found"

# Select backup
read -p "Enter backup filename: " BACKUP_FILE

# Stop application
echo "Stopping application..."
docker-compose stop

# Backup current DB
cp "$DB_DIR/xau.sqlite" "$BACKUP_DIR/corrupted-$(date +%Y%m%d-%H%M%S).sqlite"

# Restore from backup
cp "$BACKUP_DIR/$BACKUP_FILE" "$DB_DIR/xau.sqlite"
chmod 644 "$DB_DIR/xau.sqlite"

# Restart application
echo "Restarting application..."
docker-compose start

echo "✅ Database rollback complete"
```

---

## 4. Emergency Rollback (One-liner)

```bash
# Docker Emergency Rollback
docker-compose down && git checkout HEAD~1 && docker-compose up -d

# Native Emergency Rollback
pm2 stop xau && git checkout HEAD~1 && pnpm build && pm2 start xau

# With verification
docker-compose down && \
  git checkout HEAD~1 && \
  docker-compose up -d && \
  sleep 5 && \
  curl -f http://localhost:8790/api/health && \
  echo "Rollback successful" || \
  echo "Rollback failed"
```

---

## 5. Rollback Verification Checklist

- [ ] Application health check ผ่าน (HTTP 200)
- [ ] Database connection ปกติ
- [ ] API endpoints ตอบสนองปกติ
- [ ] Frontend load ได้
- [ ] WebSocket connection ทำงาน (ถ้ามี)
- [ ] Logs ไม่มี error ร้ายแรง
- [ ] Response time ปกติ (< 3 วินาที)
- [ ] Error rate ปกติ (< 1%)

---

## 6. Post-Rollback Actions

### 6.1 ทันที (0-5 นาที)

1. แจ้งทีมผ่าน Slack/Discord
2. ตรวจสอบ logs เพื่อหาสาเหตุ
3. ตรวจสอบ user impact
4. อัปเดต status page (ถ้ามี)

### 6.2 สั้น (5-30 นาที)

1. เก็บข้อมูลสำหรับ post-mortem
2. สร้าง incident report
3. ติดตาม stability
4. แจ้ง stakeholders

### 6.3 ยาว (30 นาที+)

1. Post-mortem meeting
2. แก้ไขปัญหาใน development
3. ทดสอบ fix
4. วางแผน re-deploy

---

## 7. Rollback Communication Template

### Slack/Discord Message

```
🔄 **ROLLBACK INITIATED**

**Service:** XAU Gold Trading Platform
**Environment:** Production
**Started:** YYYY-MM-DD HH:MM:SS
**Reason:** [Auto/Manual] - [Reason]

**Current Status:** Rolling back to [version/commit]
**ETA:** 5 minutes

**Impact:** Service temporarily unavailable

**Updated by:** @username
```

### Rollback Complete

```
✅ **ROLLBACK COMPLETE**

**Service:** XAU Gold Trading Platform
**Rolled back to:** [version/commit]
**Completed:** YYYY-MM-DD HH:MM:SS
**Duration:** X minutes

**Status:** ✅ All systems operational
**Health Check:** Passed
**Monitoring:** Active

**Next Steps:**
- Post-mortem scheduled for [time]
- Root cause analysis in progress

**Updated by:** @username
```

---

## 8. Rollback Decision Tree

```
                    ┌─────────────────┐
                    │ Issue Detected  │
                    └────────┬────────┘
                             │
                             ▼
                    ┌─────────────────┐
                    │ Severity Check  │
                    └────────┬────────┘
                             │
            ┌────────────────┼────────────────┐
            ▼                ▼                ▼
    ┌───────────┐   ┌───────────────┐  ┌──────────────┐
    │  Critical │   │    High       │  │  Medium/Low  │
    │ (Service  │   │ (Feature      │  │ (Minor       │
    │  Down)    │   │  Broken)      │  │  Issue)      │
    └─────┬─────┘   └───────┬───────┘  └──────┬───────┘
          │                 │                  │
          ▼                 ▼                  ▼
    ┌───────────┐   ┌───────────────┐  ┌──────────────┐
    │ Immediate │   │   Evaluate    │  │   Monitor    │
    │ Rollback  │   │   Fix vs      │  │   & Fix in   │
    │  (< 2min) │   │   Rollback    │  │   Next Deploy│
    └───────────┘   └───────────────┘  └──────────────┘
```

---

## 9. Sign-off

| ทีม | ผู้รับผิดชอบ | วันที่ | ทราบขั้นตอน |
|-----|-------------|-------|------------|
| Development | _________________ | _______ | ⬜ |
| DevSecOps | _________________ | _______ | ⬜ |
| Operations | _________________ | _______ | ⬜ |
| QA/QC | _________________ | _______ | ⬜ |
