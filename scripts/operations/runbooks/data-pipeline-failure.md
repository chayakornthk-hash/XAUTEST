# Runbook: Gold Price Data Pipeline Failure

> **Severity:** P1 (Critical)  
> **Response Time:** 15 minutes  
> **Last Updated:** 2026-03-24  
> **Owner:** Operations Team (เทอร์โบ)

---

## 1. Alert Trigger

```yaml
Alert Name: xau-gold-trading-gold-price-stale-critical
Condition: No gold price updates for 3 minutes
Metric: GoldPriceUpdatesPerMinute < 1
```

---

## 2. Initial Assessment (First 2 minutes)

### 2.1 Quick Checks

```bash
# Check current gold price endpoint
curl -s https://api.xau.local/api/gold/price | jq .

# Check health endpoint
curl -s https://api.xau.local/health | jq .

# Check recent application logs
aws logs tail /aws/ecs/xau-gold-trading --since 5m --filter "price"
```

### 2.2 Verify Data Source Status

| Data Source | Check Command | Expected Result |
|-------------|---------------|-----------------|
| Yahoo Finance | `curl -s https://query1.finance.yahoo.com/v8/finance/chart/XAUUSD` | HTTP 200 with data |
| Alpha Vantage | `curl -s "https://www.alphavantage.co/query?function=CURRENCY_EXCHANGE_RATE&from_currency=XAU&to_currency=USD&apikey=XXX"` | JSON response |
| Fallback Source | Check backup data file | File exists with recent timestamp |

---

## 3. Diagnosis Steps

### 3.1 Check Data Ingestion Service

```bash
# Check ECS Task Status
aws ecs describe-services \
  --cluster xau-gold-trading \
  --services xau-data-ingestion

# Check task logs
aws logs tail /aws/ecs/xau-data-ingestion --since 10m
```

**Expected Output:**
- Service status: `ACTIVE`
- Running count: >= 1
- No recent errors in logs

### 3.2 Check WebSocket Connections

```bash
# Check WebSocket server status
aws ecs describe-services \
  --cluster xau-gold-trading \
  --services xau-websocket

# Verify WebSocket connections metric
aws cloudwatch get-metric-statistics \
  --namespace XAU/Application \
  --metric-name WebSocketConnections \
  --start-time $(date -u -d '5 minutes ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 60 \
  --statistics Average
```

### 3.3 Check Cache Status

```bash
# Connect to Redis and check cache
redis-cli -h xau-redis.cache.amazonaws.com INFO stats

# Check for gold price keys
redis-cli -h xau-redis.cache.amazonaws.com KEYS "gold:price:*"

# Check TTL on price keys
redis-cli -h xau-redis.cache.amazonaws.com TTL "gold:price:current"
```

**Expected Results:**
- `keyspace_hits` increasing
- Price keys exist with TTL > 0
- `connected_clients` > 0

---

## 4. Resolution Steps

### 4.1 Switch to Backup Data Source (If primary fails)

```bash
# Update environment variable to use backup source
aws ecs update-service \
  --cluster xau-gold-trading \
  --service xau-data-ingestion \
  --force-new-deployment

# Set environment override
aws ecs register-task-definition \
  --cli-input-json file://tasks/xau-data-ingestion-backup.json
```

### 4.2 Restart Data Ingestion Service

```bash
# Force new deployment (restarts all tasks)
aws ecs update-service \
  --cluster xau-gold-trading \
  --service xau-data-ingestion \
  --force-new-deployment

# Wait for stable state
aws ecs wait services-stable \
  --cluster xau-gold-trading \
  --services xau-data-ingestion
```

### 4.3 Clear Corrupted Cache

```bash
# Flush gold price cache only (careful!)
redis-cli -h xau-redis.cache.amazonaws.com DEL "gold:price:current"
redis-cli -h xau-redis.cache.amazonaws.com DEL "gold:price:last_update"

# Verify cache cleared
redis-cli -h xau-redis.cache.amazonaws.com KEYS "gold:price:*"
```

### 4.4 Manual Price Update (Emergency)

```bash
# Trigger manual price update via API
curl -X POST https://api.xau.local/admin/refresh-price \
  -H "Authorization: Bearer $ADMIN_TOKEN" \
  -H "Content-Type: application/json"
```

---

## 5. Verification

### 5.1 Confirm Data Flow Restored

```bash
# Monitor price updates for 2 minutes
for i in {1..12}; do
  curl -s https://api.xau.local/api/gold/price | jq '.timestamp'
  sleep 10
done
```

### 5.2 Check Metrics

```bash
# Verify CloudWatch metrics
aws cloudwatch get-metric-statistics \
  --namespace XAU/Application \
  --metric-name GoldPriceUpdatesPerMinute \
  --start-time $(date -u -d '5 minutes ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 60 \
  --statistics Sum
```

**Expected:** Sum >= 1 per minute

### 5.3 Verify Alert Cleared

Check CloudWatch Alarms console for:
- `xau-gold-trading-gold-price-stale-critical` = OK state

---

## 6. Communication

### 6.1 Internal Notification

```
Channel: #ops-alerts
Message: 
🟢 RESOLVED: Gold Price Data Pipeline
Duration: XX minutes
Root Cause: [TBD during post-mortem]
Action Taken: [Brief description]
```

### 6.2 User Communication (If > 5 min downtime)

```
Channel: #user-updates
Message:
⚠️ Price Data Delay Resolved
We experienced a brief delay in gold price updates. 
All data is now current. Thank you for your patience.
```

---

## 7. Post-Incident Actions

- [ ] Create post-mortem document within 48 hours
- [ ] Update runbook if procedure changed
- [ ] Review monitoring thresholds
- [ ] Schedule follow-up task to prevent recurrence

---

## 8. Escalation Path

| Time | Action | Contact |
|------|--------|---------|
| 0 min | Start runbook | On-call Engineer |
| 10 min | Escalate to L2 | Operations Lead (@แอตลาส) |
| 20 min | Escalate to L3 | Project Manager |
| 30 min | War room | All team leads |

---

**Related Runbooks:**
- [API High Latency](./api-high-latency.md)
- [Database Failover](./database-failover.md)
