# Runbook: API High Latency

> **Severity:** P2 (High)  
> **Response Time:** 1 hour  
> **Last Updated:** 2026-03-24  
> **Owner:** Operations Team (เทอร์โบ)

---

## 1. Alert Trigger

```yaml
Alert Name: xau-gold-trading-api-latency-p95-high
Condition: API p95 latency > 3 seconds for 5 minutes
Metric: TargetResponseTime (p95) > 3000ms
```

---

## 2. Initial Assessment (First 5 minutes)

### 2.1 Verify Alert

```bash
# Check current latency metrics
aws cloudwatch get-metric-statistics \
  --namespace AWS/ApplicationELB \
  --metric-name TargetResponseTime \
  --dimensions Name=LoadBalancer,Value=$ALB_ARN_SUFFIX \
  --start-time $(date -u -d '10 minutes ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 60 \
  --statistics "p50" "p95" "p99"
```

### 2.2 Check Error Rates

```bash
# Get error counts by status code
aws cloudwatch get-metric-statistics \
  --namespace AWS/ApplicationELB \
  --metric-name HTTPCode_Target_5XX_Count \
  --dimensions Name=LoadBalancer,Value=$ALB_ARN_SUFFIX \
  --start-time $(date -u -d '10 minutes ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 60 \
  --statistics Sum
```

---

## 3. Diagnosis Steps

### 3.1 Infrastructure Metrics

```bash
# ECS CPU and Memory
aws cloudwatch get-metric-statistics \
  --namespace AWS/ECS \
  --metric-name CPUUtilization \
  --dimensions Name=ClusterName,Value=xau-gold-trading Name=ServiceName,Value=xau-api \
  --start-time $(date -u -d '15 minutes ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 60 \
  --statistics Average

# RDS Performance
aws cloudwatch get-metric-statistics \
  --namespace AWS/RDS \
  --metric-name CPUUtilization \
  --dimensions Name=DBInstanceIdentifier,Value=xau-postgres \
  --start-time $(date -u -d '15 minutes ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 60 \
  --statistics Average
```

### 3.2 Check Database Connections

```bash
# Current database connections
aws cloudwatch get-metric-statistics \
  --namespace AWS/RDS \
  --metric-name DatabaseConnections \
  --dimensions Name=DBInstanceIdentifier,Value=xau-postgres \
  --start-time $(date -u -d '15 minutes ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 60 \
  --statistics Average

# Check for connection errors in logs
aws logs tail /aws/ecs/xau-api --since 10m --filter "connection"
```

### 3.3 Cache Performance

```bash
# Redis cache hit rate
aws cloudwatch get-metric-statistics \
  --namespace AWS/ElastiCache \
  --metric-name CacheHits \
  --dimensions Name=CacheClusterId,Value=xau-redis \
  --start-time $(date -u -d '15 minutes ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 60 \
  --statistics Sum

# If hit rate < 50%, possible cache issue
```

### 3.4 Application Logs

```bash
# Find slow requests (> 3 seconds)
aws logs insights --region ap-southeast-1 \
  --log-group-name /aws/ecs/xau-api \
  --start-time $(date -u -d '15 minutes ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --query "fields @timestamp, @message, duration_ms, path | filter duration_ms > 3000 | sort @timestamp desc | limit 20"
```

---

## 4. Resolution Steps

### 4.1 Scale Up ECS Tasks (Immediate)

```bash
# Increase task count
aws ecs update-service \
  --cluster xau-gold-trading \
  --service xau-api \
  --desired-count 6  # Increase from current

# Wait for tasks to start
aws ecs wait services-stable \
  --cluster xau-gold-trading \
  --services xau-api
```

### 4.2 Check for N+1 Query Issues

```bash
# Query for repeated database queries
aws logs insights --region ap-southeast-1 \
  --log-group-name /aws/ecs/xau-api \
  --start-time $(date -u -d '10 minutes ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --query "fields @timestamp, @message | filter @message like /SELECT/ | stats count() as query_count by bin(1m) | sort query_count desc | limit 10"

# If count > 100/minute, likely N+1 issue - notify Development team
```

### 4.3 Enable Request Sampling (For Analysis)

```bash
# Enable detailed logging temporarily
aws ecs update-service \
  --cluster xau-gold-trading \
  --service xau-api \
  --force-new-deployment

# Set LOG_LEVEL=debug in task definition (temporary)
```

### 4.4 Cache Warming (If cache miss high)

```bash
# Trigger cache warming endpoint
curl -X POST https://api.xau.local/admin/warm-cache \
  -H "Authorization: Bearer $ADMIN_TOKEN"

# Monitor cache hit rate improvement
watch -n 10 'aws cloudwatch get-metric-statistics --namespace AWS/ElastiCache --metric-name CacheHitRate --dimensions Name=CacheClusterId,Value=xau-redis --start-time $(date -u -d "5 minutes ago" +%Y-%m-%dT%H:%M:%S) --end-time $(date -u +%Y-%m-%dT%H:%M:%S) --period 60 --statistics Average'
```

---

## 5. Verification

### 5.1 Confirm Latency Improved

```bash
# Check current p95 latency
for i in {1..6}; do
  aws cloudwatch get-metric-statistics \
    --namespace AWS/ApplicationELB \
    --metric-name TargetResponseTime \
    --dimensions Name=LoadBalancer,Value=$ALB_ARN_SUFFIX \
    --start-time $(date -u -d '2 minutes ago' +%Y-%m-%dT%H:%M:%S) \
    --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
    --period 60 \
    --extended-statistics p95 \
    --query 'Datapoints[0].ExtendedStatistics.p95'
  sleep 10
done
```

**Target:** p95 < 1 second

### 5.2 Load Test (Optional)

```bash
# Run quick load test
./scripts/load-test.sh --duration 60 --rps 50

# Check if latency remains stable under load
```

---

## 6. Rollback (If scaling didn't help)

If scaling doesn't resolve the issue within 15 minutes:

1. Check for deployment issues
2. Consider rolling back to previous version
3. Notify Development team immediately

```bash
# Rollback to previous task definition
aws ecs update-service \
  --cluster xau-gold-trading \
  --service xau-api \
  --task-definition xau-api:PREVIOUS_REVISION
```

---

## 7. Communication

```
Channel: #ops-alerts
Message:
🟡 RESOLVED: API High Latency
Duration: XX minutes
Root Cause: [High load / Database issue / Cache miss / etc.]
Action Taken: Scaled ECS tasks from X to Y
Monitoring: Continuing to observe
```

---

## 8. Prevention

- [ ] Review auto-scaling policies
- [ ] Optimize slow database queries
- [ ] Increase cache TTL for frequently accessed data
- [ ] Consider read replicas for RDS
