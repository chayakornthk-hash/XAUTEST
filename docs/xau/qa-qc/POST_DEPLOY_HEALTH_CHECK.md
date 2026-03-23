# XAU Gold Trading Analysis - Post-Deployment Health Check v1.0

> เอกสารสำหรับตรวจสอบสุขภาพระบบหลังการ Deploy (Health Check Scripts & Procedures)
> 
> จัดทำโดย: ลินต์ (QA/QC Team)
> วันที่: 2026-03-24
> สถานะ: Ready for Deployment

---

## 1. ภาพรวม

### 1.1 วัตถุประสงค์
- ตรวจสอบว่าระบบทำงานได้อย่างถูกต้องหลัง deploy
- ตรวจจับปัญหาในระยะเริ่มต้น (Early detection)
- รวบรวม metrics สำหรับการเปรียบเทียบในอนาคต
- กำหนด criteria สำหรับ rollback decision

### 1.2 ระยะเวลาการตรวจสอบ
- **Immediate**: 0-5 นาทีหลัง deploy
- **Short-term**: 5-30 นาทีหลัง deploy
- **Medium-term**: 30 นาที - 2 ชั่วโมง
- **Long-term**: 2-24 ชั่วโมง

---

## 2. Health Check Categories

### 2.1 System Health Checks

#### SYS-001: Application Status
```bash
curl -s https://api.xau.local/health
```

Expected Result:
```json
{
  "status": "healthy",
  "timestamp": "2026-03-24T02:10:00Z",
  "version": "2.0.4",
  "uptime": 300
}
```

- [ ] Status = "healthy"
- [ ] Timestamp เป็นเวลาปัจจุบัน
- [ ] Version ตรงกับ version ที่ deploy

#### SYS-002: Service Dependencies
```bash
curl -s https://api.xau.local/health/services
```

- [ ] Database: "connected"
- [ ] Cache: "connected"
- [ ] Gold Price API: "connected"

#### SYS-003: System Resources
```bash
# Check CPU usage (should be < 80%)
top -bn1 | grep "Cpu(s)"

# Check Memory usage (should be < 80%)
free -m | grep Mem

# Check Disk usage (should be < 80%)
df -h | grep -E '^/dev'
```

| Metric | Warning Threshold | Critical Threshold |
|--------|-------------------|-------------------|
| CPU Usage | > 70% | > 90% |
| Memory Usage | > 70% | > 90% |
| Disk Usage | > 70% | > 90% |

---

### 2.2 Application Health Checks

#### APP-001: Log Analysis
```bash
# Check for errors in the last 5 minutes
tail -n 1000 /var/log/xau/app.log | grep -i error | tail -n 20

# Check error rate
tail -n 1000 /var/log/xau/app.log | grep -c "ERROR"
```

- [ ] Error count < 10 (ใน 5 นาทีแรก)
- [ ] No CRITICAL errors
- [ ] No unhandled exceptions

#### APP-002: Response Time Monitoring
```bash
#!/bin/bash
# Monitor API response times for 60 seconds

ENDPOINT="https://api.xau.local/api/gold/price"
DURATION=60
INTERVAL=5

echo "Monitoring $ENDPOINT for ${DURATION}s..."

for i in $(seq 1 $((DURATION/INTERVAL))); do
    START=$(date +%s%N)
    STATUS=$(curl -s -o /dev/null -w "%{http_code}" $ENDPOINT)
    END=$(date +%s%N)
    RESPONSE_TIME=$(( (END - START) / 1000000 )) # Convert to ms
    
    echo "$(date '+%H:%M:%S') - Status: $STATUS, Response Time: ${RESPONSE_TIME}ms"
    
    if [ $RESPONSE_TIME -gt 3000 ]; then
        echo "⚠️  WARNING: Response time > 3s"
    fi
    
    sleep $INTERVAL
done
```

#### APP-003: Error Rate Monitoring
```bash
#!/bin/bash
# Calculate error rate from access logs

LOG_FILE="/var/log/xau/access.log"
TIME_WINDOW="5 minutes ago"

# Total requests
TOTAL=$(grep "$(date -d "$TIME_WINDOW" '+%d/%b/%Y:%H:%M')" $LOG_FILE | wc -l)

# Error requests (4xx, 5xx)
ERRORS=$(grep "$(date -d "$TIME_WINDOW" '+%d/%b/%Y:%H:%M')" $LOG_FILE | \
    grep -E '" (4[0-9]{2}|5[0-9]{2}) ' | wc -l)

if [ $TOTAL -gt 0 ]; then
    ERROR_RATE=$(echo "scale=2; ($ERRORS / $TOTAL) * 100" | bc)
    echo "Error Rate: ${ERROR_RATE}% ($ERRORS/$TOTAL)"
    
    if (( $(echo "$ERROR_RATE > 5" | bc -l) )); then
        echo "❌ CRITICAL: Error rate > 5%"
    elif (( $(echo "$ERROR_RATE > 1" | bc -l) )); then
        echo "⚠️  WARNING: Error rate > 1%"
    else
        echo "✅ OK: Error rate < 1%"
    fi
else
    echo "No requests in time window"
fi
```

---

### 2.3 Functional Health Checks

#### FUNC-001: Gold Price API Flow
```bash
#!/bin/bash
# Test complete gold price flow

API_URL="https://api.xau.local"

echo "=== Testing Gold Price API Flow ==="

# 1. Get current price
echo "1. Getting current gold price..."
PRICE_RESPONSE=$(curl -s -w "\n%{http_code}" "$API_URL/api/gold/price")
HTTP_CODE=$(echo "$PRICE_RESPONSE" | tail -n1)
BODY=$(echo "$PRICE_RESPONSE" | sed '$d')

if [ "$HTTP_CODE" = "200" ]; then
    BID=$(echo "$BODY" | jq -r '.bid')
    ASK=$(echo "$BODY" | jq -r '.ask')
    echo "   ✅ Price: Bid=$BID, Ask=$ASK"
    
    # Validate price range (XAU/USD should be 1000-5000)
    if (( $(echo "$BID > 1000 && $BID < 5000" | bc -l) )); then
        echo "   ✅ Price in valid range"
    else
        echo "   ❌ Price out of valid range"
    fi
else
    echo "   ❌ Failed with HTTP $HTTP_CODE"
fi

# 2. Get historical data
echo "2. Getting historical data..."
HIST_RESPONSE=$(curl -s -w "\n%{http_code}" "$API_URL/api/gold/historical?timeframe=1D")
HTTP_CODE=$(echo "$HIST_RESPONSE" | tail -n1)

if [ "$HTTP_CODE" = "200" ]; then
    echo "   ✅ Historical data retrieved"
else
    echo "   ❌ Failed with HTTP $HTTP_CODE"
fi

# 3. Get AI prediction (if available)
echo "3. Getting AI prediction..."
PREDICT_RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "$API_URL/api/ai/predict" \
    -H "Content-Type: application/json" \
    -d '{"timeframe": "4H"}')
HTTP_CODE=$(echo "$PREDICT_RESPONSE" | tail -n1)

if [ "$HTTP_CODE" = "200" ]; then
    echo "   ✅ Prediction retrieved"
else
    echo "   ⚠️  Prediction unavailable (HTTP $HTTP_CODE)"
fi

echo "=== Flow Test Complete ==="
```

#### FUNC-002: Frontend Health Check
```bash
#!/bin/bash
# Test frontend pages are loading correctly

BASE_URL="https://xau.local"
PAGES=("/" "/dashboard" "/chart" "/analysis")

echo "=== Testing Frontend Pages ==="

for page in "${PAGES[@]}"; do
    URL="$BASE_URL$page"
    START=$(date +%s%N)
    RESPONSE=$(curl -s -w "\n%{http_code}\n%{size_download}" "$URL")
    END=$(date +%s%N)
    
    HTTP_CODE=$(echo "$RESPONSE" | tail -n2 | head -n1)
    SIZE=$(echo "$RESPONSE" | tail -n1)
    RESPONSE_TIME=$(( (END - START) / 1000000 ))
    
    if [ "$HTTP_CODE" = "200" ]; then
        echo "✅ $page - ${RESPONSE_TIME}ms (${SIZE} bytes)"
    else
        echo "❌ $page - HTTP $HTTP_CODE"
    fi
done
```

---

### 2.4 Security Health Checks

#### SEC-001: SSL/TLS Certificate
```bash
#!/bin/bash
# Check SSL certificate status

HOST="api.xau.local"
PORT=443

echo "=== Checking SSL Certificate ==="

# Get certificate info
echo | openssl s_client -servername $HOST -connect $HOST:$PORT 2>/dev/null | \
    openssl x509 -noout -dates -subject -issuer

# Check expiration
EXPIRY=$(echo | openssl s_client -servername $HOST -connect $HOST:$PORT 2>/dev/null | \
    openssl x509 -noout -enddate | cut -d= -f2)
EXPIRY_EPOCH=$(date -d "$EXPIRY" +%s)
NOW_EPOCH=$(date +%s)
DAYS_UNTIL_EXPIRY=$(( (EXPIRY_EPOCH - NOW_EPOCH) / 86400 ))

echo ""
echo "Days until expiry: $DAYS_UNTIL_EXPIRY"

if [ $DAYS_UNTIL_EXPIRY -lt 7 ]; then
    echo "❌ CRITICAL: Certificate expires in less than 7 days"
elif [ $DAYS_UNTIL_EXPIRY -lt 30 ]; then
    echo "⚠️  WARNING: Certificate expires in less than 30 days"
else
    echo "✅ Certificate valid for $DAYS_UNTIL_EXPIRY days"
fi
```

#### SEC-002: Security Headers
```bash
#!/bin/bash
# Check security headers

URL="https://api.xau.local/health"

echo "=== Checking Security Headers ==="

HEADERS=$(curl -sI "$URL")

check_header() {
    local header=$1
    local expected=$2
    
    if echo "$HEADERS" | grep -qi "^$header"; then
        VALUE=$(echo "$HEADERS" | grep -i "^$header" | head -n1)
        echo "✅ $VALUE"
    else
        echo "❌ $header missing"
    fi
}

check_header "strict-transport-security" "HSTS"
check_header "x-content-type-options" "nosniff"
check_header "x-frame-options" "DENY"
check_header "content-security-policy" "CSP"
check_header "x-xss-protection" "XSS"
```

---

## 3. Health Check Scripts

### 3.1 Quick Health Check (5 minutes)

```bash
#!/bin/bash
# scripts/qa-qc/health-check-quick.sh
# Quick health check to run immediately after deployment

set -e

API_URL="${API_URL:-https://api.xau.local}"
FRONTEND_URL="${FRONTEND_URL:-https://xau.local}"

ERRORS=0

echo "=== Quick Health Check ==="
echo "API: $API_URL"
echo "Frontend: $FRONTEND_URL"
echo ""

# 1. Health endpoint
echo "1. Checking health endpoint..."
if curl -sf "$API_URL/health" > /dev/null; then
    echo "   ✅ Health endpoint OK"
else
    echo "   ❌ Health endpoint FAILED"
    ((ERRORS++))
fi

# 2. Gold price API
echo "2. Checking gold price API..."
if curl -sf "$API_URL/api/gold/price" > /dev/null; then
    echo "   ✅ Gold price API OK"
else
    echo "   ❌ Gold price API FAILED"
    ((ERRORS++))
fi

# 3. Frontend homepage
echo "3. Checking frontend homepage..."
if curl -sf "$FRONTEND_URL" > /dev/null; then
    echo "   ✅ Frontend OK"
else
    echo "   ❌ Frontend FAILED"
    ((ERRORS++))
fi

# 4. Check for recent errors
echo "4. Checking for recent errors..."
# This would check log files if available locally
# or an error monitoring endpoint

if [ $ERRORS -eq 0 ]; then
    echo ""
    echo "✅ Quick health check PASSED"
    exit 0
else
    echo ""
    echo "❌ Quick health check FAILED ($ERRORS errors)"
    exit 1
fi
```

### 3.2 Comprehensive Health Check (30 minutes)

```bash
#!/bin/bash
# scripts/qa-qc/health-check-comprehensive.sh
# Comprehensive health check for detailed validation

set -e

API_URL="${API_URL:-https://api.xau.local}"
FRONTEND_URL="${FRONTEND_URL:-https://xau.local}"
DURATION=1800  # 30 minutes
INTERVAL=60    # Check every minute

echo "=== Comprehensive Health Check ==="
echo "Duration: $DURATION seconds"
echo "Interval: $INTERVAL seconds"
echo ""

LOG_FILE="health-check-$(date +%Y%m%d-%H%M%S).log"

run_check() {
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    local errors=0
    
    # API Health
    if ! curl -sf "$API_URL/health" > /dev/null 2>&1; then
        echo "$timestamp - ERROR: Health check failed"
        ((errors++))
    fi
    
    # Gold Price API
    if ! curl -sf "$API_URL/api/gold/price" > /dev/null 2>&1; then
        echo "$timestamp - ERROR: Gold price API failed"
        ((errors++))
    fi
    
    # Response time check
    RESPONSE_TIME=$(curl -s -w "%{time_total}" -o /dev/null "$API_URL/health")
    if (( $(echo "$RESPONSE_TIME > 3" | bc -l) )); then
        echo "$timestamp - WARNING: Response time ${RESPONSE_TIME}s > 3s"
    fi
    
    return $errors
}

# Run checks for the specified duration
END_TIME=$(($(date +%s) + DURATION))
TOTAL_ERRORS=0

while [ $(date +%s) -lt $END_TIME ]; do
    run_check >> "$LOG_FILE" 2>&1
    CHECK_ERRORS=$?
    TOTAL_ERRORS=$((TOTAL_ERRORS + CHECK_ERRORS))
    
    echo -n "."
    sleep $INTERVAL
done

echo ""
echo ""
echo "=== Health Check Complete ==="
echo "Log file: $LOG_FILE"
echo "Total errors: $TOTAL_ERRORS"

if [ $TOTAL_ERRORS -eq 0 ]; then
    echo "✅ All checks passed"
    exit 0
else
    echo "❌ Some checks failed"
    exit 1
fi
```

### 3.3 Continuous Health Monitor

```bash
#!/bin/bash
# scripts/qa-qc/health-monitor.sh
# Continuous monitoring script for production

API_URL="${API_URL:-https://api.xau.local}"
ALERT_THRESHOLD=3  # Number of consecutive failures before alert
INTERVAL=30        # Seconds between checks

CONSECUTIVE_FAILURES=0

echo "=== Continuous Health Monitor ==="
echo "Press Ctrl+C to stop"
echo ""

while true; do
    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
    
    # Check health endpoint
    HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "$API_URL/health")
    
    if [ "$HTTP_CODE" = "200" ]; then
        if [ $CONSECUTIVE_FAILURES -gt 0 ]; then
            echo "$TIMESTAMP - ✅ Service recovered after $CONSECUTIVE_FAILURES failures"
        fi
        CONSECUTIVE_FAILURES=0
        echo -n "."
    else
        CONSECUTIVE_FAILURES=$((CONSECUTIVE_FAILURES + 1))
        echo ""
        echo "$TIMESTAMP - ❌ Health check failed (HTTP $HTTP_CODE) - Failure #$CONSECUTIVE_FAILURES"
        
        if [ $CONSECUTIVE_FAILURES -eq $ALERT_THRESHOLD ]; then
            echo "$TIMESTAMP - 🚨 ALERT: Service unhealthy for $ALERT_THRESHOLD consecutive checks"
            # Here you could add notification logic (email, Slack, etc.)
        fi
    fi
    
    sleep $INTERVAL
done
```

---

## 4. Rollback Decision Matrix

| Condition | Threshold | Action |
|-----------|-----------|--------|
| Health check failures | ≥ 3 consecutive | Alert |
| Health check failures | ≥ 5 consecutive | Consider rollback |
| Error rate | > 10% | Rollback |
| API response time p95 | > 10s | Rollback |
| Memory usage | > 90% | Alert, investigate |
| CPU usage | > 90% sustained | Alert, investigate |
| Disk usage | > 90% | Alert, cleanup required |
| SSL certificate expiry | < 7 days | Urgent renewal |

---

## 5. Health Check Schedule

| Phase | Time After Deploy | Check Type | Duration |
|-------|-------------------|------------|----------|
| Immediate | 0-5 min | Quick | 2 min |
| Short-term | 5-30 min | Comprehensive | 25 min |
| Medium-term | 30 min - 2 hr | Continuous Monitor | 90 min |
| Long-term | 2-24 hr | Periodic Checks | Every 30 min |

---

## 6. Sign-off

| บทบาท | ชื่อ | ลายเซ็น | วันที่ |
|-------|------|---------|--------|
| QA/QC Lead | ลินต์ | _____________ | _______ |
| DevSecOps Lead | วอลต์ | _____________ | _______ |
| Operations Lead | แอตลาส | _____________ | _______ |

---

**หมายเหตุ:**
- รัน health checks ตาม schedule ที่กำหนด
- บันทึกผลลัพธ์ทุกครั้งเพื่อการเปรียบเทียบ
- หากพบปัญหา ให้รายงานทันทีและพิจารณา rollback
