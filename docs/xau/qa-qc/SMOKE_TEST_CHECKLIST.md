# XAU Gold Trading Analysis - Smoke Test Checklist v1.0

> รายการตรวจสอบ Smoke Test สำหรับการ Deploy โปรเจกต์ XAU ขึ้น Production
> 
> จัดทำโดย: ลินต์ (QA/QC Team)
> วันที่: 2026-03-24
> สถานะ: Ready for Deployment

---

## 1. ภาพรวม Smoke Test

### 1.1 วัตถุประสงค์
ตรวจสอบว่าระบบทำงานได้อย่างถูกต้องในระดับพื้นฐานก่อนเปิดให้ผู้ใช้งานจริง

### 1.2 ขอบเขตการทดสอบ
| ระบบ | รายละเอียด | ความสำคัญ |
|------|-----------|-----------|
| Frontend | UI Rendering, Navigation, Chart Display | CRITICAL |
| Backend API | API Endpoints, Response Time | CRITICAL |
| Database | Connection, Data Retrieval | CRITICAL |
| External Services | Gold Price API Connection | HIGH |
| Security | HTTPS, Headers, Rate Limiting | HIGH |

### 1.3 เกณฑ์ผ่าน/ไม่ผ่าน
- **PASS**: ผ่านทุกข้อใน CRITICAL priority
- **CONDITIONAL PASS**: ผ่าน CRITICAL แต่มี HIGH ที่ไม่ผ่าน (ต้องแก้ไขภายใน 24 ชั่วโมง)
- **FAIL**: ไม่ผ่าน CRITICAL ใดข้อหนึ่ง (ห้าม deploy)

---

## 2. Pre-Deployment Smoke Test Checklist

### 2.1 Environment Verification

```bash
# Run this checklist before deployment
./scripts/qa-qc/smoke-test.sh
```

#### ENV-001: Environment Variables
- [ ] `NODE_ENV` = "production"
- [ ] `VITE_API_BASE_URL` ชี้ไปยัง production API
- [ ] `DB_PATH` หรือ `DATABASE_URL` ถูกต้อง
- [ ] `INBOX_WEBHOOK_SECRET` ถูกตั้งค่า (ไม่ใช่ค่า default)
- [ ] `LOGS_DIR` ถูกต้องและมี permission เขียน
- [ ] ไม่มี secrets ที่เป็น placeholder (`__CHANGE_ME__`, `TODO`, etc.)

#### ENV-002: Secrets Verification
- [ ] ตรวจสอบว่าไม่มี secrets ใน source code (`git-secrets` ผ่าน)
- [ ] ตรวจสอบว่าไม่มี secrets ใน environment logs
- [ ] API Keys เก็บใน Secrets Manager หรือ Environment Variables
- [ ] JWT Secret มีความยาว ≥ 32 characters

#### ENV-003: Port & Network
- [ ] Port 80 (HTTP) เปิดและ redirect ไป HTTPS
- [ ] Port 443 (HTTPS) เปิด
- [ ] Port 3000 (ถ้าใช้) เปิด (หรือ port ที่กำหนด)
- [ ] Firewall อนุญาตเฉพาะ ports ที่จำเป็น

---

### 2.2 Frontend Smoke Tests

#### FE-001: Page Load Tests
| Test Case | URL | Expected Result | Priority |
|-----------|-----|-----------------|----------|
| Homepage loads | `/` | 200 OK, < 3s | CRITICAL |
| Dashboard loads | `/dashboard` | 200 OK, < 3s | CRITICAL |
| Chart page loads | `/chart` | 200 OK, < 3s | CRITICAL |
| AI Analysis page | `/analysis` | 200 OK, < 3s | CRITICAL |
| Static assets | `/assets/*` | 200 OK, cached | HIGH |

#### FE-002: UI Component Verification
- [ ] **Header Component**: แสดงโลโก้และ navigation ถูกต้อง
- [ ] **Gold Price Display**: แสดงราคาทองปัจจุบัน (ไม่เป็น "loading" นานเกิน 5 วินาที)
- [ ] **Chart Component**: กราฟแสดงผลได้, ไม่มี error
- [ ] **Timeframe Selector**: เปลี่ยน timeframe ได้ (1H, 4H, 1D, 1W, 1M)
- [ ] **AI Prediction Card**: แสดงผล prediction (ถ้ามี)
- [ ] **Footer Component**: แสดงถูกต้อง

#### FE-003: Responsive Design Check
- [ ] Desktop (1920x1080): Layout ถูกต้อง
- [ ] Tablet (768x1024): Layout ถูกต้อง
- [ ] Mobile (375x667): Layout ถูกต้อง, ไม่มี horizontal scroll

#### FE-004: Browser Compatibility
- [ ] Chrome (latest): ทำงานได้
- [ ] Firefox (latest): ทำงานได้
- [ ] Safari (latest): ทำงานได้
- [ ] Edge (latest): ทำงานได้

#### FE-005: Error Handling
- [ ] 404 Page: แสดงหน้า 404 ที่ถูกต้องเมื่อเข้า URL ที่ไม่มี
- [ ] 500 Page: แสดงข้อความ error ที่เหมาะสม (ไม่ expose stack trace)
- [ ] Network Error: แสดงข้อความ "กำลังเชื่อมต่อ..." เมื่อ API ล่ม

---

### 2.3 Backend API Smoke Tests

#### API-001: Health Check Endpoint
```bash
curl -s https://api.xau.local/health | jq .
```
Expected Response:
```json
{
  "status": "healthy",
  "timestamp": "2026-03-24T02:10:00Z",
  "version": "2.0.4",
  "services": {
    "database": "connected",
    "cache": "connected",
    "goldApi": "connected"
  }
}
```
- [ ] Status = "healthy"
- [ ] Response time < 500ms
- [ ] All services show "connected"

#### API-002: Core API Endpoints

| Endpoint | Method | Expected Status | Response Time | Priority |
|----------|--------|-----------------|---------------|----------|
| `/api/health` | GET | 200 | < 500ms | CRITICAL |
| `/api/gold/price` | GET | 200 | < 1s | CRITICAL |
| `/api/gold/historical` | GET | 200 | < 2s | CRITICAL |
| `/api/ai/predict` | POST | 200 | < 3s | CRITICAL |
| `/api/ai/backtest` | GET | 200 | < 5s | HIGH |
| `/api/user/profile` | GET | 200/401 | < 500ms | MEDIUM |

#### API-003: Gold Price API Specific Tests
- [ ] `/api/gold/price` returns: `bid`, `ask`, `change`, `timestamp`
- [ ] ราคาเป็นตัวเลขที่สมเหตุสมผล (2000-3000 USD สำหรับ XAU/USD)
- [ ] Timestamp เป็นเวลาปัจจุบัน (ไม่เกิน 5 นาที)

#### API-004: AI Prediction API Tests
- [ ] `/api/ai/predict` returns: `direction`, `confidence`, `targetPrice`
- [ ] `direction` เป็นค่าใน enum: `UP`, `DOWN`, `NEUTRAL`
- [ ] `confidence` อยู่ระหว่าง 0-1 (หรือ 0-100)
- [ ] Response time < 3 seconds

#### API-005: Error Response Tests
- [ ] 400 Bad Request: สำหรับ invalid parameters
- [ ] 401 Unauthorized: สำหรับ protected endpoints
- [ ] 429 Too Many Requests: เมื่อเกิน rate limit
- [ ] 500 Internal Error: พร้อม error message ที่เป็นมิตร

---

### 2.4 Data Accuracy Smoke Tests

#### DATA-001: Gold Price Accuracy
- [ ] ราคาที่แสดงตรงกับแหล่งข้อมูลจริง (Yahoo Finance/Alpha Vantage)
- [ ] ความแตกต่าง ≤ 0.1% (delayed data) หรือ ≤ 0.01% (real-time)

#### DATA-002: Historical Data
- [ ] `/api/gold/historical?timeframe=1D` returns ข้อมูลครบถ้วน
- [ ] ข้อมูลเรียงลำดับตามเวลาถูกต้อง
- [ ] ไม่มีข้อมูลหาย > 1%

---

### 2.5 Security Smoke Tests

#### SEC-001: HTTPS Enforcement
- [ ] HTTP (port 80) redirect ไป HTTPS (port 443)
- [ ] HTTPS certificate valid (ไม่หมดอายุ)
- [ ] TLS version ≥ 1.2
- [ ] HSTS header มีอยู่

#### SEC-002: Security Headers
```bash
curl -I https://api.xau.local/health
```
- [ ] `Strict-Transport-Security` มีอยู่
- [ ] `X-Content-Type-Options: nosniff`
- [ ] `X-Frame-Options: DENY` หรือ `SAMEORIGIN`
- [ ] `Content-Security-Policy` มีอยู่
- [ ] `X-XSS-Protection: 1; mode=block`

#### SEC-003: CORS Configuration
- [ ] CORS headers ถูกต้องสำหรับ production domain
- [ ] ไม่ allow `*` ใน production

#### SEC-004: Rate Limiting
```bash
# Test rate limiting (send 110 requests in 1 minute)
for i in {1..110}; do curl -s https://api.xau.local/api/gold/price; done
```
- [ ] ได้รับ 429 Too Many Requests หลังเกิน limit
- [ ] Headers `X-RateLimit-Limit`, `X-RateLimit-Remaining` มีอยู่

---

### 2.6 Performance Smoke Tests

#### PERF-001: Page Load Performance
| Metric | Target | Critical Threshold |
|--------|--------|-------------------|
| First Contentful Paint (FCP) | < 1.5s | > 4s |
| Largest Contentful Paint (LCP) | < 2.5s | > 6s |
| Time to Interactive (TTI) | < 3.5s | > 8s |
| Cumulative Layout Shift (CLS) | < 0.1 | > 0.25 |

#### PERF-002: API Response Performance
| Endpoint | p50 Target | p95 Target | Critical Threshold |
|----------|------------|------------|-------------------|
| `/api/health` | < 100ms | < 500ms | > 2s |
| `/api/gold/price` | < 200ms | < 1s | > 3s |
| `/api/gold/historical` | < 500ms | < 2s | > 5s |
| `/api/ai/predict` | < 1s | < 3s | > 10s |

---

## 3. Post-Deployment Verification Checklist

### 3.1 Immediate Verification (0-5 นาทีหลัง deploy)

- [ ] Application starts without errors
- [ ] Health check endpoint returns 200
- [ ] No critical errors in logs
- [ ] Database connection established
- [ ] External APIs (Gold Price) connected

### 3.2 Short-term Verification (5-30 นาทีหลัง deploy)

- [ ] ผู้ใช้สามารถโหลดหน้า Dashboard ได้
- [ ] ราคาทองอัพเดทตามช่วงเวลาที่กำหนด
- [ ] กราฟแสดงผลถูกต้อง
- [ ] AI Prediction ทำงานได้ (ถ้ามี)
- [ ] No spike in error rates

### 3.3 Monitoring Alerts

- [ ] Error rate < 1%
- [ ] API response time p95 < 3s
- [ ] No memory leaks (memory usage stable)
- [ ] CPU usage < 80%
- [ ] Disk usage < 80%

---

## 4. Rollback Triggers

หากพบข้อใดข้อหนึ่งต่อไปนี้ ต้องทำการ Rollback ทันที:

| Trigger | Action |
|---------|--------|
| Health check fails > 3 consecutive attempts | Rollback |
| Error rate > 10% | Rollback |
| API response time p95 > 10s | Rollback |
| Database connection failures | Rollback |
| Security breach detected | Rollback |
| Critical functionality broken | Rollback |

---

## 5. Smoke Test Execution Log

| รอบ | วันที่/เวลา | ผู้ทดสอบ | ผลลัพธ์ | หมายเหตุ |
|-----|------------|----------|---------|----------|
| 1 | | | ⬜ PASS / ⬜ FAIL | |
| 2 | | | ⬜ PASS / ⬜ FAIL | |
| 3 | | | ⬜ PASS / ⬜ FAIL | |

---

## 6. Sign-off

| บทบาท | ชื่อ | ลายเซ็น | วันที่ |
|-------|------|---------|--------|
| QA/QC Lead | ลินต์ | _____________ | _______ |
| DevSecOps Lead | วอลต์ | _____________ | _______ |
| Development Lead | อาเรีย | _____________ | _______ |

---

**หมายเหตุ:**
- รายการตรวจสอบนี้ต้องผ่านทั้งหมดก่อนเปิดให้ผู้ใช้งานจริง
- หากพบปัญหา ให้บันทึกไว้และแจ้งทีมที่เกี่ยวข้องทันที
- เก็บ log การทดสอบไว้เพื่อ reference ในอนาคต
