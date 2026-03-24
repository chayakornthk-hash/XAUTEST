# Runbook: Database Failover to Standby

> **Severity:** P1 (Critical)  
> **Response Time:** 15 minutes  
> **Last Updated:** 2026-03-24  
> **Owner:** Operations Team (เทอร์โบ)

---

## 1. Alert Trigger

```yaml
Alert Name: xau-gold-trading-rds-connection-failure-critical
Condition: RDS has no connections for 2 minutes
Metric: DatabaseConnections < 1
```

**Additional Indicators:**
- RDS Multi-AZ failover event
- Application connection errors
- Database latency spike

---

## 2. Initial Assessment (First 2 minutes)

### 2.1 Check RDS Events

```bash
# Get recent RDS events
aws rds describe-events \
  --source-identifier xau-postgres \
  --source-type db-instance \
  --duration 30

# Check instance status
aws rds describe-db-instances \
  --db-instance-identifier xau-postgres \
  --query 'DBInstances[0].[DBInstanceStatus,AvailabilityZone,SecondaryAvailabilityZone,PendingModifiedValues]'
```

**Expected Values:**
- `DBInstanceStatus`: `available` (after failover complete)
- Failover typically takes 60-120 seconds

### 2.2 Check Application Impact

```bash
# Check application error logs
aws logs tail /aws/ecs/xau-api --since 5m --filter "connection"

# Count connection errors
aws logs insights --region ap-southeast-1 \
  --log-group-name /aws/ecs/xau-api \
  --start-time $(date -u -d '5 minutes ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --query "fields @timestamp, @message | filter @message like /connection failed/ or @message like /ECONNREFUSED/ | stats count()"
```

---

## 3. Failover Process

### 3.1 Automatic Failover (Multi-AZ)

AWS RDS Multi-AZ automatically handles failover:

1. **Detection** (~30 seconds): Monitoring detects primary failure
2. **Standby Promotion** (~60 seconds): Standby promoted to primary
3. **DNS Update** (~30 seconds): CNAME updated to new primary
4. **Total downtime**: ~2-3 minutes

### 3.2 Monitor Failover Progress

```bash
# Watch failover status
watch -n 10 'aws rds describe-db-instances \
  --db-instance-identifier xau-postgres \
  --query "DBInstances[0].[DBInstanceStatus,AvailabilityZone]"'

# Wait for available status
aws rds wait db-instance-available \
  --db-instance-identifier xau-postgres
```

---

## 4. Post-Failover Verification

### 4.1 Verify Database Connectivity

```bash
# Test connection from bastion host
psql -h xau-postgres.xxx.ap-southeast-1.rds.amazonaws.com \
  -U dbadmin \
  -d xau_trading \
  -c "SELECT version(), now();"

# Check active connections
psql -h xau-postgres.xxx.ap-southeast-1.rds.amazonaws.com \
  -U dbadmin \
  -d xau_trading \
  -c "SELECT count(*) as active_connections FROM pg_stat_activity;"
```

### 4.2 Verify Application Reconnection

```bash
# Check ECS service health
aws ecs describe-services \
  --cluster xau-gold-trading \
  --services xau-api \
  --query 'services[0].[runningCount,desiredCount,events[0]]'

# Health check endpoint
curl -s https://api.xau.local/health | jq '.services.database'

# Expected: "connected"
```

### 4.3 Verify Data Integrity

```bash
# Check recent transactions
psql -h xau-postgres.xxx.ap-southeast-1.rds.amazonaws.com \
  -U dbadmin \
  -d xau_trading \
  -c "SELECT max(updated_at) as last_update FROM price_history;"

# Should be within last few minutes
```

---

## 5. Manual Failover (If Needed)

If automatic failover doesn't occur:

```bash
# Trigger manual failover (use with caution!)
aws rds reboot-db-instance \
  --db-instance-identifier xau-postgres \
  --force-failover

# Monitor failover
watch -n 5 'aws rds describe-db-instances \
  --db-instance-identifier xau-postgres \
  --query "DBInstances[0].[DBInstanceStatus,AvailabilityZone]"'
```

**⚠️ Warning:** Manual failover causes brief downtime (~2 minutes)

---

## 6. Application Recovery

### 6.1 Restart Application Connections

Most applications should reconnect automatically via connection pooling. If not:

```bash
# Force new deployment to reset connections
aws ecs update-service \
  --cluster xau-gold-trading \
  --service xau-api \
  --force-new-deployment

# Wait for stable
aws ecs wait services-stable \
  --cluster xau-gold-trading \
  --services xau-api
```

### 6.2 Verify Cache Reconnection

```bash
# Check Redis connection
redis-cli -h xau-redis.cache.amazonaws.com PING

# If cache was cleared during incident, warm it
./scripts/warm-cache.sh
```

---

## 7. Communication

### 7.1 Internal Status Updates

```
Channel: #ops-alerts

Initial (Detection):
🔴 INCIDENT: Database Failover Detected
Status: Automatic failover in progress
ETA: 2-3 minutes
Impact: Brief service interruption

Update (In Progress):
🟡 UPDATE: Failover in progress
Primary DB: xau-postgres
New AZ: [Availability Zone]
ETA: 1 minute

Resolved:
🟢 RESOLVED: Database Failover Complete
Duration: XX minutes
Impact: Brief service interruption (~2 min)
Root Cause: [TBD from RDS events]
Action Required: Monitor for stability
```

### 7.2 User Communication (If > 5 min total impact)

```
Channel: #user-updates
Message:
⚠️ Service Update
We experienced a brief database failover. 
All services are now operational.
Any pending operations were safely handled.
```

### 7.3 Status Page Update (If applicable)

Update status page if downtime > 5 minutes:
- Status: Monitoring
- Components: Database
- Description: Brief database failover - resolved

---

## 8. Post-Incident Actions

### 8.1 Immediate (Within 1 hour)

- [ ] Monitor system stability for 1 hour
- [ ] Check for any failed transactions
- [ ] Verify backup standby is re-established
- [ ] Review RDS events for root cause

### 8.2 Short-term (Within 48 hours)

- [ ] Schedule post-mortem meeting
- [ ] Document timeline of events
- [ ] Review application connection retry logic
- [ ] Verify monitoring coverage

### 8.3 Long-term

- [ ] Consider read replicas for read-heavy workloads
- [ ] Review connection pool configuration
- [ ] Test failover procedures in staging

---

## 9. Quick Reference

### RDS Instance Info

```bash
# Get current primary endpoint
aws rds describe-db-instances \
  --db-instance-identifier xau-postgres \
  --query 'DBInstances[0].[Endpoint.Address,AvailabilityZone,SecondaryAvailabilityZone]'

# Check Multi-AZ status
aws rds describe-db-instances \
  --db-instance-identifier xau-postgres \
  --query 'DBInstances[0].MultiAZ'
```

### Connection String

```
Production: postgres://dbadmin:****@xau-postgres.xxx.ap-southeast-1.rds.amazonaws.com:5432/xau_trading
```

---

## 10. Escalation

| Scenario | Action | Contact |
|----------|--------|---------|
| Failover takes > 5 min | Escalate to L2 | Operations Lead |
| Data integrity concerns | Escalate to L3 | Database Admin + Dev Lead |
| Repeated failovers | War room | All leads |
| AWS service issue | AWS Support | Case # needed |
