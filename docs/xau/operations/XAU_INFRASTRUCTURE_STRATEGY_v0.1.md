# XAU Gold Trading Analysis - Infrastructure Strategy v0.1

> เอกสารกลยุทธ์ Infrastructure และ Deployment สำหรับโปรเจกต์ XAU
> 
> จัดทำโดย: Operations Team (แอตลาส/เทอร์โบ)
> วันที่: 2026-03-24
> สถานะ: Draft v0.1

---

## 1. ภาพรวมกลยุทธ์ Infrastructure

### 1.1 เป้าหมายหลัก
- รองรับผู้ใช้ 500+ concurrent users (ตาม QA requirements)
- รองรับ load spike ช่วงตลาดเปิด (100 → 1000 users ใน 1 นาที)
- Latency ต่ำกว่า 5 วินาทีสำหรับ real-time data
- High availability (99.9% uptime)
- Auto-scaling ตาม demand

### 1.2 Cloud Provider Selection

| Provider | Pros | Cons | คะแนน |
|----------|------|------|-------|
| **AWS** | Ecosystem สมบูรณ์, Managed services เยอะ, มี region ในไทย (soon) | ราคาสูงกว่าเล็กน้อย | ⭐⭐⭐⭐⭐ |
| **GCP** | BigQuery ดี, AI/ML services, Live migration | Smaller market share in Thailand | ⭐⭐⭐⭐ |
| **Azure** | Enterprise integration, Thai language support | Learning curve สูง | ⭐⭐⭐⭐ |

**คำแนะนำ: AWS (Primary) + Vercel (Frontend)**

---

## 2. System Architecture

### 2.1 High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                              Users                                      │
│                    (Web App, Mobile Browser)                            │
└─────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                         CloudFront CDN                                  │
│                    (Static Assets, Caching)                             │
└─────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                         Route 53 (DNS)                                  │
└─────────────────────────────────────────────────────────────────────────┘
                                    │
              ┌─────────────────────┴─────────────────────┐
              ▼                                           ▼
┌──────────────────────────────┐              ┌──────────────────────────────┐
│      Vercel (Frontend)       │              │    AWS ALB (API Gateway)     │
│   Next.js / React Static     │              │    Load Balancer             │
└──────────────────────────────┘              └──────────────────────────────┘
                                                           │
                              ┌────────────────────────────┼────────────────────────────┐
                              ▼                            ▼                            ▼
┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐
│  ECS Fargate     │  │  ECS Fargate     │  │  ECS Fargate     │  │  ECS Fargate     │
│  (API Server)    │  │  (API Server)    │  │  (AI Worker)     │  │  (WebSocket)     │
│  Auto-scaling    │  │  Auto-scaling    │  │  GPU Spot        │  │  Real-time       │
└──────────────────┘  └──────────────────┘  └──────────────────┘  └──────────────────┘
                              │                            │
                              ▼                            ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    ElastiCache Redis Cluster                            │
│              (Session, Cache, Real-time Data)                           │
└─────────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    RDS PostgreSQL (Multi-AZ)                            │
│              (User Data, Trade History, Config)                         │
└─────────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    S3 (Static Assets, Backups)                          │
└─────────────────────────────────────────────────────────────────────────┘
```

### 2.2 Component Specifications

#### Frontend (Vercel)
```yaml
Platform: Vercel
Framework: Next.js 14 (Static Export) หรือ React + Vite
CDN: Global Edge Network
HTTPS: Auto SSL
Branch Deploys: Enabled (Preview per PR)
```

#### Backend (AWS ECS Fargate)
```yaml
Service: ECS Fargate (Serverless Containers)
Task Definition:
  CPU: 256 - 1024 (configurable)
  Memory: 512MB - 2GB (configurable)
  Auto-scaling:
    Min: 2 tasks
    Max: 20 tasks
    Target CPU: 70%
    Target Memory: 80%
    Scale-up: +2 tasks เมื่อ threshold ถูกทะลุ
    Scale-down: -1 task เมื่อ utilization ต่ำกว่า 30% นาน 5 นาที
```

#### Database
```yaml
Primary: RDS PostgreSQL 15
  Instance: db.t3.medium (ตัวอย่างเริ่มต้น)
  Multi-AZ: Enabled (High Availability)
  Storage: 100GB GP3 (Auto-scaling)
  Backup: Daily automated, 7-day retention
  Encryption: AES-256

Cache: ElastiCache Redis 7
  Node Type: cache.t3.micro (เริ่มต้น)
  Cluster Mode: Disabled (เริ่มต้น)
  Auto-scaling: Enabled
  Eviction Policy: allkeys-lru
```

#### Real-time Data
```yaml
Service: API Gateway WebSocket + Lambda
หรือ: ECS Service with Socket.io

Configuration:
  Connection Timeout: 10 minutes
  Max Connections: 10,000 (per region)
  Message Size: 128 KB max
```

---

## 3. Auto-scaling Configuration

### 3.1 Market Hours Scaling Strategy

```yaml
# ช่วงเวลาตลาดเปิด (High Load)
Market Open Hours:
  - 08:00-10:00 UTC (London Open)
  - 13:00-16:00 UTC (New York Open)
  - 00:00-02:00 UTC (Sydney Open)
  - Weekend: Low capacity

Auto-scaling Rules:
  Scheduled Scaling:
    - Scale to 5 tasks 15 นาทีก่อนตลาดเปิด
    - Scale to 2 tasks 30 นาทีหลังตลาดปิด
  
  Dynamic Scaling:
    - Target Tracking: CPU 70%, Memory 80%
    - Step Scaling:
        CPU > 80%: +3 tasks
        CPU > 90%: +5 tasks
        CPU < 30%: -2 tasks
    
  Predictive Scaling (ถ้าใช้ ML):
    - Forecast based on historical patterns
    - Pre-warm 10 นาทีก่อน predicted spike
```

### 3.2 Load Spike Handling

```yaml
Scenario: 100 → 1000 users ใน 1 นาที

Response Plan:
  1. ECS Auto-scaling triggers (30 seconds)
  2. New tasks spin up (60-90 seconds)
  3. ALB health checks pass (10 seconds)
  4. Traffic distributed

Circuit Breaker:
  - Max connections per task: 500
  - Queue depth: 1000 requests
  - Timeout: 30 seconds
  - Fallback: Static cached data

Emergency Scaling:
  - Max tasks: 50 (emergency override)
  - Burst capacity: On-demand instances
```

---

## 4. Cost Estimation

### 4.1 Monthly Cost (Estimated)

| Service | Configuration | ราคา/เดือน (USD) |
|---------|---------------|------------------|
| Vercel Pro | Team Plan | $20 |
| ECS Fargate | 2-10 tasks avg | $50-200 |
| RDS PostgreSQL | db.t3.medium Multi-AZ | $80 |
| ElastiCache Redis | cache.t3.micro | $15 |
| ALB | 1 ALB + LCU | $25 |
| CloudFront | 100GB transfer | $10 |
| S3 | 50GB storage | $2 |
| Secrets Manager | 10 secrets | $4 |
| CloudWatch | Logs + Metrics | $20 |
| **รวม** | | **~$226-376** |

### 4.2 Cost Optimization

```yaml
Savings Strategies:
  1. Reserved Instances (RDS): 30-40% savings (1-year)
  2. Spot Instances (AI Workers): 70-90% savings
  3. S3 Intelligent Tiering: Auto-archive old data
  4. CloudFront caching: Reduce origin requests
  5. Right-sizing: Monitor and adjust resources
```

---

## 5. Deployment Strategy

### 5.1 CI/CD Pipeline

```yaml
Pipeline: GitHub Actions → AWS

Stages:
  Build:
    - npm ci
    - npm run build
    - npm run test
    - Docker build
    - Push to ECR
  
  Deploy Staging:
    - Deploy to ECS (staging cluster)
    - Run integration tests
    - Smoke tests
  
  Deploy Production:
    - Approval gate
    - Blue/Green deployment
    - Health checks
    - Route traffic
```

### 5.2 Blue/Green Deployment

```yaml
Strategy: Blue/Green with ALB

Process:
  1. Deploy new version to Green environment
  2. Run health checks (Green)
  3. Switch ALB target group (10% → 50% → 100%)
  4. Monitor for 10 minutes
  5. Keep Blue for 1 hour (rollback if needed)
  6. Terminate Blue

Rollback:
  - Automatic: Health check failures > 10%
  - Manual: One-click rollback to previous version
  - Time to rollback: < 30 seconds
```

---

## 6. Disaster Recovery

### 6.1 RPO/RTO Targets

| Scenario | RPO (Data Loss) | RTO (Recovery Time) |
|----------|-----------------|---------------------|
| Database Failure | 5 minutes | 15 minutes (Multi-AZ failover) |
| Region Failure | 1 hour | 4 hours (Cross-region restore) |
| Complete Outage | 24 hours | 24 hours (Full restore) |

### 6.2 Backup Strategy

```yaml
Database:
  - Automated: Daily snapshots
  - Manual: Before major deployments
  - Cross-region: Weekly copy to backup region
  - Retention: 30 days

Configuration:
  - S3 versioning enabled
  - CloudFormation templates in Git
  - Infrastructure as Code (Terraform)
```

---

## 7. Security & Compliance

### 7.1 Network Security

```yaml
VPC Configuration:
  - Private subnets for ECS tasks
  - Public subnets for ALB only
  - NAT Gateway for outbound traffic
  - VPC Endpoints for AWS services

Security Groups:
  - ALB: 443 inbound only
  - ECS: Port 80 from ALB only
  - RDS: Port 5432 from ECS only
  - Redis: Port 6379 from ECS only
```

### 7.2 Data Protection

```yaml
Encryption:
  - RDS: AES-256 encryption at rest
  - EBS: Encrypted volumes
  - S3: SSE-S3 or SSE-KMS
  - Transit: TLS 1.2+ ทุก endpoint

Secrets Management:
  - AWS Secrets Manager สำหรับ API keys
  - Automatic rotation (ถ้า support)
  - No hardcoded credentials
```

---

## 8. Dependencies จากทีมอื่น

### 8.1 รอจาก Planning
- [ ] XAU_PRD_v0.1 (ตรวจสอบ requirements)
- [ ] Data Source decision (Yahoo Finance vs Alpha Vantage)
- [ ] Expected traffic estimates (MAU, concurrent users)

### 8.2 รอจาก Development
- [ ] Docker image specifications
- [ ] Environment variables list
- [ ] Health check endpoints
- [ ] WebSocket requirements

### 8.3 รอจาก DevSecOps
- [ ] Security baseline configuration
- [ ] WAF rules
- [ ] IAM policies

### 8.4 รอจาก QA/QC
- [ ] Load test scripts (k6)
- [ ] Performance benchmarks
- [ ] Monitoring requirements

---

## 9. Next Steps

### Phase 1: Foundation (รอ PRD)
1. รีวิว PRD v0.1 จาก Planning
2. Refine architecture ตาม requirements
3. Setup AWS account and VPC

### Phase 2: Infrastructure Setup
1. Deploy Terraform/CloudFormation templates
2. Setup ECS cluster and RDS
3. Configure CI/CD pipeline
4. Setup monitoring stack

### Phase 3: Production Readiness
1. Load testing
2. Security audit
3. Disaster recovery drill
4. Documentation

---

## 10. Deliverables Checklist

- [x] Infrastructure Strategy Document (this document)
- [ ] Terraform/CloudFormation templates
- [ ] Deployment runbooks
- [ ] Monitoring & Alerting setup
- [ ] Cost monitoring dashboard
- [ ] Disaster recovery procedures

---

**เอกสารจัดทำโดย:** Operations Team (แอตลาส/เทอร์โบ)  
**วันที่จัดทำ:** 2026-03-24  
**เวอร์ชัน:** v0.1  
**สถานะ:** Draft - รอ PRD และ coordination จากทีมอื่น
