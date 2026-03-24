# QA Metrics & Reporting Framework - XAU Project

> กรอบการวัดและรายงาน QA Metrics สำหรับโปรเจกต์ XAU
> 
> จัดทำโดย: QA/QC Team (ลินต์)
> วันที่: 2026-03-24
> เวอร์ชัน: 1.0

---

## 1. Metrics Overview

### 1.1 Metric Categories

```
┌─────────────────────────────────────────────────────────────────┐
│                    QA Metrics Framework                          │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐             │
│  │   AI Model  │  │   Testing   │  │  Defects    │             │
│  │   Metrics   │  │   Metrics   │  │  Metrics    │             │
│  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘             │
│         │                │                │                     │
│         ▼                ▼                ▼                     │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐             │
│  │ Performance │  │  Security   │  │   Product   │             │
│  │   Metrics   │  │   Metrics   │  │   Quality   │             │
│  └─────────────┘  └─────────────┘  └─────────────┘             │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## 2. AI Model Metrics

### 2.1 Accuracy Metrics

| Metric ID | Name | Formula | Target | Critical Threshold |
|-----------|------|---------|--------|-------------------|
| AI-ACC-01 | Trend Prediction Accuracy | `(TP + TN) / Total` | ≥ 65% | < 55% |
| AI-ACC-02 | Precision (UP) | `TP_UP / (TP_UP + FP_UP)` | ≥ 60% | < 50% |
| AI-ACC-03 | Precision (DOWN) | `TP_DOWN / (TP_DOWN + FP_DOWN)` | ≥ 60% | < 50% |
| AI-ACC-04 | Recall (UP) | `TP_UP / (TP_UP + FN_UP)` | ≥ 60% | < 50% |
| AI-ACC-05 | Recall (DOWN) | `TP_DOWN / (TP_DOWN + FN_DOWN)` | ≥ 60% | < 50% |
| AI-ACC-06 | F1-Score | `2 * (Precision * Recall) / (Precision + Recall)` | ≥ 0.60 | < 0.50 |
| AI-ACC-07 | 4H Price MAPE | `mean(|actual - pred| / actual)` | ≤ 2% | > 3% |
| AI-ACC-08 | 24H Price MAPE | `mean(|actual - pred| / actual)` | ≤ 3% | > 5% |

### 2.2 Performance Metrics

| Metric ID | Name | Unit | Target | Critical Threshold |
|-----------|------|------|--------|-------------------|
| AI-PERF-01 | Prediction Latency (p50) | ms | ≤ 500 | > 1000 |
| AI-PERF-02 | Prediction Latency (p95) | ms | ≤ 2000 | > 5000 |
| AI-PERF-03 | Prediction Latency (p99) | ms | ≤ 5000 | > 10000 |
| AI-PERF-04 | Model Load Time | seconds | ≤ 10 | > 30 |
| AI-PERF-05 | Memory Usage | MB | ≤ 2048 | > 4096 |
| AI-PERF-06 | Throughput | req/min | ≥ 100 | < 50 |

### 2.3 Reliability Metrics

| Metric ID | Name | Unit | Target | Critical Threshold |
|-----------|------|------|--------|-------------------|
| AI-REL-01 | Model Uptime | % | ≥ 99.9% | < 99% |
| AI-REL-02 | Prediction Success Rate | % | ≥ 99% | < 95% |
| AI-REL-03 | Confidence Calibration Error | ECE | ≤ 0.10 | > 0.15 |
| AI-REL-04 | Model Consistency | % | ≥ 95% | < 90% |

---

## 3. Testing Metrics

### 3.1 Test Coverage

| Metric ID | Name | Formula | Target | Minimum |
|-----------|------|---------|--------|---------|
| TEST-COV-01 | Unit Test Coverage | `Lines Covered / Total Lines` | ≥ 80% | ≥ 60% |
| TEST-COV-02 | Integration Test Coverage | `Features Tested / Total Features` | ≥ 90% | ≥ 70% |
| TEST-COV-03 | E2E Test Coverage | `User Flows Tested / Total Flows` | ≥ 80% | ≥ 60% |
| TEST-COV-04 | API Test Coverage | `Endpoints Tested / Total Endpoints` | 100% | ≥ 90% |

### 3.2 Test Execution

| Metric ID | Name | Formula | Target | Critical |
|-----------|------|---------|--------|----------|
| TEST-EXE-01 | Test Pass Rate | `Tests Passed / Total Tests` | ≥ 95% | < 90% |
| TEST-EXE-02 | Critical Test Pass Rate | `Critical Passed / Critical Total` | 100% | < 95% |
| TEST-EXE-03 | Flaky Test Rate | `Flaky Tests / Total Tests` | ≤ 2% | > 5% |
| TEST-EXE-04 | Test Execution Time | minutes | ≤ 15 | > 30 |
| TEST-EXE-05 | Automated Test Ratio | `Automated Tests / Total Tests` | ≥ 80% | < 60% |

---

## 4. Defect Metrics

### 4.1 Defect Counts

| Metric ID | Name | Definition | Target |
|-----------|------|------------|--------|
| DEF-CNT-01 | Total Defects Found | จำนวน bugs ที่พบทั้งหมด | Track trend |
| DEF-CNT-02 | Open Critical Defects | Critical bugs ที่ยังไม่แก้ | 0 |
| DEF-CNT-03 | Open High Defects | High bugs ที่ยังไม่แก้ | ≤ 3 |
| DEF-CNT-04 | Defects by Priority | แบ่งตาม Critical/High/Medium/Low | Track trend |
| DEF-CNT-05 | Defects by Component | แบ่งตาม Component | Track trend |

### 4.2 Defect Efficiency

| Metric ID | Name | Formula | Target | Critical |
|-----------|------|---------|--------|----------|
| DEF-EFF-01 | Defect Resolution Time (Critical) | เวลาเฉลี่ยแก้ Critical | ≤ 24h | > 48h |
| DEF-EFF-02 | Defect Resolution Time (High) | เวลาเฉลี่ยแก้ High | ≤ 72h | > 1 week |
| DEF-EFF-03 | Defect Resolution Time (Medium) | เวลาเฉลี่ยแก้ Medium | ≤ 1 week | > 2 weeks |
| DEF-EFF-04 | Defect Reopen Rate | `Reopened / Closed` | ≤ 5% | > 10% |
| DEF-EFF-05 | Escape Rate | `Prod Defects / Total Defects` | ≤ 2% | > 5% |

---

## 5. Performance Metrics

### 5.1 API Performance

| Metric ID | Name | Unit | Target | Critical |
|-----------|------|------|--------|----------|
| API-PERF-01 | Response Time (p50) | ms | ≤ 200 | > 500 |
| API-PERF-02 | Response Time (p95) | ms | ≤ 500 | > 3000 |
| API-PERF-03 | Response Time (p99) | ms | ≤ 1000 | > 5000 |
| API-PERF-04 | Error Rate | % | ≤ 0.1% | > 1% |
| API-PERF-05 | Throughput | req/sec | ≥ 100 | < 50 |

### 5.2 Frontend Performance

| Metric ID | Name | Unit | Target | Critical |
|-----------|------|------|--------|----------|
| FE-PERF-01 | First Contentful Paint (FCP) | seconds | ≤ 1.5 | > 4 |
| FE-PERF-02 | Largest Contentful Paint (LCP) | seconds | ≤ 2.5 | > 6 |
| FE-PERF-03 | Time to Interactive (TTI) | seconds | ≤ 3.5 | > 8 |
| FE-PERF-04 | Cumulative Layout Shift (CLS) | score | ≤ 0.1 | > 0.25 |
| FE-PERF-05 | Total Blocking Time (TBT) | ms | ≤ 200 | > 600 |

### 5.3 Load Testing

| Metric ID | Name | Target |
|-----------|------|--------|
| LOAD-001 | Concurrent Users (100) | Response p95 < 3s |
| LOAD-002 | Concurrent Users (500) | Response p95 < 5s |
| LOAD-003 | Spike Recovery Time | ≤ 2 minutes |
| LOAD-004 | Error Rate Under Load | ≤ 1% |

---

## 6. Security Metrics

| Metric ID | Name | Target | Critical |
|-----------|------|--------|----------|
| SEC-001 | Critical Vulnerabilities | 0 | > 0 |
| SEC-002 | High Vulnerabilities | 0 | > 2 |
| SEC-003 | Medium Vulnerabilities | ≤ 3 | > 10 |
| SEC-004 | Dependency Vulnerabilities | 0 Critical/High | > 0 Critical |
| SEC-005 | Security Headers Score | ≥ 90% | < 70% |
| SEC-006 | OWASP Top 10 Coverage | 100% | < 80% |

---

## 7. Reporting Framework

### 7.1 Report Types

| Report | Frequency | Audience | Content |
|--------|-----------|----------|---------|
| Daily QA Status | Daily | QA Team, Dev Lead | Test results, critical bugs |
| Sprint QA Report | Per Sprint | All Teams | Coverage, metrics, trends |
| Release Readiness | Per Release | Stakeholders | Go/No-go criteria |
| AI Model Report | Weekly | AI Team, Product | Accuracy, performance |

### 7.2 Daily QA Status Report Template

```markdown
# QA Daily Status Report - XAU Project
**Date:** 2026-03-24  
**Reported by:** QA/QC Team

## Executive Summary
- Overall Status: 🟢 PASS / 🟡 WARNING / 🔴 FAIL
- Critical Issues: 0
- Blocking Issues: 0

## AI Model Status
| Metric | Value | Threshold | Status |
|--------|-------|-----------|--------|
| Accuracy (24h) | 67% | ≥ 60% | 🟢 |
| MAPE (4H) | 1.8% | ≤ 2% | 🟢 |
| Latency (p95) | 1.2s | ≤ 2s | 🟢 |

## Test Execution
| Test Type | Passed | Failed | Skipped | Pass Rate |
|-----------|--------|--------|---------|-----------|
| Unit Tests | 245 | 0 | 0 | 100% |
| Integration | 56 | 2 | 0 | 96.5% |
| E2E Tests | 28 | 1 | 0 | 96.6% |

## Defects
| Priority | Open | New Today | Resolved |
|----------|------|-----------|----------|
| Critical | 0 | 0 | 0 |
| High | 2 | 1 | 1 |
| Medium | 5 | 2 | 3 |

## Action Items
1. [ ] Fix flaky test in chart component
2. [ ] Investigate AI model latency spike at 14:00
```

### 7.3 Dashboard Metrics

```yaml
# Grafana Dashboard Configuration
Dashboard: XAU QA Metrics
description: Real-time QA metrics for XAU project

Panels:
  - title: AI Model Accuracy
    type: graph
    metrics:
      - ai_prediction_accuracy
      - ai_mape_4h
      - ai_mape_24h
    
  - title: Test Pass Rate
    type: gauge
    metrics:
      - unit_test_pass_rate
      - integration_test_pass_rate
      - e2e_test_pass_rate
    
  - title: Open Defects
    type: stat
    metrics:
      - critical_defects_open
      - high_defects_open
      - medium_defects_open
    
  - title: API Performance
    type: graph
    metrics:
      - api_response_time_p50
      - api_response_time_p95
      - api_error_rate
```

---

## 8. Alerting Rules

### 8.1 Critical Alerts (Immediate Action Required)

```yaml
alerts:
  - name: "AI Model Accuracy Drop"
    condition: "ai_accuracy < 0.55"
    severity: critical
    action: "Notify AI Team Lead, QA Lead"
    
  - name: "Critical Defect Found"
    condition: "critical_defects_open > 0"
    severity: critical
    action: "Notify Dev Lead, QA Lead"
    
  - name: "API Error Rate Spike"
    condition: "api_error_rate > 0.05"
    severity: critical
    action: "Notify DevOps, Dev Lead"
```

### 8.2 Warning Alerts (Monitor Closely)

```yaml
alerts:
  - name: "Test Pass Rate Low"
    condition: "test_pass_rate < 0.90"
    severity: warning
    action: "Notify QA Team"
    
  - name: "AI Latency High"
    condition: "ai_latency_p95 > 3s"
    severity: warning
    action: "Notify AI Team"
    
  - name: "High Defects Accumulating"
    condition: "high_defects_open > 5"
    severity: warning
    action: "Notify Dev Lead"
```

---

## 9. Data Collection Methods

### 9.1 Automated Collection

| Source | Method | Frequency | Metrics |
|--------|--------|-----------|---------|
| Test Framework | Jest/Vitest | Every run | Test results, coverage |
| API Monitoring | Middleware | Real-time | Response times, errors |
| AI Model | Logging | Every prediction | Accuracy, latency |
| CI/CD Pipeline | GitHub Actions | Every build | Build status, test results |
| Application Logs | ELK Stack | Real-time | Errors, performance |

### 9.2 Manual Collection

| Activity | Frequency | Responsible |
|----------|-----------|-------------|
| Exploratory Testing | Weekly | QA Engineer |
| Security Scan | Bi-weekly | DevSecOps |
| Performance Audit | Monthly | QA Lead |
| AI Model Review | Weekly | AI Team + QA |

---

## 10. Deliverables Checklist

| Deliverable | Status | Location |
|-------------|--------|----------|
| QA Metrics Framework | ✅ Complete | `docs/xau/qaqc/QA_METRICS_FRAMEWORK.md` |
| Metric Definitions | ✅ Complete | Section 2-6 |
| Reporting Templates | ✅ Complete | Section 7 |
| Alerting Rules | ✅ Complete | Section 8 |
| Data Collection Plan | ✅ Complete | Section 9 |

---

**เอกสารจัดทำโดย:** QA/QC Team (ลินต์)  
**วันที่จัดทำ:** 2026-03-24  
**เวอร์ชัน:** 1.0  
**สถานะ:** ✅ Complete
