# XAU Gold Trading Analysis - Monitoring & Alerting Strategy v0.1

> เอกสารกลยุทธ์ Monitoring และ Alerting สำหรับโปรเจกต์ XAU
> 
> จัดทำโดย: Operations Team (แอตลาส/เทอร์โบ)
> วันที่: 2026-03-24
> สถานะ: ✅ Complete v1.0

---

## 1. ภาพรวม Monitoring Strategy

### 1.1 เป้าหมายหลัก
- Monitor ระบบ real-time data pipeline ตลอด 24/7
- Alert ทันทีเมื่อมีปัญหา (Latency, Error, Downtime)
- Track KPIs สำคัญ: Availability, Performance, Data Accuracy
- สนับสนุนการทดสอบของ QA/QC Team

### 1.2 Monitoring Pillars

```
┌─────────────────────────────────────────────────────────────────┐
│                    MONITORING PILLARS                           │
├─────────────────────────────────────────────────────────────────┤
│  📊 INFRASTRUCTURE    │  🚀 APPLICATION    │  📈 BUSINESS       │
│  - CPU/Memory/Disk    │  - Response Time   │  - Active Users    │
│  - Network I/O        │  - Error Rate      │  - API Calls/min   │
│  - Container Health   │  - Throughput      │  - AI Predictions  │
│  - Database Metrics   │  - Gold Price Lag  │  - Conversion Rate │
├─────────────────────────────────────────────────────────────────┤
│  📡 REAL-TIME DATA    │  🔒 SECURITY       │  💰 COST           │
│  - Data Source Status │  - Failed Logins   │  - Daily Spend     │
│  - Price Update Lag   │  - WAF Blocks      │  - Resource Util   │
│  - WebSocket Conn     │  - API Key Usage   │  - Forecast        │
│  - Cache Hit Rate     │  - Anomalies       │  - Optimization    │
└─────────────────────────────────────────────────────────────────┘
```

---

## 2. Monitoring Stack

### 2.1 Tools Selection

| Layer | Tool | Purpose | Cost |
|-------|------|---------|------|
| **Metrics** | CloudWatch | AWS native metrics | Included |
| **Logs** | CloudWatch Logs | Application logs | $0.50/GB |
| **Dashboard** | CloudWatch Dashboard + Grafana | Visualization | Grafana: Free tier |
| **APM** | AWS X-Ray | Distributed tracing | Included |
| **Uptime** | UptimeRobot (external) | External monitoring | Free tier |
| **Alerting** | PagerDuty (or SNS→Email/Slack) | Incident management | Free tier |

### 2.2 Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                         Applications                                │
│     (Frontend, API, AI Worker, WebSocket)                           │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      CloudWatch Agent / Logs                        │
│              (Metrics, Logs, Custom Metrics)                        │
└─────────────────────────────────────────────────────────────────────┘
                              │
          ┌───────────────────┼───────────────────┐
          ▼                   ▼                   ▼
┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐
│ CloudWatch       │  │ CloudWatch Logs  │  │ X-Ray            │
│ Metrics          │  │ Insights         │  │ Traces           │
└──────────────────┘  └──────────────────┘  └──────────────────┘
          │                   │                   │
          └───────────────────┼───────────────────┘
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      CloudWatch Alarms                              │
│              (Thresholds, Anomaly Detection)                        │
└─────────────────────────────────────────────────────────────────────┘
                              │
              ┌───────────────┼───────────────┐
              ▼               ▼               ▼
┌──────────────────┐  ┌──────────────┐  ┌──────────────┐
│ SNS Topics       │  │ Auto Scaling │  │ PagerDuty    │
│ (Notifications)  │  │ Triggers     │  │ (On-call)    │
└──────────────────┘  └──────────────┘  └──────────────┘
```

---

## 3. Key Metrics & KPIs

### 3.1 Infrastructure Metrics

```yaml
Compute (ECS Fargate):
  - CPUUtilization: Target < 70%
  - MemoryUtilization: Target < 80%
  - RunningTaskCount: Alert if < 2
  - TaskStartTime: Alert if > 2 minutes

Database (RDS PostgreSQL):
  - CPUUtilization: Warning > 70%, Critical > 85%
  - FreeableMemory: Warning < 500MB
  - DatabaseConnections: Alert if > 80% of max
  - ReadLatency: Warning > 20ms
  - WriteLatency: Warning > 20ms

Cache (ElastiCache Redis):
  - CPUUtilization: Warning > 70%
  - FreeableMemory: Warning < 100MB
  - CacheHits: Track hit rate
  - CacheMisses: Alert if spike
  - CurrConnections: Monitor connection count

Network:
  - ALB ResponseTime: p95 < 3 seconds
  - ALB 5xx Errors: < 1%
  - ALB 4xx Errors: < 5%
  - TargetConnectionErrors: Alert if > 0
```

### 3.2 Application Metrics

```yaml
API Performance:
  - RequestCount: Track per minute
  - Latency (p50, p95, p99):
      p50: < 200ms
      p95: < 1 second
      p99: < 3 seconds
  - ErrorRate: < 1%
  - ThrottledRequests: Alert if > 0

Gold Price Data Pipeline:
  - DataSourceLatency: < 5 seconds (real-time)
  - PriceUpdateInterval: < 10 seconds
  - DataGapDuration: Alert if > 30 seconds
  - CacheFreshness: Alert if > 60 seconds

AI Prediction Service:
  - PredictionLatency: < 2 seconds (QA requirement)
  - QueueDepth: Alert if > 100
  - PredictionSuccessRate: > 95%
  - ModelLoadTime: Track startup time

WebSocket Connections:
  - ActiveConnections: Track concurrent
  - ConnectionErrors: < 1%
  - MessageLatency: < 100ms
  - DisconnectionRate: Alert if spike
```

### 3.3 Business Metrics

```yaml
User Activity:
  - ConcurrentUsers: Track peak (target: 500+)
  - SessionDuration: Average time on site
  - PageViews: Per minute
  - BounceRate: Track trends

Trading Activity:
  - SignalsGenerated: Per hour/day
  - AlertTriggers: User-defined alerts
  - ChartInteractions: Zoom, pan, indicator changes

Data Accuracy (from QA requirements):
  - PriceDeviation: < 0.01% (real-time)
  - AIPredictionAccuracy: > 60%
```

---

## 4. Alerting Rules

### 4.1 Severity Levels

| Level | Response Time | Channel | Example |
|-------|---------------|---------|---------|
| **P1 (Critical)** | 15 minutes | Page/SMS/Call | Site down, Data pipeline broken |
| **P2 (High)** | 1 hour | Slack + Email | High error rate, High latency |
| **P3 (Medium)** | 4 hours | Email | Resource warning, Minor errors |
| **P4 (Low)** | Next day | Dashboard | Optimization opportunities |

### 4.2 Critical Alerts (P1)

```yaml
Alert: Site Down
Condition: ALB 5xx Errors > 10% สำหรับ 2 minutes
Action: Page on-call engineer
Runbook: /runbooks/site-down.md

Alert: Data Pipeline Failure
Condition: No price updates > 30 seconds
Action: Page on-call engineer
Runbook: /runbooks/data-pipeline-failure.md

Alert: Database Down
Condition: RDS Connection failed
Action: Page on-call engineer
Escalation: Auto-failover to Multi-AZ

Alert: AI Service Down
Condition: AI Worker tasks = 0 for 2 minutes
Action: Page on-call engineer + Notify Dev team
```

### 4.3 High Priority Alerts (P2)

```yaml
Alert: High Latency
Condition: API p95 latency > 3 seconds for 5 minutes
Action: Slack notification
Auto-Action: Scale up ECS tasks

Alert: High Error Rate
Condition: Error rate > 5% for 5 minutes
Action: Slack notification
Runbook: Check application logs

Alert: Gold Price Delay
Condition: Price data lag > 15 seconds
Action: Slack notification
Check: Data source status

Alert: Cache Issues
Condition: Cache hit rate < 50%
Action: Email notification
Action: Check Redis health
```

### 4.4 Warning Alerts (P3)

```yaml
Alert: High CPU
Condition: CPU > 70% for 10 minutes
Action: Email notification
Auto-Action: Consider scaling

Alert: Low Memory
Condition: Memory < 20% available
Action: Email notification

Alert: Disk Space
Condition: RDS storage > 80%
Action: Email notification
Auto-Action: Auto-scale storage

Alert: SSL Certificate Expiry
Condition: Certificate expires in 30 days
Action: Email notification
```

---

## 5. Dashboards

### 5.1 Executive Dashboard (High-level)

```
┌─────────────────────────────────────────────────────────────────────┐
│  XAU Trading Platform - System Health                               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  🟢 System Status: Healthy          🟢 Data Pipeline: Active        │
│                                                                     │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐     │
│  │ Concurrent      │  │ Response Time   │  │ Error Rate      │     │
│  │ Users           │  │ (p95)           │  │                 │     │
│  │                 │  │                 │  │                 │     │
│  │ 324             │  │ 245ms           │  │ 0.2%            │     │
│  │ ↑ 12%           │  │ ↓ 5%            │  │ → Stable        │     │
│  └─────────────────┘  └─────────────────┘  └─────────────────┘     │
│                                                                     │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐     │
│  │ Gold Price      │  │ AI Prediction   │  │ API Uptime      │     │
│  │ Update Lag      │  │ Latency         │  │ (24h)           │     │
│  │                 │  │                 │  │                 │     │
│  │ 2.3s            │  │ 1.2s            │  │ 99.98%          │     │
│  │ 🟢 Normal       │  │ 🟢 Good         │  │ 🟢 Excellent    │     │
│  └─────────────────┘  └─────────────────┘  └─────────────────┘     │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

### 5.2 Operations Dashboard (Technical)

```
┌─────────────────────────────────────────────────────────────────────┐
│  Infrastructure Metrics - Last 1 Hour                               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  CPU Utilization (%)
│  100% ┤                                    ╭────╮
│   80% ┤              ╭────╮               │    │
│   60% ┤   ╭────╮    │    │    ╭────╮     │    │
│   40% ┤  │    │   │    │   │    │    │    │
│   20% ┤──┤    ├───┤    ├───┤    ├────┤    ├────
│    0% ┼──┴────┴───┴────┴───┴────┴────┴────┴────
│       10:00  10:15  10:30  10:45  11:00  11:15  
│                                                                     │
│  ECS Tasks: 5 running    RDS CPU: 25%    Redis Hit: 85%            │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │ Recent Alerts (Last 24h)                                    │   │
│  │ ─────────────────────────────────────────────────────────── │   │
│  │ 10:15  [P3] High CPU on API-2 (auto-resolved)               │   │
│  │ 09:30  [P4] Low cache hit rate (monitoring)                 │   │
│  │ 08:00  [P2] Price data lag > 10s (resolved)                 │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

### 5.3 Real-time Data Pipeline Dashboard

```yaml
Dashboard: Gold Price Data Pipeline
Refresh: 5 seconds

Panels:
  - Current Gold Price (XAU/USD):
      Value: $2,347.52
      Last Update: 2s ago
      Status: 🟢 Live

  - Data Source Status:
      Yahoo Finance: 🟢 Connected
      Alpha Vantage: 🟢 Standby
      Fallback: Ready

  - Price Update Timeline:
      Last 10 updates visualized
      Highlight delays > 5s

  - Cache Status:
      Hit Rate: 87%
      Miss Rate: 13%
      Keys in Cache: 1,247

  - WebSocket Connections:
      Active: 324
      Peak (24h): 512
      Disconnects (1h): 3
```

---

## 6. Log Management

### 6.1 Log Categories

```yaml
Application Logs:
  Level: INFO, WARN, ERROR
  Format: JSON
  Fields:
    - timestamp: ISO8601
    - level: Log level
    - service: Service name
    - message: Log message
    - trace_id: Correlation ID
    - user_id: (if applicable)
    - duration_ms: (for requests)

Access Logs:
  Source: ALB + Application
  Fields:
    - timestamp
    - method: HTTP method
    - path: Request path
    - status_code
    - response_time_ms
    - user_agent
    - client_ip

Error Logs:
  Level: ERROR, FATAL
  Fields:
    - error_type
    - error_message
    - stack_trace
    - context
    - severity

Audit Logs (ถ้ามี):
  Events:
    - Login/Logout
    - Settings changes
    - Alert configuration
```

### 6.2 Log Retention

| Log Type | Retention | Cost Estimation |
|----------|-----------|-----------------|
| Application Logs | 30 days | ~$50/month |
| Access Logs | 90 days | ~$30/month |
| Error Logs | 1 year | ~$20/month |
| Audit Logs | 7 years | ~$10/month |

### 6.3 Log Queries (CloudWatch Insights)

```sql
-- หา Errors ใน 1 ชั่วโมงล่าสุด
fields @timestamp, @message
| filter level = "ERROR"
| sort @timestamp desc
| limit 100

-- หา Slow API calls (> 3 seconds)
fields @timestamp, path, duration_ms
| filter duration_ms > 3000
| stats count() by path
| sort count desc

-- Gold price update latency
fields @timestamp, @message
| filter message like /price_update/
| parse @message "latency_ms: *" as latency
| stats avg(latency), max(latency) by bin(5m)

-- Error rate by service
fields @timestamp, service, level
| filter level in ["ERROR", "FATAL"]
| stats count() as errors by service, bin(1h)
```

---

## 7. Incident Response

### 7.1 Incident Severity Matrix

| Impact | Low Users | Medium Users | High Users |
|--------|-----------|--------------|------------|
| **Site Down** | P2 | P1 | P1 |
| **Data Delay > 5min** | P3 | P2 | P1 |
| **AI Service Down** | P3 | P2 | P2 |
| **Slow Performance** | P4 | P3 | P2 |
| **Feature Broken** | P4 | P3 | P2 |

### 7.2 On-call Rotation

```yaml
Schedule:
  Primary: แอตลาส (Week 1)
  Secondary: เทอร์โบ (Week 1)
  Primary: TBD (Week 2)
  Secondary: TBD (Week 2)

Handoff:
  Time: Every Monday 09:00
  Method: Shift notes + Dashboard review

Escalation:
  L1: On-call engineer (15 min)
  L2: Operations Lead (30 min)
  L3: Project Manager (1 hour)
```

### 7.3 Post-Incident Review

```yaml
Required for: All P1/P2 incidents
Timeline: Within 48 hours
Attendees: Operations, Dev, QA (as needed)

Template:
  - Timeline of events
  - Root cause analysis (5 Whys)
  - Impact assessment
  - Resolution steps
  - Action items (with owners)
  - Lessons learned
```

---

## 8. Runbooks

### 8.1 Data Pipeline Failure

```yaml
Title: Gold Price Data Pipeline Failure
Severity: P1

Symptoms:
  - Price not updating on dashboard
  - Alert: "No price updates > 30 seconds"
  - Users report stale data

Diagnosis:
  1. Check data source status
  2. Check API rate limits
  3. Check WebSocket connections
  4. Check cache status

Resolution Steps:
  1. Switch to backup data source
  2. Restart data ingestion service
  3. Clear cache if corrupted
  4. Verify data flow restored

Rollback:
  - Revert to previous working state
  - Notify users of temporary data delay
```

### 8.2 High Latency

```yaml
Title: API High Latency
Severity: P2

Symptoms:
  - p95 latency > 3 seconds
  - User complaints about slow loading
  - Dashboard timeout errors

Diagnosis:
  1. Check ECS CPU/Memory
  2. Check RDS connection count
  3. Check Redis cache hit rate
  4. Check external API latency

Resolution Steps:
  1. Scale up ECS tasks (+2)
  2. Check for N+1 query problems
  3. Verify cache warming
  4. Enable request sampling for analysis
```

### 8.3 Database Failover

```yaml
Title: RDS Failover to Standby
Severity: P1

Symptoms:
  - Database connection errors
  - Multi-AZ failover alert
  - Brief service interruption

Diagnosis:
  1. Check RDS events
  2. Check application error logs
  3. Verify standby promoted

Resolution Steps:
  1. Wait for failover complete (2-3 min)
  2. Verify application reconnects
  3. Monitor for errors
  4. Schedule post-mortem

Communication:
  - Status page update
  - User notification (ถ้า downtime > 5 min)
```

---

## 9. Dependencies จากทีมอื่น

### 9.1 รอจาก Planning
- [ ] XAU_PRD_v0.1 (SLA requirements)
- [ ] Business metrics definitions
- [ ] Escalation contacts

### 9.2 รอจาก Development
- [ ] Application log format
- [ ] Health check endpoints
- [ ] Custom metrics endpoints
- [ ] Error codes documentation

### 9.3 รอจาก QA/QC
- [ ] Load test schedule (สำหรับ monitoring validation)
- [ ] Performance benchmarks
- [ ] Alert testing requirements

### 9.4 รอจาก DevSecOps
- [ ] Security monitoring requirements
- [ ] Audit log specifications
- [ ] Compliance requirements

---

## 10. Next Steps

### Phase 1: Setup (รอ PRD)
1. Setup CloudWatch dashboards
2. Configure basic alarms
3. Setup SNS topics

### Phase 2: Integration
1. Instrument applications with custom metrics
2. Setup log aggregation
3. Configure PagerDuty integration

### Phase 3: Validation
1. Test alerts (chaos engineering)
2. Validate runbooks
3. Train team on incident response

---

## 11. Deliverables Checklist

- [x] Monitoring Strategy Document (this document)
- [x] CloudWatch Dashboard definitions (JSON + Terraform)
- [x] Alert configuration (Terraform)
- [x] Runbook library (3 runbooks)
- [x] On-call rotation schedule
- [x] Incident response procedures
- [x] Log analysis queries
- [x] Setup automation scripts

---

**เอกสารจัดทำโดย:** Operations Team (แอตลาส/เทอร์โบ)  
**วันที่จัดทำ:** 2026-03-24  
**เวอร์ชัน:** v1.0  
**สถานะ:** ✅ Complete - พร้อมใช้งาน
