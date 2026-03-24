# Pre-Deployment Checklist - XAU Project

> เอกสารนี้รวบรวม supplement items จากทุกทีมเพื่อเตรียมความพร้อมก่อน deploy
> สร้างจากผลการประชุม Planned Meeting: "ทำการ deploy ได้ไหม"
> วันที่สร้าง: 2026-03-24
> จัดทำโดย: Planning Team (คลิโอ)

---

## 📊 สรุปสถานะโดยรวม

| ทีม | รายการ | สถานะ | Deadline |
|-----|--------|-------|----------|
| Development | 2 รายการ | 🟡 In Progress | 2 วันทำการ |
| Design | 1 รายการ | 🟡 In Progress | 1 วัน |
| QA/QC | 1 รายการ | ⏳ Waiting | 3 วันทำการ |
| DevSecOps | 1 รายการ | ⏳ Waiting | TBD |
| Operations | 1 รายการ | 🟡 In Progress | 1 วัน |
| **รวม** | **6 รายการ** | 🟡 **Active** | - |

---

## 🎯 Critical Path

```
Day 1 (Parallel Execution):
├── Development: Environment Variables Check + Integration Test Setup
├── Design: Responsiveness Verification + Screenshots
└── Operations: Server Resource Audit + Capacity Report

Day 2:
├── Development: Final Integration Test Execution
└── (Awaiting Day 1 completions)

Day 3-5:
├── QA/QC: Final QA Checklist (รอ Development + Design จาก Day 1-2)
└── DevSecOps: Pre-Deployment Security Checklist (รอ Development + Design)
```

---

## 1️⃣ Development Team (อาเรีย)

**ผู้รับผิดชอบ:** อาเรีย (Development Lead)  
**ETA:** 2 วันทำการ

### DEV-SUP-01: ตรวจสอบ Environment Variables ทั้งหมด
- [ ] **รายละเอียด:** ตรวจสอบ environment variables ทั้งหมดใน production environment
- [ ] **รายการที่ต้องตรวจสอบ:**
  - [ ] API keys (ทุก external service)
  - [ ] Database URLs (connection strings)
  - [ ] Secret keys (JWT, encryption)
  - [ ] Third-party service credentials
- [ ] **Deliverable:** `docs/xau/ENVIRONMENT_VARIABLES_AUDIT.md`
- [ ] **ส่งต่อให้:** QA/QC, DevSecOps
- [ ] **Deadline:** วันที่ 1 (ภายในสิ้นวัน)

### DEV-SUP-02: รัน Final Integration Test
- [ ] **รายละเอียด:** รัน final integration test บน staging environment
- [ ] **ขอบเขตการทดสอบ:**
  - [ ] AI analysis module ทำงานถูกต้องกับข้อมูลกราฟทองคำจริง
  - [ ] API endpoints ทั้งหมดทำงานถูกต้อง
  - [ ] WebSocket connections ทำงาน stable
  - [ ] Database operations ทำงานถูกต้อง
  - [ ] Error handling ทำงานตามที่ออกแบบ
- [ ] **Deliverable:** `docs/xau/INTEGRATION_TEST_RESULTS.md`
- [ ] **ส่งต่อให้:** QA/QC
- [ ] **Deadline:** วันที่ 2 (ภายในสิ้นวัน)

**Dependencies:**
- อิงตาม: ไม่มี (เริ่มได้ทันที)
- ถูกอิงโดย: QA-SUP-01, DSO-SUP-01

---

## 2️⃣ Design Team (พิกเซล)

**ผู้รับผิดชอบ:** พิกเซล (Design Lead)  
**ETA:** 1 วัน

### DES-SUP-01: ตรวจสอบ Responsiveness + Screenshots
- [ ] **รายละเอียด:** ตรวจสอบ responsiveness บนอุปกรณ์หลัก พร้อม capture screenshots
- [ ] **อุปกรณ์ที่ต้องตรวจสอบ:**
  - [ ] Mobile (iPhone 12/13/14, Android)
  - [ ] Tablet (iPad, Android tablet)
  - [ ] Desktop (1920x1080, 1366x768)
- [ ] **หน้าที่ต้อง capture:**
  - [ ] Dashboard (Gold Chart)
  - [ ] AI Analysis Result Page
  - [ ] Settings/Configuration Page
  - [ ] Login/Authentication Page
- [ ] **Deliverable:** 
  - `docs/xau/design/RESPONSIVENESS_VERIFICATION_REPORT.md`
  - `docs/xau/design/screenshots/` (folder เก็บ screenshots)
- [ ] **ส่งต่อให้:** QA/QC, DevSecOps
- [ ] **Deadline:** วันที่ 1 (ภายในสิ้นวัน)

**Dependencies:**
- อิงตาม: ไม่มี (เริ่มได้ทันที)
- ถูกอิงโดย: QA-SUP-01, DSO-SUP-01

---

## 3️⃣ QA/QC Team (ฮอว์ก)

**ผู้รับผิดชอบ:** ฮอว์ก (QA/QC Lead)  
**ETA:** 3 วันทำการ

### QA-SUP-01: สร้าง Final QA Checklist
- [ ] **รายละเอียด:** ร่าง Final QA Checklist สำหรับ deployment
- [ ] **ข้อมูลที่ต้องรอ:**
  - [ ] Screenshots จาก Design (DES-SUP-01)
  - [ ] Integration test results จาก Development (DEV-SUP-02)
- [ ] **รายการใน Checklist:**
  - [ ] UI/UX verification (จาก screenshots)
  - [ ] Functional testing (จาก integration test results)
  - [ ] Performance baseline
  - [ ] Security verification checklist
  - [ ] Rollback verification
- [ ] **Deliverable:** `docs/xau/qa-qc/FINAL_QA_CHECKLIST.md`
- [ ] **ส่งต่อใหิ:** CEO Office, All Teams
- [ ] **Deadline:** วันที่ 3-5 (ขึ้นอยู่กับ dependencies)

**Dependencies:**
- อิงตาม: DEV-SUP-02, DES-SUP-01
- ถูกอิงโดย: Go/No-Go Decision

---

## 4️⃣ DevSecOps Team (วอลต์)

**ผู้รับผิดชอบ:** วอลต์ (DevSecOps Lead)  
**ETA:** TBD (รอ dependencies)

### DSO-SUP-01: สร้าง Pre-Deployment Security Checklist
- [ ] **รายละเอียด:** ร่าง Pre-Deployment Security Checklist รอบที่ 1
- [ ] **ข้อมูลที่ต้องรอ:**
  - [ ] Environment variables จาก Development (DEV-SUP-01)
  - [ ] Screenshots จาก Design (DES-SUP-01)
- [ ] **รายการใน Checklist:**
  - [ ] Secrets management verification
  - [ ] Container security scan
  - [ ] Network security (firewall rules)
  - [ ] SSL/TLS certificate verification
  - [ ] Access control verification
  - [ ] Vulnerability scan results
- [ ] **Deliverable:** `docs/xau/devsecops/PRE_DEPLOYMENT_SECURITY_CHECKLIST.md`
- [ ] **ส่งต่อให้:** QA/QC (สำหรับ final sign-off)
- [ ] **Deadline:** วันที่ 2-3 (ขึ้นอยู่กับ dependencies)

**Dependencies:**
- อิงตาม: DEV-SUP-01, DES-SUP-01
- ถูกอิงโดย: QA-SUP-01

---

## 5️⃣ Operations Team (แอตลาส)

**ผู้รับผิดชอบ:** แอตลาส (Operations Lead)  
**ETA:** 1 วัน

### OPS-SUP-01: Server Resource Audit + Capacity Report
- [ ] **รายละเอียด:** รัน server resource audit และตรวจสอบ scaling configuration
- [ ] **รายการที่ต้องตรวจสอบ:**
  - [ ] CPU utilization baseline
  - [ ] Memory allocation
  - [ ] Disk space requirements
  - [ ] Network bandwidth
  - [ ] Container resource limits
- [ ] **Deliverable:** `docs/xau/operations/CAPACITY_REPORT.md`
- [ ] **ส่งต่อให้:** Planning Team
- [ ] **Deadline:** วันที่ 1 (ภายในสิ้นวัน)

### OPS-SUP-02: ตั้งค่า Monitoring Dashboard และ Alerting Rules
- [ ] **รายละเอียด:** ตั้งค่า monitoring dashboard และ alerting rules
- [ ] **ข้อมูลที่ต้องรอ:** Infrastructure spec สุดท้ายจาก DevSecOps
- [ ] **รายการที่ต้องตั้งค่า:**
  - [ ] Prometheus metrics collection
  - [ ] Grafana dashboards
  - [ ] Alerting rules (CPU, Memory, Disk)
  - [ ] Log aggregation setup
- [ ] **Deliverable:** `docs/xau/operations/MONITORING_SETUP_COMPLETE.md`
- [ ] **Deadline:** วันที่ 3-5 (ขึ้นอยู่กับ infrastructure spec)

**Dependencies:**
- OPS-SUP-01: ไม่มี (เริ่มได้ทันที)
- OPS-SUP-02: อิงตาม DSO-SUP-01

---

## 🔗 Dependency Matrix

```
                    ┌─────────────────────────────────────────────┐
                    │      Pre-Deployment Supplement Items         │
                    └─────────────────────────────────────────────┘
                                       │
        ┌──────────────────────────────┼──────────────────────────────┐
        │                              │                              │
        ▼                              ▼                              ▼
┌───────────────┐            ┌─────────────────┐            ┌─────────────────┐
| Development   │            │     Design      │            │   Operations    │
| (อาเรีย)      │            │   (พิกเซล)       │            │   (แอตลาส)      │
├───────────────┤            ├─────────────────┤            ├─────────────────┤
| □ DEV-SUP-01  │            | □ DES-SUP-01    │            | □ OPS-SUP-01    │
|   (Env Vars)  │            |   (Responsive)  │            |   (Capacity)    │
| □ DEV-SUP-02  │            └────────┬────────┘            └────────┬────────┘
|   (Int Test)  │                     │                            │
└───────┬───────┘                     │                            │
        │         ┌───────────────────┘                            │
        │         │                                                  │
        ▼         ▼                                                  ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                         QA/QC (ฮอว์ก)                                   │
├─────────────────────────────────────────────────────────────────────────┤
│ □ QA-SUP-01 (Final QA Checklist)                                        │
│   Blocked จนกว่า DEV-SUP-02 + DES-SUP-01 จะเสร็จ                        │
└─────────────────────────────────────────────────────────────────────────┘
        ▲
        │
        │ ไม่มี dependency (แต่ต้องรอ DEV + DES)
┌─────────────────────────────────────────────────────────────────────────┐
│                      DevSecOps (วอลต์)                                   │
├─────────────────────────────────────────────────────────────────────────┤
│ □ DSO-SUP-01 (Security Checklist)                                       │
│   Blocked จนกว่า DEV-SUP-01 + DES-SUP-01 จะเสร็จ                        │
│ □ (Infrastructure spec) → ส่งให้ OPS-SUP-02                              │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## ✅ Go/No-Go Criteria

### เงื่อนไขสำหรับ GO Decision

| Criteria | สถานะที่ต้องการ | ผู้รับผิดชอบ |
|----------|-----------------|--------------|
| Environment Variables ตรวจสอบครบถ้วน | ✅ PASS | Development |
| Integration Test ผ่านทั้งหมด | ✅ PASS | Development |
| Responsiveness Verification ผ่าน | ✅ PASS | Design |
| Final QA Checklist สมบูรณ์ | ✅ PASS | QA/QC |
| Security Checklist ผ่าน | ✅ PASS | DevSecOps |
| Capacity Report พร้อม | ✅ PASS | Operations |
| Monitoring Setup พร้อม | ✅ PASS | Operations |

### กระบวนการตัดสินใจ
1. **GO:** ทุก criteria เป็น PASS → อนุมัติ deploy
2. **CONDITIONAL GO:** มีรายการ PENDING แต่เป็น minor + มี mitigation plan
3. **NO-GO:** มี criteria ใดเป็น FAIL → ต้องแก้ไขก่อน deploy

---

## 📋 Action Items สรุป

### Day 1 (Immediate)
- [ ] **Development:** เริ่ม DEV-SUP-01 (Environment Variables Check)
- [ ] **Design:** เริ่ม DES-SUP-01 (Responsiveness Verification)
- [ ] **Operations:** เริ่ม OPS-SUP-01 (Server Resource Audit)

### Day 2
- [ ] **Development:** ส่งมอบ DEV-SUP-01 + เริ่ม DEV-SUP-02
- [ ] **Design:** ส่งมอบ DES-SUP-01
- [ ] **DevSecOps:** เริ่ม DSO-SUP-01 (รอ DEV-SUP-01)

### Day 3-5
- [ ] **QA/QC:** รวบรวมข้อมูลและสร้าง QA-SUP-01
- [ ] **DevSecOps:** ส่งมอบ DSO-SUP-01
- [ ] **Operations:** เริ่ม OPS-SUP-02 (รอ infrastructure spec)

---

## 📎 เอกสารอ้างอิง

- [Master Deployment Checklist](../../deploy/MASTER_DEPLOYMENT_CHECKLIST.md)
- [Subtasks หลัก](./SUBTASKS.md)
- [Execution Status](./checklists/EXECUTION_STATUS_2026-03-24.md)
- [Deployment Runbook](./XAU_DEPLOYMENT_RUNBOOK.md)

---

**จัดทำโดย:** Planning Team (คลิโอ)  
**วันที่:** 2026-03-24  
**เวอร์ชัน:** v1.0  
**สถานะ:** 🟡 **AWAITING EXECUTION**
