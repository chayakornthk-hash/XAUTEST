# XAU Gold Trading Analysis - Environment & Secrets Verification v1.0

> เอกสารตรวจสอบ Environment Variables และ Secrets สำหรับ Production Deployment
> 
> จัดทำโดย: ลินต์ (QA/QC Team)
> วันที่: 2026-03-24
> สถานะ: Ready for Deployment

---

## 1. ภาพรวม

### 1.1 วัตถุประสงค์
ตรวจสอบว่า environment variables และ secrets ทั้งหมดถูกตั้งค่าอย่างถูกต้องและปลอดภัยก่อน deploy ขึ้น production

### 1.2 ขอบเขตการตรวจสอบ
- Environment Variables (non-sensitive)
- Secrets (sensitive data)
- Configuration Files
- Database Connection
- External API Keys

---

## 2. Required Environment Variables

### 2.1 Core Application Variables

| ตัวแปร | ค่าที่ต้องการ | ตัวอย่าง | ความสำคัญ |
|--------|--------------|----------|-----------|
| `NODE_ENV` | `production` | `production` | CRITICAL |
| `PORT` | number | `3000` | CRITICAL |
| `HOST` | IP/hostname | `0.0.0.0` | CRITICAL |
| `VITE_DEV` | `0` หรือไม่ตั้ง | `0` | HIGH |

### 2.2 Database Variables

| ตัวแปร | ค่าที่ต้องการ | ตัวอย่าง | ความสำคัญ |
|--------|--------------|----------|-----------|
| `DB_PATH` | absolute path | `/data/xau.db` | CRITICAL |
| `DATABASE_URL` | connection string | `postgresql://...` | ALTERNATIVE |

### 2.3 Security Variables

| ตัวแปร | ค่าที่ต้องการ | ตัวอย่าง | ความสำคัญ |
|--------|--------------|----------|-----------|
| `INBOX_WEBHOOK_SECRET` | random string (≥32 chars) | `xk9#mP2$vL7nQ4@wR8...` | CRITICAL |
| `JWT_SECRET` | random string (≥32 chars) | `hK9#mP2$vL7nQ4@wR8...` | CRITICAL |
| `ENCRYPTION_KEY` | hex string (32 bytes) | `a1b2c3d4e5f6...` | CRITICAL |

### 2.4 External API Variables

| ตัวแปร | ค่าที่ต้องการ | ตัวอย่าง | ความสำคัญ |
|--------|--------------|----------|-----------|
| `GOLD_API_KEY` | API key string | `AKIA...` หรือ `av=...` | CRITICAL |
| `GOLD_API_PROVIDER` | `yahoo` หรือ `alpha_vantage` | `yahoo` | HIGH |
| `GOLD_API_BASE_URL` | URL | `https://api.example.com` | HIGH |

### 2.5 Logging Variables

| ตัวแปร | ค่าที่ต้องการ | ตัวอย่าง | ความสำคัญ |
|--------|--------------|----------|-----------|
| `LOGS_DIR` | absolute path | `/var/log/xau` | HIGH |
| `LOG_LEVEL` | `debug`, `info`, `warn`, `error` | `info` | MEDIUM |

### 2.6 Frontend Build Variables

| ตัวแปร | ค่าที่ต้องการ | ตัวอย่าง | ความสำคัญ |
|--------|--------------|----------|-----------|
| `VITE_API_BASE_URL` | URL | `https://api.xau.local` | CRITICAL |

---

## 3. Secrets Verification Checklist

### 3.1 Secret Storage Location

- [ ] Secrets เก็บใน Environment Variables (ไม่ hard-code)
- [ ] หรือ Secrets เก็บใน Secrets Manager (AWS/Azure/GCP)
- [ ] ไม่มี secrets ใน source code (verified by `git-secrets`)
- [ ] ไม่มี secrets ใน Docker image layers
- [ ] ไม่มี secrets ใน build artifacts

### 3.2 Secret Strength Verification

```bash
# Check secret length (should be ≥ 32 characters)
echo -n "$INBOX_WEBHOOK_SECRET" | wc -c
echo -n "$JWT_SECRET" | wc -c

# Check secret complexity (should have mixed case, numbers, symbols)
echo "$INBOX_WEBHOOK_SECRET" | grep -E '[A-Z]' | grep -E '[a-z]' | grep -E '[0-9]' | grep -E '[!@#$%^&*]'
```

#### INBOX_WEBHOOK_SECRET
- [ ] ความยาว ≥ 32 characters
- [ ] มีตัวพิมพ์ใหญ่ (A-Z)
- [ ] มีตัวพิมพ์เล็ก (a-z)
- [ ] มีตัวเลข (0-9)
- [ ] มีอักขระพิเศษ (!@#$%^&*)
- [ ] ไม่ใช่ค่า default (`__CHANGE_ME__`, `claw-e2e-inbox-secret`, etc.)

#### JWT_SECRET
- [ ] ความยาว ≥ 32 characters
- [ ] มีความซับซ้อนเพียงพอ
- [ ] ไม่ใช่ค่า default

#### GOLD_API_KEY
- [ ] เป็น API key ที่ใช้งานได้จริง
- [ ] ไม่หมดอายุ
- [ ] มี quota เพียงพอสำหรับ production

### 3.3 Secret Rotation Status

| Secret | Last Rotated | Next Rotation | Status |
|--------|--------------|---------------|--------|
| INBOX_WEBHOOK_SECRET | | | ⬜ OK / ⬜ DUE |
| JWT_SECRET | | | ⬜ OK / ⬜ DUE |
| GOLD_API_KEY | | | ⬜ OK / ⬜ DUE |

---

## 4. Environment Configuration Verification

### 4.1 File: `.env` (Production)

```bash
# ตรวจสอบว่าไฟล์ .env มีอยู่และตั้งค่าถูกต้อง
cat .env | grep -v "^#" | grep -v "^$"
```

Required entries:
```
NODE_ENV=production
PORT=3000
HOST=0.0.0.0
DB_PATH=/data/xau.db
INBOX_WEBHOOK_SECRET=<32+ char random string>
JWT_SECRET=<32+ char random string>
GOLD_API_KEY=<valid api key>
GOLD_API_PROVIDER=yahoo
VITE_API_BASE_URL=https://api.xau.local
LOGS_DIR=/var/log/xau
LOG_LEVEL=info
```

### 4.2 Forbidden Values Check

ตรวจสอบว่าไม่มีค่าต้องห้ามต่อไปนี้:

- [ ] `__CHANGE_ME__`
- [ ] `TODO`
- [ ] `FIXME`
- [ ] `password`
- [ ] `123456`
- [ ] `secret`
- [ ] `admin`
- [ ] `localhost` (สำหรับ production URLs)
- [ ] `127.0.0.1` (สำหรับ production URLs)
- [ ] `development` (สำหรับ NODE_ENV)

### 4.3 File Permissions

```bash
# Check .env file permissions (should be 600 or 640)
ls -la .env
```

- [ ] `.env` file permission = 600 (rw-------) หรือ 640 (rw-r-----)
- [ ] Owner = application user (ไม่ใช่ root ถ้าไม่จำเป็น)
- [ ] Group = application group

---

## 5. Database Connection Verification

### 5.1 SQLite (ถ้าใช้)

```bash
# Check database file exists
ls -la $DB_PATH

# Check database is writable
touch $DB_PATH.writetest && rm $DB_PATH.writetest

# Verify database connection
node -e "const db = require('better-sqlite3')('$DB_PATH'); console.log('Connected'); db.close();"
```

- [ ] Database file exists
- [ ] Database file readable
- [ ] Database file writable
- [ ] Database schema up-to-date

### 5.2 PostgreSQL (ถ้าใช้)

```bash
# Test connection
psql "$DATABASE_URL" -c "SELECT 1;"
```

- [ ] Connection successful
- [ ] Required tables exist
- [ ] User has appropriate permissions

---

## 6. External API Verification

### 6.1 Gold Price API

```bash
# Test API connectivity
curl -s "https://query1.finance.yahoo.com/v8/finance/chart/XAUUSD=X" \
  -H "User-Agent: Mozilla/5.0" | jq '.chart.result[0].meta'
```

- [ ] API reachable
- [ ] API key valid (ถ้าต้องใช้)
- [ ] Response format ถูกต้อง
- [ ] Rate limit ไม่เกิน

### 6.2 Other External Services

| Service | Status Check | Expected Result |
|---------|--------------|-----------------|
| Yahoo Finance API | `curl -s https://query1.finance.yahoo.com/v8/finance/chart/XAUUSD=X` | JSON response |
| Alpha Vantage API | `curl -s "https://www.alphavantage.co/query?function=CURRENCY_EXCHANGE_RATE&from_currency=XAU&to_currency=USD&apikey=$GOLD_API_KEY"` | JSON response |

---

## 7. Verification Script

```bash
#!/bin/bash
# scripts/qa-qc/verify-env-secrets.sh

set -e

echo "=== Environment & Secrets Verification ==="

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

ERRORS=0
WARNINGS=0

# Function to check if variable is set
check_var() {
    local var_name=$1
    local required=$2
    
    if [ -z "${!var_name}" ]; then
        if [ "$required" = "CRITICAL" ]; then
            echo -e "${RED}❌ FAIL: $var_name is not set (CRITICAL)${NC}"
            ((ERRORS++))
        else
            echo -e "${YELLOW}⚠️  WARN: $var_name is not set ($required)${NC}"
            ((WARNINGS++))
        fi
    else
        echo -e "${GREEN}✅ PASS: $var_name is set${NC}"
    fi
}

# Function to check secret strength
check_secret_strength() {
    local var_name=$1
    local value="${!var_name}"
    
    if [ -z "$value" ]; then
        return
    fi
    
    local length=${#value}
    
    if [ $length -lt 32 ]; then
        echo -e "${RED}❌ FAIL: $var_name is too short ($length chars, min 32)${NC}"
        ((ERRORS++))
        return
    fi
    
    # Check for forbidden values
    if [[ "$value" =~ (__CHANGE_ME__|TODO|FIXME|password|123456|secret|admin) ]]; then
        echo -e "${RED}❌ FAIL: $var_name contains forbidden value${NC}"
        ((ERRORS++))
        return
    fi
    
    echo -e "${GREEN}✅ PASS: $var_name has strong value ($length chars)${NC}"
}

# Check required variables
echo ""
echo "Checking required variables..."
check_var "NODE_ENV" "CRITICAL"
check_var "PORT" "CRITICAL"
check_var "HOST" "CRITICAL"
check_var "DB_PATH" "CRITICAL"
check_var "INBOX_WEBHOOK_SECRET" "CRITICAL"
check_var "JWT_SECRET" "CRITICAL"
check_var "GOLD_API_KEY" "CRITICAL"

# Check optional variables
echo ""
echo "Checking optional variables..."
check_var "LOGS_DIR" "HIGH"
check_var "LOG_LEVEL" "MEDIUM"
check_var "GOLD_API_PROVIDER" "HIGH"

# Check secret strength
echo ""
echo "Checking secret strength..."
check_secret_strength "INBOX_WEBHOOK_SECRET"
check_secret_strength "JWT_SECRET"
check_secret_strength "GOLD_API_KEY"

# Check NODE_ENV
echo ""
echo "Checking NODE_ENV..."
if [ "$NODE_ENV" = "production" ]; then
    echo -e "${GREEN}✅ PASS: NODE_ENV is 'production'${NC}"
else
    echo -e "${RED}❌ FAIL: NODE_ENV is '$NODE_ENV' (expected 'production')${NC}"
    ((ERRORS++))
fi

# Check .env file permissions
echo ""
echo "Checking file permissions..."
if [ -f ".env" ]; then
    PERMS=$(stat -c "%a" .env 2>/dev/null || stat -f "%Lp" .env)
    if [ "$PERMS" = "600" ] || [ "$PERMS" = "640" ]; then
        echo -e "${GREEN}✅ PASS: .env has correct permissions ($PERMS)${NC}"
    else
        echo -e "${YELLOW}⚠️  WARN: .env permissions are $PERMS (recommended: 600 or 640)${NC}"
        ((WARNINGS++))
    fi
else
    echo -e "${YELLOW}⚠️  WARN: .env file not found${NC}"
    ((WARNINGS++))
fi

# Summary
echo ""
echo "=================================="
echo "Verification Summary:"
echo "  Errors: $ERRORS"
echo "  Warnings: $WARNINGS"
echo "=================================="

if [ $ERRORS -gt 0 ]; then
    echo -e "${RED}❌ VERIFICATION FAILED${NC}"
    exit 1
else
    echo -e "${GREEN}✅ VERIFICATION PASSED${NC}"
    exit 0
fi
```

---

## 8. Sign-off

| บทบาท | ชื่อ | ลายเซ็น | วันที่ |
|-------|------|---------|--------|
| QA/QC Lead | ลินต์ | _____________ | _______ |
| DevSecOps Lead | วอลต์ | _____________ | _______ |
| Development Lead | อาเรีย | _____________ | _______ |

---

## 9. Verification Log

| รอบ | วันที่/เวลา | ผู้ตรวจสอบ | ผลลัพธ์ | หมายเหตุ |
|-----|------------|------------|---------|----------|
| 1 | | | ⬜ PASS / ⬜ FAIL | |
| 2 | | | ⬜ PASS / ⬜ FAIL | |
| 3 | | | ⬜ PASS / ⬜ FAIL | |

---

**หมายเหตุ:**
- เอกสารนี้ต้องตรวจสอบทุกครั้งก่อน deploy ขึ้น production
- หากพบ errors ให้แก้ไขก่อนดำเนินการต่อ
- Warnings ควรแก้ไขแต่ไม่จำเป็นต้อง block deployment
