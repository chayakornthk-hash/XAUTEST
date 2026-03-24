# Operations Runbooks - XAU Project

> รวม Runbooks สำหรับการจัดการ Incidents ในโปรเจกต์ XAU

---

## 📚 รายการ Runbooks

| Runbook | Severity | Response Time | Description |
|---------|----------|---------------|-------------|
| [Data Pipeline Failure](./data-pipeline-failure.md) | P1 (Critical) | 15 min | Gold price data pipeline failure |
| [API High Latency](./api-high-latency.md) | P2 (High) | 1 hour | API response time degradation |
| [Database Failover](./database-failover.md) | P1 (Critical) | 15 min | RDS Multi-AZ failover |

---

## 🚨 Severity Levels

| Level | Response Time | Channels | Examples |
|-------|---------------|----------|----------|
| **P1 (Critical)** | 15 minutes | Page/SMS/Call | Site down, Data pipeline broken, Database failure |
| **P2 (High)** | 1 hour | Slack + Email | High latency, High error rate, Price delay |
| **P3 (Medium)** | 4 hours | Email | Resource warnings, Minor errors |
| **P4 (Low)** | Next day | Dashboard | Optimization opportunities |

---

## 📞 Escalation Path

```
L1: On-call Engineer (15 min)
  ↓
L2: Operations Lead (@แอตลาส) (30 min)
  ↓
L3: Project Manager (1 hour)
  ↓
War Room: All team leads
```

---

## 🛠️ การใช้ Runbook

### 1. เมื่อได้รับ Alert

1. Acknowledge alert ใน PagerDuty/Slack
2. เปิด Runbook ที่เกี่ยวข้อง
3. ทำตามขั้นตอน Initial Assessment
4. บันทึกเวลาและสิ่งที่ทำ

### 2. ระหว่างแก้ไข

1. ทำตาม Diagnosis Steps
2. ลอง Resolution Steps ตามลำดับ
3. ถ้าไม่สำเร็จในเวลาที่กำหนด → Escalate
4. คอยอัปเดตสถานะใน #ops-alerts

### 3. หลังแก้ไขเสร็จ

1. Verify ว่าปัญหาหายจริง
2. ส่งสรุปใน #ops-alerts
3. สร้าง Post-mortem (สำหรับ P1/P2)
4. อัปเดต Runbook ถ้ามีขั้นตอนใหม่

---

## 📋 Templates

### Incident Update Template

```
🟡 UPDATE: [Brief title]
Time: [Timestamp]
Status: [Investigating/Identified/Monitoring/Resolved]
Impact: [User impact description]
Action: [What we're doing]
ETA: [Estimated resolution time]
```

### Resolution Summary Template

```
🟢 RESOLVED: [Title]
Duration: [XX minutes]
Root Cause: [Brief description]
Action Taken: [What fixed it]
Impact: [Users affected, duration]
Next Steps: [Prevention measures]
```

---

## 🔧 Quick Commands

```bash
# Check ECS service status
aws ecs describe-services --cluster xau-gold-trading --services xau-api

# Check RDS status
aws rds describe-db-instances --db-instance-identifier xau-postgres

# Tail application logs
aws logs tail /aws/ecs/xau-api --since 10m

# Get CloudWatch metrics
aws cloudwatch get-metric-statistics \
  --namespace AWS/ApplicationELB \
  --metric-name TargetResponseTime \
  --start-time $(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 3600 \
  --statistics Average
```

---

## 📚 References

- [Operations Deliverable Summary](../../docs/xau/operations/OPERATIONS_DELIVERABLE_SUMMARY.md)
- [Monitoring & Alerting Strategy](../../docs/xau/operations/XAU_MONITORING_ALERTING_v0.1.md)
- [QA/QC Health Check Scripts](../../scripts/qa-qc/health-check.sh)

---

**Last Updated:** 2026-03-24  
**Owner:** Operations Team (เทอร์โบ)
