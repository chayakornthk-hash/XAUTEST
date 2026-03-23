# XAU Gold Trading Analysis - QA/QC Test Strategy v0.1

> เอกสารกลยุทธ์การทดสอบสำหรับโปรเจกต์ XAU (เว็บไซต์วิเคราะห์เทรดทอง)
> 
> จัดทำโดย: QA/QC Team (ฮอว์ก/ลินต์)
> วันที่: 2026-03-24
> สถานะ: Draft v0.1

---

## 1. ภาพรวมกลยุทธ์การทดสอบ

### 1.1 เป้าหมายหลัก
- รับรองความถูกต้องของข้อมูลราคาทอง (real-time vs delayed)
- ตรวจสอบความแม่นยำของ AI Prediction
- รับรองประสิทธิภาพของระบบ (Performance)
- ตรวจสอบความปลอดภัยของระบบ (Security)

### 1.2 ประเภทการทดสอบ
| ประเภท | ระดับความสำคัญ | รายละเอียด |
|--------|---------------|------------|
| Data Accuracy Testing | CRITICAL | ตรวจสอบความถูกต้องของข้อมูลราคาทอง |
| AI Prediction Accuracy | CRITICAL | ทดสอบความแม่นยำของ AI Model |
| Performance Testing | HIGH | ทดสอบประสิทธิภาพและการรองรับโหลด |
| Security Testing | HIGH | ทดสอบความปลอดภัยของข้อมูล |
| Integration Testing | MEDIUM | ทดสอบการทำงานร่วมกันของระบบ |
| UI/UX Testing | MEDIUM | ทดสอบประสบการณ์ผู้ใช้ |

---

## 2. Test Cases - Data Accuracy

### 2.1 ราคาทอง Real-time vs Delayed

#### TC-DATA-001: ความถูกต้องของราคาทอง Real-time
```
Priority: CRITICAL
Objective: ตรวจสอบว่าราคาทองที่แสดงตรงกับแหล่งข้อมูลจริง
Preconditions: ระบบเชื่อมต่อกับ Data Source (Yahoo Finance/Alpha Vantage)

Test Steps:
1. เปิดหน้า Dashboard
2. บันทึกค่าราคาทองที่แสดง (Bid/Ask)
3. เปรียบเทียบกับค่าจาก Data Source โดยตรง (API)
4. คำนวณความแตกต่าง (Latency)

Expected Results:
- ความแตกต่างของราคา ≤ 0.1% (สำหรับ delayed data)
- ความแตกต่างของราคา ≤ 0.01% (สำหรับ real-time data)
- Latency ≤ 5 วินาที (real-time) / ≤ 15 นาที (delayed)

Acceptance Criteria: PASS ถ้าความแตกต่างอยู่ในเกณฑ์ที่กำหนด
```

#### TC-DATA-002: การอัพเดทราคาอัตโนมัติ
```
Priority: HIGH
Objective: ตรวจสอบการอัพเดทราคาแบบ real-time

Test Steps:
1. เปิดหน้า Chart Analysis
2. ตั้งค่า Auto-refresh = 5 วินาที
3. รอ 60 วินาที
4. นับจำนวนการอัพเดทที่เกิดขึ้น

Expected Results:
- จำนวนการอัพเดท ≥ 10 ครั้ง (ใน 60 วินาที)
- ไม่มี error หรือ disconnection

Acceptance Criteria: PASS ถ้าอัพเดทสำเร็จ ≥ 95% ของเวลา
```

#### TC-DATA-003: การจัดการข้อมูลขาดหาย (Data Gap)
```
Priority: HIGH
Objective: ตรวจสอบการจัดการเมื่อข้อมูลขาดหาย

Test Steps:
1. จำลองสถานการณ์ Data Source ล่ม (mock failure)
2. ตรวจสอบการแสดงผลของระบบ
3. ตรวจสอบข้อความแจ้งเตือนผู้ใช้

Expected Results:
- แสดงข้อความ "ข้อมูลล่าช้า" หรือ "กำลังเชื่อมต่อ..."
- แสดงข้อมูลล่าสุดที่มีพร้อม timestamp
- ไม่มี error ที่ทำให้แอพ crash

Acceptance Criteria: PASS ถ้าผู้ใช้ได้รับแจ้งเตือนอย่างเหมาะสม
```

### 2.2 ความถูกต้องของข้อมูลย้อนหลัง

#### TC-DATA-004: Historical Data Accuracy
```
Priority: HIGH
Objective: ตรวจสอบความถูกต้องของข้อมูลย้อนหลัง

Test Steps:
1. ขอข้อมูลย้อนหลัง 30 วัน
2. สุ่มตรวจสอบ 10 จุดข้อมูล
3. เปรียบเทียบกับแหล่งข้อมูลอ้างอิง

Expected Results:
- ความถูกต้อง ≥ 99.5%
- ไม่มีข้อมูลหาย (missing data < 0.1%)

Acceptance Criteria: PASS ถ้าความถูกต้อง ≥ 99.5%
```

---

## 3. Test Cases - AI Prediction Accuracy

### 3.1 Backtesting Framework

#### TC-AI-001: AI Prediction Backtest - Trend Prediction
```
Priority: CRITICAL
Objective: ทดสอบความแม่นยำของ AI ในการทำนายแนวโน้ม

Test Steps:
1. ใช้ข้อมูลย้อนหลัง 3 เดือน
2. ให้ AI ทำนายแนวโน้ม (ขึ้น/ลง/ทรงตัว) ทุก 4 ชั่วโมง
3. บันทึกผลการทำนาย
4. เปรียบเทียบกับผลจริง

Metrics:
- Accuracy: จำนวนทำนายถูก / จำนวนทำนายทั้งหมด
- Precision: TP / (TP + FP)
- Recall: TP / (TP + FN)
- F1-Score: 2 * (Precision * Recall) / (Precision + Recall)

Expected Results:
- Accuracy ≥ 60% (baseline)
- Precision ≥ 55%
- Recall ≥ 50%

Acceptance Criteria: PASS ถ้า Accuracy ≥ 60% และ F1-Score ≥ 0.52
```

#### TC-AI-002: AI Prediction Backtest - Price Target
```
Priority: HIGH
Objective: ทดสอบความแม่นยำของ AI ในการทำนายราคาเป้าหมาย

Test Steps:
1. ใช้ข้อมูลย้อนหลัง 1 เดือน
2. ให้ AI ทำนายราคาเป้าหมายใน 4 ชั่วโมง/24 ชั่วโมง
3. เปรียบเทียบกับราคาจริง

Metrics:
- MAE (Mean Absolute Error)
- RMSE (Root Mean Square Error)
- MAPE (Mean Absolute Percentage Error)

Expected Results:
- MAPE ≤ 2% (4-hour prediction)
- MAPE ≤ 5% (24-hour prediction)

Acceptance Criteria: PASS ถ้า MAPE อยู่ในเกณฑ์ที่กำหนด
```

#### TC-AI-003: AI Model Consistency
```
Priority: HIGH
Objective: ตรวจสอบความสม่ำเสมอของ AI Model

Test Steps:
1. รัน AI prediction กับชุดข้อมูลเดียวกัน 10 ครั้ง
2. บันทึกผลลัพธ์แต่ละครั้ง
3. คำนวณความแปรปรวนของผลลัพธ์

Expected Results:
- ผลลัพธ์เหมือนกัน ≥ 95% (deterministic model)
- หรือความแปรปรวนอยู่ในระดับที่ยอมรับได้ (probabilistic model)

Acceptance Criteria: PASS ถ้าความสม่ำเสมออยู่ในเกณฑ์ที่กำหนด
```

### 3.2 Risk Assessment

#### TC-AI-004: Confidence Score Validation
```
Priority: MEDIUM
Objective: ตรวจสอบความสัมพันธ์ของ Confidence Score กับความถูกต้อง

Test Steps:
1. เก็บข้อมูล prediction พร้อม confidence score
2. แบ่งกลุ่มตามระดับ confidence (สูง/กลาง/ต่ำ)
3. คำนวณ accuracy ของแต่ละกลุ่ม

Expected Results:
- กลุ่ม Confidence สูง: Accuracy ≥ 70%
- กลุ่ม Confidence กลาง: Accuracy ≥ 55%
- กลุ่ม Confidence ต่ำ: Accuracy อาจต่ำกว่า 50%

Acceptance Criteria: PASS ถ้า Confidence Score สะท้อนความถูกต้องได้
```

---

## 4. Test Cases - Performance Testing

### 4.1 Load Testing

#### TC-PERF-001: Concurrent Users - Dashboard
```
Priority: HIGH
Objective: ทดสอบการรองรับผู้ใช้พร้อมกัน

Test Steps:
1. จำลองผู้ใช้ 100, 500, 1000 concurrent users
2. ให้แต่ละ user โหลดหน้า Dashboard
3. วัด response time และ error rate

Expected Results:
- Response Time (p95) ≤ 3 วินาที (100 users)
- Response Time (p95) ≤ 5 วินาที (500 users)
- Error Rate ≤ 1%

Acceptance Criteria: PASS ถ้ารองรับได้อย่างน้อย 500 concurrent users
```

#### TC-PERF-002: Market Open Load Spike
```
Priority: HIGH
Objective: ทดสอบการรองรับโหลดช่วงตลาดเปิด

Test Steps:
1. จำลองการเพิ่มขึ้นของ traffic แบบกะทันหัน (spike)
2. จาก 100 users → 1000 users ใน 1 นาที
3. วัดระบบตอบสนอง

Expected Results:
- ไม่มี server crash
- Recovery time ≤ 2 นาที
- Error Rate ≤ 5% ในช่วง spike

Acceptance Criteria: PASS ถ้าระบบทนต่อ spike ได้
```

### 4.2 Chart Rendering Performance

#### TC-PERF-003: Chart Rendering Time
```
Priority: MEDIUM
Objective: ทดสอบความเร็วในการแสดงกราฟ

Test Steps:
1. โหลดกราฟราคาทอง 1 ปี (1H timeframe)
2. วัดเวลาในการ render
3. ทดสอบบนอุปกรณ์ต่างๆ (Desktop, Tablet, Mobile)

Expected Results:
- Initial Render ≤ 2 วินาที (Desktop)
- Initial Render ≤ 4 วินาที (Mobile)
- Pan/Zoom ไม่มี lag ที่รู้สึกได้ (> 30 FPS)

Acceptance Criteria: PASS ถ้า render time อยู่ในเกณฑ์
```

### 4.3 AI Prediction Latency

#### TC-PERF-004: AI Prediction Response Time
```
Priority: HIGH
Objective: ทดสอบความเร็วในการคำนวณ AI Prediction

Test Steps:
1. ส่ง request AI prediction
2. วัดเวลาตอบกลับ
3. ทดสอบ 100 ครั้ง

Expected Results:
- Average Response Time ≤ 2 วินาที
- p95 Response Time ≤ 5 วินาที
- Timeout ≤ 0.1%

Acceptance Criteria: PASS ถ้า response time อยู่ในเกณฑ์
```

---

## 5. Test Cases - Security Testing

### 5.1 API Key Management

#### TC-SEC-001: API Key Storage Security
```
Priority: CRITICAL
Objective: ตรวจสอบความปลอดภัยของ API Key

Test Steps:
1. ตรวจสอบว่า API Key ไม่ hard-coded ใน source code
2. ตรวจสอบการจัดเก็บใน Environment Variables / Secrets Manager
3. ตรวจสอบการเข้ารหัส (encryption) ของ API Key
4. ทดสอบการเข้าถึง API Key จากภายนอก

Expected Results:
- API Key ไม่ปรากฏใน source code
- จัดเก็บใน Secrets Manager (AWS Secrets Manager / Azure Key Vault / GCP Secret Manager)
- API Key ถูก encrypt ขณะเก็บและส่ง
- ไม่สามารถเข้าถึง API Key โดยตรงจาก client-side

Acceptance Criteria: PASS ถ้าผ่านทุกข้อ
```

#### TC-SEC-002: API Key Rotation
```
Priority: HIGH
Objective: ตรวจสอบการหมุนเวียน API Key

Test Steps:
1. ตรวจสอบระบบ rotation ของ API Key
2. ทดสอบการใช้งาน API Key เก่าหลัง rotate
3. ตรวจสอบระยะเวลาในการ rotate

Expected Results:
- มีระบบ rotation อัตโนมัติหรือ manual
- API Key เก่าหยุดทำงานหลัง rotate (หรือมี grace period ที่กำหนด)
- ไม่มี downtime ในการ rotate

Acceptance Criteria: PASS ถ้าระบบ rotation ทำงานได้
```

### 5.2 Data Encryption

#### TC-SEC-003: Data Encryption at Rest
```
Priority: HIGH
Objective: ตรวจสอบการเข้ารหัสข้อมูลที่จัดเก็บ

Test Steps:
1. ตรวจสอบการ encrypt ข้อมูลราคาทองที่เก็บใน database
2. ตรวจสอบการ encrypt user data (ถ้ามี)
3. ตรวจสอบ encryption algorithm (ต้องเป็น AES-256 หรือสูงกว่า)

Expected Results:
- ข้อมูล sensitive ถูก encrypt
- ใช้ AES-256 หรือสูงกว่า
- Key management ปลอดภัย

Acceptance Criteria: PASS ถ้ามีการ encrypt ที่เหมาะสม
```

#### TC-SEC-004: Data Encryption in Transit
```
Priority: CRITICAL
Objective: ตรวจสอบการเข้ารหัสข้อมูลขณะส่ง

Test Steps:
1. ตรวจสอบการใช้ HTTPS/TLS 1.2 หรือสูงกว่า
2. ตรวจสอบ SSL Certificate
3. ทดสอบ Man-in-the-Middle attack (เบื้องต้น)

Expected Results:
- ใช้ HTTPS ทุก endpoint
- TLS 1.2 หรือสูงกว่า
- Certificate ไม่หมดอายุ
- HSTS enabled

Acceptance Criteria: PASS ถ้าผ่านทุกข้อ
```

### 5.3 Authentication & Authorization

#### TC-SEC-005: User Authentication (ถ้ามีระบบ login)
```
Priority: HIGH
Objective: ตรวจสอบความปลอดภัยของระบบ login

Test Steps:
1. ทดสอบ Brute Force Protection
2. ทดสอบ Password Policy
3. ทดสอบ Session Management
4. ทดสอบ 2FA (ถ้ามี)

Expected Results:
- ล็อคหลังผิดพลาด 5 ครั้ง
- Password ต้องมีความซับซ้อน (8+ chars, mixed case, number, symbol)
- Session timeout หลังไม่ใช้งาน 30 นาที

Acceptance Criteria: PASS ถ้าผ่านเกณฑ์ขั้นต่ำ
```

#### TC-SEC-006: Rate Limiting
```
Priority: HIGH
Objective: ตรวจสอบการจำกัดจำนวน request

Test Steps:
1. ส่ง request เกิน limit ที่กำหนด
2. ตรวจสอบ response (429 Too Many Requests)
3. ตรวจสอบการ reset limit

Expected Results:
- Rate limit ทำงาน (เช่น 100 requests/minute)
- ส่ง 429 หลังเกิน limit
- มี headers (X-RateLimit-Limit, X-RateLimit-Remaining)

Acceptance Criteria: PASS ถ้า rate limiting ทำงาน
```

### 5.4 Input Validation

#### TC-SEC-007: SQL Injection Prevention
```
Priority: CRITICAL
Objective: ตรวจสอบการป้องกัน SQL Injection

Test Steps:
1. ทดสอบ SQL injection payloads ใน input fields
2. ตรวจสอบ error messages
3. ตรวจสอบการใช้ parameterized queries

Expected Results:
- ไม่สามารถ inject SQL ได้
- Error messages ไม่ expose database information
- ใช้ parameterized queries ทุก query

Acceptance Criteria: PASS ถ้าผ่านทุกข้อ
```

#### TC-SEC-008: XSS Prevention
```
Priority: CRITICAL
Objective: ตรวจสอบการป้องกัน XSS

Test Steps:
1. ทดสอบ XSS payloads ใน input fields
2. ตรวจสอบการ escape output
3. ตรวจสอบ Content Security Policy

Expected Results:
- Input ถูก sanitize/escape
- CSP header กำหนดไว้
- ไม่สามารถ execute script ผ่าน input ได้

Acceptance Criteria: PASS ถ้าผ่านทุกข้อ
```

---

## 6. Test Environment & Tools

### 6.1 Test Environment
| Environment | Purpose | Configuration |
|-------------|---------|---------------|
| Local | Unit Testing | Developer machine |
| Staging | Integration Testing | สภาพแวดล้อมเหมือน Production |
| Production | Smoke Testing | ตรวจสอบหลัง deploy |

### 6.2 Testing Tools
```yaml
Automation Testing:
  - Jest: Unit Testing
  - Playwright: E2E Testing
  - Vitest: Frontend Unit Testing
  
Performance Testing:
  - k6: Load Testing
  - Lighthouse: Frontend Performance
  
Security Testing:
  - OWASP ZAP: Security Scanner
  - Snyk: Dependency Vulnerability
  
API Testing:
  - Postman/Newman: API Testing
  - Supertest: Backend API Testing
```

---

## 7. Test Schedule & Milestones

```
Phase 1: Unit Testing (Sprint 1-2)
  - Component tests
  - API tests
  
Phase 2: Integration Testing (Sprint 3)
  - Data flow tests
  - AI model integration tests
  
Phase 3: Performance Testing (Sprint 4)
  - Load tests
  - Stress tests
  
Phase 4: Security Testing (Sprint 4-5)
  - Penetration tests
  - Vulnerability scans
  
Phase 5: UAT (Sprint 5-6)
  - User acceptance tests
  - Beta testing
```

---

## 8. Risk Assessment

| Risk | Impact | Mitigation |
|------|--------|------------|
| AI Model ไม่มีความแม่นยำเพียงพอ | HIGH | กำหนด baseline ที่เหมาะสม, continuous training |
| Data Source ไม่เสถียร | HIGH | มี backup data source, caching |
| Performance ไม่ตรงตามเป้า | MEDIUM | Optimization, CDN, caching |
| Security Vulnerability | HIGH | Regular security audits, dependency updates |

---

## 9. Deliverables Checklist

- [x] Test Strategy Document (this document)
- [ ] Test Plan (detailed execution plan)
- [ ] Automated Test Scripts
- [ ] Performance Test Results
- [ ] Security Audit Report
- [ ] Bug Reports & Tracking
- [ ] Final QA Sign-off

---

## 10. Next Steps

1. รอ PRD v0.1 จาก Planning Team เพื่อ refine test cases
2. ประสานงานกับ Dev Team เรื่อง test environment
3. ตั้งค่า CI/CD pipeline สำหรับ automated testing
4. เริ่มสร้าง automated test scripts

---

**เอกสารจัดทำโดย:** QA/QC Team (ฮอว์ก/ลินต์)  
**วันที่จัดทำ:** 2026-03-24  
**เวอร์ชัน:** v0.1  
**สถานะ:** Draft - รอ PRD จาก Planning
