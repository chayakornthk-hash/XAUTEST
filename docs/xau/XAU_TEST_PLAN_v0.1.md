# XAU Gold Trading Analysis - Test Plan v0.1

> แผนการทดสอบรายละเอียดสำหรับโปรเจกต์ XAU
> 
> จัดทำโดย: QA/QC Team
> วันที่: 2026-03-24

---

## 1. ภาพรวม

### 1.1 ขอบเขตการทดสอบ
- **รวม:** Frontend (React/Vue), Backend API, AI Model, Data Integration
- **ไม่รวม:** Third-party data source (Yahoo/Alpha Vantage) - ทดสอบผ่าน mock

### 1.2 สิ่งที่ต้องทดสอบ
| ระบบ | ประเภทการทดสอบ | ความสำคัญ |
|-------|----------------|-----------|
| Gold Price Display | Data Accuracy | CRITICAL |
| AI Prediction Engine | Accuracy + Performance | CRITICAL |
| Chart Component | Performance + UI | HIGH |
| User Dashboard | UI/UX + Integration | MEDIUM |
| API Endpoints | Security + Performance | HIGH |
| Authentication | Security | HIGH |

---

## 2. Test Execution Matrix

### Sprint 1-2: Foundation Testing

```
Week 1-2: Unit Tests
├── Component Tests
│   ├── PriceDisplay.tsx
│   ├── ChartComponent.tsx
│   ├── AIPredictionCard.tsx
│   └── Dashboard.tsx
├── API Tests
│   ├── GET /api/gold/price
│   ├── GET /api/gold/historical
│   ├── POST /api/ai/predict
│   └── GET /api/ai/backtest
└── Utility Tests
    ├── Data transformation
    ├── Date formatting
    └── Price calculations

Week 3-4: Integration Tests
├── Data Flow
│   ├── Data Source → Backend → Frontend
│   └── Cache invalidation
├── AI Integration
│   ├── Model loading
│   └── Prediction pipeline
└── Error Handling
    ├── Network errors
    ├── API failures
    └── Timeout handling
```

### Sprint 3-4: System Testing

```
Week 5-6: Performance Testing
├── Load Testing
│   ├── 100 concurrent users
│   ├── 500 concurrent users
│   └── 1000 concurrent users
├── Stress Testing
│   ├── Spike test (sudden load)
│   └── Soak test (sustained load)
└── Frontend Performance
    ├── Lighthouse scores
    ├── Bundle size
    └── Rendering performance

Week 7-8: Security Testing
├── Vulnerability Scan
│   ├── OWASP Top 10
│   ├── Dependency check
│   └── Secret scanning
├── Penetration Testing
│   ├── Authentication bypass
│   ├── Injection attacks
│   └── Session hijacking
└── Compliance Check
    ├── HTTPS enforcement
    ├── Data encryption
    └── Rate limiting
```

---

## 3. Detailed Test Cases

### 3.1 Frontend Test Cases

#### FTC-001: Price Display Component
```javascript
// Test: แสดงราคาทองถูกต้อง
describe('PriceDisplay Component', () => {
  it('should display current gold price', () => {
    const mockPrice = { bid: 2034.50, ask: 2035.00, change: +12.30 };
    render(<PriceDisplay price={mockPrice} />);
    
    expect(screen.getByText('2,034.50')).toBeInTheDocument();
    expect(screen.getByText('+12.30')).toHaveClass('text-green');
  });

  it('should update price in real-time', async () => {
    // Test WebSocket/ polling update
  });

  it('should handle loading state', () => {
    render(<PriceDisplay price={null} loading={true} />);
    expect(screen.getByTestId('skeleton-loader')).toBeInTheDocument();
  });

  it('should handle error state', () => {
    render(<PriceDisplay price={null} error="Connection failed" />);
    expect(screen.getByText('ข้อมูลล่าช้า')).toBeInTheDocument();
  });
});
```

#### FTC-002: Chart Component
```javascript
describe('ChartComponent', () => {
  it('should render chart with historical data', () => {
    const data = generateMockData(100); // 100 data points
    render(<ChartComponent data={data} timeframe="1H" />);
    
    expect(screen.getByTestId('chart-container')).toBeInTheDocument();
  });

  it('should handle zoom and pan smoothly', async () => {
    // Performance test: zoom/pan should maintain 30+ FPS
  });

  it('should display technical indicators', () => {
    render(<ChartComponent data={data} indicators={['MA', 'RSI']} />);
    
    expect(screen.getByText('MA(20)')).toBeInTheDocument();
    expect(screen.getByText('RSI(14)')).toBeInTheDocument();
  });
});
```

#### FTC-003: AI Prediction Display
```javascript
describe('AIPredictionCard', () => {
  it('should display prediction with confidence score', () => {
    const prediction = {
      direction: 'UP',
      target: 2040.00,
      confidence: 0.75,
      timeframe: '4H'
    };
    render(<AIPredictionCard prediction={prediction} />);
    
    expect(screen.getByText('แนวโน้ม: ขึ้น')).toBeInTheDocument();
    expect(screen.getByText('75%')).toBeInTheDocument();
  });

  it('should color code by confidence level', () => {
    // High confidence (>70%) = Green
    // Medium confidence (40-70%) = Yellow
    // Low confidence (<40%) = Red
  });
});
```

### 3.2 Backend API Test Cases

#### BTC-001: Gold Price API
```javascript
describe('GET /api/gold/price', () => {
  it('should return current gold price', async () => {
    const res = await request(app)
      .get('/api/gold/price')
      .expect(200);
    
    expect(res.body).toHaveProperty('bid');
    expect(res.body).toHaveProperty('ask');
    expect(res.body).toHaveProperty('timestamp');
    expect(typeof res.body.bid).toBe('number');
  });

  it('should return cached data if source unavailable', async () => {
    // Mock data source failure
    mockDataSource.failure();
    
    const res = await request(app)
      .get('/api/gold/price')
      .expect(200);
    
    expect(res.body.cached).toBe(true);
    expect(res.body).toHaveProperty('cachedAt');
  });

  it('should handle rate limit from data source', async () => {
    mockDataSource.rateLimit();
    
    const res = await request(app)
      .get('/api/gold/price')
      .expect(429);
    
    expect(res.body.error).toContain('Rate limit');
  });
});
```

#### BTC-002: AI Prediction API
```javascript
describe('POST /api/ai/predict', () => {
  it('should return prediction for valid input', async () => {
    const res = await request(app)
      .post('/api/ai/predict')
      .send({
        timeframe: '4H',
        indicators: ['MA', 'RSI', 'MACD']
      })
      .expect(200);
    
    expect(res.body).toHaveProperty('direction');
    expect(res.body).toHaveProperty('confidence');
    expect(res.body).toHaveProperty('targetPrice');
    expect(['UP', 'DOWN', 'NEUTRAL']).toContain(res.body.direction);
  });

  it('should return 400 for invalid timeframe', async () => {
    const res = await request(app)
      .post('/api/ai/predict')
      .send({ timeframe: 'INVALID' })
      .expect(400);
    
    expect(res.body.error).toContain('Invalid timeframe');
  });

  it('should complete within 2 seconds', async () => {
    const start = Date.now();
    await request(app)
      .post('/api/ai/predict')
      .send({ timeframe: '4H' });
    const duration = Date.now() - start;
    
    expect(duration).toBeLessThan(2000);
  });
});
```

#### BTC-003: Backtest API
```javascript
describe('GET /api/ai/backtest', () => {
  it('should return backtest results', async () => {
    const res = await request(app)
      .get('/api/ai/backtest?days=30&timeframe=4H')
      .expect(200);
    
    expect(res.body).toHaveProperty('accuracy');
    expect(res.body).toHaveProperty('totalPredictions');
    expect(res.body).toHaveProperty('profitLoss');
    expect(res.body.accuracy).toBeGreaterThanOrEqual(0);
    expect(res.body.accuracy).toBeLessThanOrEqual(1);
  });
});
```

### 3.3 E2E Test Cases

#### E2E-001: User Journey - View Gold Price
```javascript
test('User views gold price and analysis', async ({ page }) => {
  // 1. เปิดหน้า Dashboard
  await page.goto('/dashboard');
  
  // 2. ตรวจสอบว่าแสดงราคาทอง
  await expect(page.getByTestId('gold-price')).toBeVisible();
  await expect(page.getByTestId('price-change')).toBeVisible();
  
  // 3. คลิกดู Chart
  await page.click('[data-testid="view-chart-btn"]');
  await expect(page.getByTestId('chart-container')).toBeVisible();
  
  // 4. เปลี่ยน Timeframe
  await page.selectOption('[data-testid="timeframe-select"]', '1D');
  await expect(page.getByTestId('chart-loading')).toBeVisible();
  await expect(page.getByTestId('chart-loading')).not.toBeVisible();
  
  // 5. ดู AI Prediction
  await page.click('[data-testid="ai-predict-btn"]');
  await expect(page.getByTestId('prediction-card')).toBeVisible();
});
```

---

## 4. Performance Test Specifications

### 4.1 Load Test Scenarios

```javascript
// k6 load test script
import http from 'k6/http';
import { check, sleep } from 'k6';

export const options = {
  stages: [
    { duration: '2m', target: 100 },   // Ramp up to 100 users
    { duration: '5m', target: 100 },   // Stay at 100 users
    { duration: '2m', target: 500 },   // Ramp up to 500 users
    { duration: '5m', target: 500 },   // Stay at 500 users
    { duration: '2m', target: 0 },     // Ramp down
  ],
  thresholds: {
    http_req_duration: ['p(95)<3000'], // 95% requests under 3s
    http_req_failed: ['rate<0.01'],    // Error rate < 1%
  },
};

export default function () {
  const res = http.get('http://api.xau.local/gold/price');
  
  check(res, {
    'status is 200': (r) => r.status === 200,
    'response time < 3s': (r) => r.timings.duration < 3000,
  });
  
  sleep(1);
}
```

### 4.2 Performance Benchmarks

| Metric | Target | Critical Threshold |
|--------|--------|-------------------|
| API Response (p95) | < 500ms | > 3000ms |
| Page Load (FCP) | < 1.5s | > 4s |
| Page Load (LCP) | < 2.5s | > 6s |
| TTI (Time to Interactive) | < 3.5s | > 8s |
| AI Prediction | < 2s | > 10s |
| Chart Render (1M data) | < 3s | > 10s |

---

## 5. Security Test Checklist

### 5.1 OWASP Top 10

- [ ] **A01: Broken Access Control**
  - ตรวจสอบว่า user ไม่สามารถเข้าถึงข้อมูลของ user อื่นได้
  - ตรวจสอบ authorization บน API endpoints

- [ ] **A02: Cryptographic Failures**
  - ตรวจสอบ HTTPS/TLS 1.2+
  - ตรวจสอบการ encrypt sensitive data
  - ตรวจสอบ API key management

- [ ] **A03: Injection**
  - SQL Injection test
  - NoSQL Injection test
  - Command Injection test

- [ ] **A04: Insecure Design**
  - ตรวจสอบ business logic flaws
  - Rate limiting implementation

- [ ] **A05: Security Misconfiguration**
  - ตรวจสอบ security headers
  - ตรวจสอบ error messages ไม่ expose sensitive info
  - ตรวจสอบ default credentials

- [ ] **A06: Vulnerable Components**
  - รัน `npm audit` / `snyk test`
  - ตรวจสอบ outdated dependencies

- [ ] **A07: Authentication Failures**
  - Brute force protection
  - Session management
  - Password policy

- [ ] **A08: Data Integrity Failures**
  - ตรวจสอบ deserialization

- [ ] **A09: Logging Failures**
  - ตรวจสอบการ log security events
  - ตรวจสอบว่าไม่ log sensitive data

- [ ] **A10: SSRF**
  - ตรวจสอบการป้องกัน Server-Side Request Forgery

### 5.2 Security Headers Checklist

```
✓ Strict-Transport-Security: max-age=31536000; includeSubDomains
✓ Content-Security-Policy: default-src 'self'
✓ X-Content-Type-Options: nosniff
✓ X-Frame-Options: DENY
✓ X-XSS-Protection: 1; mode=block
✓ Referrer-Policy: strict-origin-when-cross-origin
✓ Permissions-Policy: geolocation=(), microphone=(), camera=()
```

---

## 6. Test Data Requirements

### 6.1 Mock Data
```javascript
// Historical gold price data (1 year, 1H timeframe)
const historicalData = [
  { timestamp: '2025-03-01T00:00:00Z', open: 2034.50, high: 2036.00, low: 2033.00, close: 2035.50, volume: 12345 },
  // ... 8760 data points (1 year hourly)
];

// AI Prediction mock results
const predictionMock = {
  direction: 'UP',
  confidence: 0.75,
  targetPrice: 2040.00,
  stopLoss: 2030.00,
  takeProfit: 2050.00,
  indicators: { ma: 'bullish', rsi: 65, macd: 'positive' }
};
```

### 6.2 Test Scenarios Data

| Scenario | Data Size | Expected Result |
|----------|-----------|-----------------|
| Normal trading hours | 24H data | Load < 1s |
| High volatility | 1H data, high variance | Display correctly |
| Market closed | Weekend data | Show last known price |
| Data gap | Missing 4H data | Interpolate or show gap |

---

## 7. Entry & Exit Criteria

### 7.1 Entry Criteria
- [ ] Code complete and deployed to staging
- [ ] Test environment ready
- [ ] Test data prepared
- [ ] Test scripts reviewed

### 7.2 Exit Criteria
- [ ] All CRITICAL test cases passed
- [ ] ≥ 90% of HIGH priority test cases passed
- [ ] No open CRITICAL bugs
- [ ] Performance benchmarks met
- [ ] Security scan: no CRITICAL/HIGH vulnerabilities

---

## 8. Roles & Responsibilities

| Role | Responsibility |
|------|---------------|
| QA Lead | Test strategy, coordination, sign-off |
| QA Engineer | Test case creation, execution, automation |
| Dev Team | Unit tests, bug fixes, test support |
| DevSecOps | Security testing, vulnerability remediation |

---

**เอกสารจัดทำโดย:** QA/QC Team  
**วันที่จัดทำ:** 2026-03-24  
**เวอร์ชัน:** v0.1
