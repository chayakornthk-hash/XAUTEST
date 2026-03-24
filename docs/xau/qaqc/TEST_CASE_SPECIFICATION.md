# Test Case Specification - XAU Gold Trading Analysis

> เอกสารกำหนด Test Cases สำหรับ Dashboard Visualization และ API Endpoints
> 
> จัดทำโดย: QA/QC Team (ลินต์)
> วันที่: 2026-03-24
> เวอร์ชัน: 1.0

---

## 1. Dashboard Visualization Test Cases

### 1.1 Gold Price Display Component

#### TC-DASH-001: Real-time Price Display
```yaml
ID: TC-DASH-001
Title: แสดงราคาทองแบบ Real-time
Priority: CRITICAL
Module: Dashboard/PriceDisplay

Preconditions:
  - User เปิดหน้า Dashboard
  - WebSocket connection ทำงานปกติ

Test Steps:
  1. เปิดหน้า Dashboard
  2. ตรวจสอบการแสดงราคา Bid/Ask
  3. รอการอัพเดทราคา (5-10 วินาที)
  4. ตรวจสอบว่าราคาเปลี่ยนแปลง

Expected Results:
  - แสดงราคา Bid/Ask ล่าสุด
  - แสดงการเปลี่ยนแปลง (+/-) พร้อมสี (เขียว/แดง)
  - อัพเดทราคาอัตโนมัติทุก 5 วินาที
  - แสดงเวลาอัพเดทล่าสุด

Test Data:
  - Mock price updates every 5 seconds
  - Price range: $2000 - $2100

Automation: ✅ Required
```

#### TC-DASH-002: Price Change Visualization
```yaml
ID: TC-DASH-002
Title: แสดงการเปลี่ยนแปลงราคา (Color Coding)
Priority: HIGH
Module: Dashboard/PriceDisplay

Test Steps:
  1. เปิดหน้า Dashboard
  2. ตรวจสอบสีของตัวเลขการเปลี่ยนแปลง
  3. จำลองราคาขึ้น → ตรวจสอบสีเขียว
  4. จำลองราคาลง → ตรวจสอบสีแดง
  5. จำลองราคาคงที่ → ตรวจสอบสีเทา

Expected Results:
  - Price up (>0): สีเขียว (#22c55e)
  - Price down (<0): สีแดง (#ef4444)
  - No change (=0): สีเทา (#6b7280)
  - แสดงเปอร์เซ็นต์การเปลี่ยนแปลง

Automation: ✅ Required
```

### 1.2 Chart Component

#### TC-CHART-001: Chart Rendering
```yaml
ID: TC-CHART-001
Title: แสดงกราฟราคาทอง
Priority: CRITICAL
Module: Dashboard/ChartComponent

Preconditions:
  - Historical data loaded (min 100 data points)

Test Steps:
  1. เปิดหน้า Chart Analysis
  2. ตรวจสอบการแสดงกราฟ
  3. ตรวจสอบส่วนประกอบ:
     - Price line/candlesticks
     - Volume bars
     - Time axis
     - Price axis

Expected Results:
  - กราฟแสดงภายใน 2 วินาที
  - ข้อมูลครบถ้วน (Open, High, Low, Close)
  - Volume แสดงที่ด้านล่าง
  - Responsive ตามขนาดหน้าจอ

Performance Criteria:
  - Initial render: ≤ 2 seconds (Desktop)
  - Initial render: ≤ 4 seconds (Mobile)

Automation: ✅ Required
```

#### TC-CHART-002: Timeframe Selection
```yaml
ID: TC-CHART-002
Title: เปลี่ยน Timeframe ของกราฟ
Priority: HIGH
Module: Dashboard/ChartComponent

Test Steps:
  1. เปิดหน้า Chart
  2. คลิกปุ่ม Timeframe (1H, 4H, 1D, 1W, 1M)
  3. ตรวจสอบการโหลดข้อมูลใหม่
  4. ตรวจสอบจำนวน Data points

Timeframes:
  - 1H: แสดง 24-48 ชั่วโมง
  - 4H: แสดง 3-7 วัน
  - 1D: แสดง 1-3 เดือน
  - 1W: แสดง 6-12 เดือน
  - 1M: แสดง 1-5 ปี

Expected Results:
  - โหลดข้อมูลใหม่ภายใน 3 วินาที
  - แสดง Loading indicator
  - ข้อมูลตรงกับ timeframe ที่เลือก

Automation: ✅ Required
```

#### TC-CHART-003: Technical Indicators
```yaml
ID: TC-CHART-003
Title: แสดง Technical Indicators
Priority: MEDIUM
Module: Dashboard/ChartComponent

Test Steps:
  1. เปิดหน้า Chart
  2. เลือก Indicators จากเมนู
  3. ตรวจสอบการแสดงผล

Indicators:
  - Moving Average (MA 20, 50, 200)
  - Exponential MA (EMA 12, 26)
  - RSI (14)
  - MACD
  - Bollinger Bands

Expected Results:
  - Indicator แสดงบนกราฟ
  - สีแต่ละ indicator แตกต่างกัน
  - สามารถซ่อน/แสดงได้
  - ค่าปัจจุบันแสดงที่ legend

Automation: ✅ Required
```

#### TC-CHART-004: Zoom and Pan
```yaml
ID: TC-CHART-004
Title: Zoom และ Pan บนกราฟ
Priority: MEDIUM
Module: Dashboard/ChartComponent

Test Steps:
  1. เปิดหน้า Chart
  2. Scroll mouse wheel → Zoom in/out
  3. Drag mouse → Pan left/right
  4. Pinch on mobile → Zoom

Expected Results:
  - Zoom in/out ลื่นไหล
  - Pan ได้ทั้งซ้ายขวา
  - FPS ≥ 30 ขณะ interact
  - Reset zoom กลับค่าเริ่มต้นได้

Performance Criteria:
  - FPS during interaction: ≥ 30
  - No visible lag

Automation: ⚠️ Manual / Visual testing
```

### 1.3 AI Prediction Display

#### TC-AI-DISP-001: Prediction Card Display
```yaml
ID: TC-AI-DISP-001
Title: แสดง AI Prediction Card
Priority: HIGH
Module: Dashboard/AIPredictionCard

Test Steps:
  1. เปิดหน้า Dashboard
  2. คลิกปุ่ม "Get AI Prediction"
  3. รอผล (max 5 วินาที)
  4. ตรวจสอบ Card ที่แสดง

Expected Results:
  - แสดง Direction (UP/DOWN/NEUTRAL)
  - แสดง Confidence Score (%)
  - แสดง Target Price
  - แสดง Timeframe
  - สีตาม Confidence Level:
    * High (>70%): เขียว
    * Medium (40-70%): เหลือง
    * Low (<40%): แดง

Automation: ✅ Required
```

#### TC-AI-DISP-002: Prediction History
```yaml
ID: TC-AI-DISP-002
Title: แสดงประวัติ AI Predictions
Priority: MEDIUM
Module: Dashboard/PredictionHistory

Test Steps:
  1. เปิดหน้า Prediction History
  2. ตรวจสอบรายการ predictions
  3. คลิกดูรายละเอียดแต่ละรายการ

Expected Results:
  - แสดงรายการย้อนหลัง 10-50 รายการ
  - แสดงว่าทำนายถูก/ผิด
  - แสดง Accuracy รวม
  - Sort ตามเวลาได้

Automation: ✅ Required
```

---

## 2. API Endpoints Test Cases

### 2.1 Gold Price API

#### TC-API-001: Get Current Gold Price
```yaml
ID: TC-API-001
Title: GET /api/gold/price - ดึงราคาทองปัจจุบัน
Priority: CRITICAL
Module: API/GoldPrice

Test Steps:
  1. ส่ง GET request ไป /api/gold/price
  2. ตรวจสอบ response status
  3. ตรวจสอบ response body

Expected Response:
  Status: 200 OK
  Body:
    {
      "bid": 2034.50,
      "ask": 2035.00,
      "spread": 0.50,
      "change": 12.30,
      "changePercent": 0.61,
      "timestamp": "2026-03-24T12:00:00Z",
      "source": "yahoo_finance",
      "cached": false
    }

Validation:
  - bid < ask
  - spread = ask - bid
  - timestamp ไม่เกิน 30 วินาทีจากปัจจุบัน
  - ค่าตัวเลขอยู่ในช่วงที่สมเหตุสมผล (1800-2500)

Performance:
  - Response time ≤ 500ms

Automation: ✅ Required
```

#### TC-API-002: Get Historical Gold Price
```yaml
ID: TC-API-002
Title: GET /api/gold/historical - ดึงข้อมูลย้อนหลัง
Priority: HIGH
Module: API/GoldPrice

Test Steps:
  1. ส่ง GET /api/gold/historical?timeframe=1D&limit=30
  2. ตรวจสอบ response

Query Parameters:
  - timeframe: 1H, 4H, 1D, 1W, 1M
  - limit: จำนวน data points (1-500)
  - start: ISO timestamp (optional)
  - end: ISO timestamp (optional)

Expected Response:
  Status: 200 OK
  Body:
    {
      "timeframe": "1D",
      "data": [
        {
          "timestamp": "2026-02-24T00:00:00Z",
          "open": 2020.00,
          "high": 2035.00,
          "low": 2015.00,
          "close": 2030.00,
          "volume": 150000
        }
      ]
    }

Validation:
  - จำนวน data points ตรงกับ limit
  - ข้อมูลเรียงตามเวลา (ascending)
  - OHLC values valid (low ≤ open, close ≤ high)

Automation: ✅ Required
```

#### TC-API-003: Price API Error Handling
```yaml
ID: TC-API-003
Title: จัดการ Error กรณี Data Source ล่ม
Priority: HIGH
Module: API/GoldPrice

Test Steps:
  1. Mock data source failure
  2. ส่ง GET /api/gold/price
  3. ตรวจสอบ fallback behavior

Scenarios:
  - Data source timeout
  - Data source returns 500
  - Rate limit exceeded

Expected Results:
  - คืนค่า cached data (ถ้ามี)
  - Status: 200 OK (with cached flag)
  - หรือ Status: 503 Service Unavailable
  - Error message ชัดเจน

Automation: ✅ Required
```

### 2.2 AI Prediction API

#### TC-API-004: Get AI Prediction
```yaml
ID: TC-API-004
Title: POST /api/ai/predict - ขอ AI Prediction
Priority: CRITICAL
Module: API/AIPrediction

Test Steps:
  1. ส่ง POST /api/ai/predict พร้อม body
  2. ตรวจสอบ response

Request Body:
  {
    "timeframe": "4H",
    "indicators": ["MA", "RSI", "MACD"],
    "current_price": 2035.00
  }

Expected Response:
  Status: 200 OK
  Body:
    {
      "direction": "UP",
      "confidence": 0.75,
      "targetPrice": 2042.50,
      "stopLoss": 2028.00,
      "takeProfit": 2050.00,
      "timeframe": "4H",
      "indicators": {
        "ma": "bullish",
        "rsi": 65,
        "macd": "positive"
      },
      "generatedAt": "2026-03-24T12:00:00Z",
      "modelVersion": "1.2.0"
    }

Validation:
  - direction อยู่ใน [UP, DOWN, NEUTRAL]
  - confidence อยู่ระหว่าง 0-1
  - Response time ≤ 2 seconds

Performance:
  - p95 latency ≤ 2 seconds

Automation: ✅ Required
```

#### TC-API-005: AI Prediction Validation
```yaml
ID: TC-API-005
Title: POST /api/ai/predict - Input Validation
Priority: HIGH
Module: API/AIPrediction

Test Steps:
  1. ส่ง request ด้วย invalid inputs
  2. ตรวจสอบ error responses

Invalid Cases:
  - Missing timeframe → 400 Bad Request
  - Invalid timeframe (e.g., "ABC") → 400 Bad Request
  - Empty indicators → 400 Bad Request
  - Negative price → 400 Bad Request

Expected Response:
  Status: 400 Bad Request
  Body:
    {
      "error": "Invalid request",
      "message": "timeframe must be one of: 1H, 4H, 1D, 1W",
      "field": "timeframe"
    }

Automation: ✅ Required
```

#### TC-API-006: Run Backtest
```yaml
ID: TC-API-006
Title: POST /api/ai/backtest - รัน Backtest
Priority: MEDIUM
Module: API/AIPrediction

Test Steps:
  1. ส่ง POST /api/ai/backtest พร้อม parameters
  2. ตรวจสอบ response

Request Body:
  {
    "startDate": "2026-01-01",
    "endDate": "2026-03-01",
    "timeframe": "4H",
    "initialCapital": 10000
  }

Expected Response:
  Status: 200 OK
  Body:
    {
      "period": {
        "start": "2026-01-01",
        "end": "2026-03-01"
      },
      "summary": {
        "totalPredictions": 360,
        "accuracy": 0.65,
        "profitLoss": 1250.50,
        "returnPercent": 12.5,
        "sharpeRatio": 1.2,
        "maxDrawdown": -5.3
      },
      "trades": [...]
    }

Validation:
  - accuracy อยู่ระหว่าง 0-1
  - totalPredictions > 0
  - คำนวณ metrics ถูกต้อง

Automation: ✅ Required
```

### 2.3 User API (ถ้ามีระบบ User)

#### TC-API-007: User Preferences
```yaml
ID: TC-API-007
Title: GET/PUT /api/user/preferences
Priority: LOW
Module: API/User

Test Steps:
  1. GET preferences
  2. PUT update preferences
  3. GET อีกครั้งเพื่อ verify

Expected Response:
  GET 200:
    {
      "defaultTimeframe": "4H",
      "favoriteIndicators": ["MA", "RSI"],
      "notifications": true,
      "theme": "dark"
    }
  
  PUT 200:
    {
      "message": "Preferences updated",
      "preferences": {...}
    }

Automation: ✅ Required
```

### 2.4 API Security Tests

#### TC-API-SEC-001: Rate Limiting
```yaml
ID: TC-API-SEC-001
Title: API Rate Limiting
Priority: HIGH
Module: API/Security

Test Steps:
  1. ส่ง requests เกิน rate limit
  2. ตรวจสอบ response

Rate Limits:
  - /api/gold/*: 100 requests/minute
  - /api/ai/predict: 20 requests/minute
  - /api/ai/backtest: 5 requests/hour

Expected Response (after limit):
  Status: 429 Too Many Requests
  Headers:
    X-RateLimit-Limit: 100
    X-RateLimit-Remaining: 0
    X-RateLimit-Reset: 1711281600
  Body:
    {
      "error": "Rate limit exceeded",
      "retryAfter": 60
    }

Automation: ✅ Required
```

#### TC-API-SEC-002: Authentication
```yaml
ID: TC-API-SEC-002
Title: API Authentication (ถ้ามี)
Priority: HIGH
Module: API/Security

Test Steps:
  1. ส่ง request โดยไม่มี API key → 401
  2. ส่ง request ด้วย invalid API key → 401
  3. ส่ง request ด้วย expired token → 401

Expected Response:
  Status: 401 Unauthorized
  Body:
    {
      "error": "Unauthorized",
      "message": "Valid API key required"
    }

Automation: ✅ Required
```

---

## 3. Test Case Summary

| Category | Critical | High | Medium | Low | Total |
|----------|----------|------|--------|-----|-------|
| Dashboard | 2 | 3 | 4 | 0 | 9 |
| Chart | 1 | 2 | 2 | 0 | 5 |
| AI Display | 0 | 2 | 2 | 0 | 4 |
| API - Gold | 1 | 3 | 0 | 0 | 4 |
| API - AI | 1 | 2 | 1 | 0 | 4 |
| API - Security | 0 | 2 | 0 | 0 | 2 |
| **Total** | **5** | **14** | **9** | **0** | **28** |

---

## 4. Automation Status

| Module | Automated | Manual | Total |
|--------|-----------|--------|-------|
| Dashboard | 8 | 1 | 9 |
| Chart | 4 | 1 | 5 |
| AI Display | 3 | 1 | 4 |
| API | 10 | 0 | 10 |
| **Total** | **25** | **3** | **28** |

---

**เอกสารจัดทำโดย:** QA/QC Team (ลินต์)  
**วันที่จัดทำ:** 2026-03-24  
**เวอร์ชัน:** 1.0  
**สถานะ:** ✅ Complete
