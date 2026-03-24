#!/bin/bash
#
# XAU Gold Trading Analysis - Operations Health Check Integration
#
# Description: Integration script that coordinates with QA/QC health checks
#              and adds Operations-specific monitoring validation
# Author: Operations Team (เทอร์โบ)
# Version: 1.0
# Date: 2026-03-24
#
# Usage: ./health-check-ops.sh [options]
#   --quick           Run quick health check (5 min)
#   --comprehensive   Run comprehensive health check (30 min)
#   --monitoring      Validate monitoring stack only
#   --dashboard       Verify dashboard accessibility

set -euo pipefail

# ============================================================================
# Configuration
# ============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/../../.." && pwd)"
QA_QC_SCRIPT="${PROJECT_ROOT}/scripts/qa-qc/health-check.sh"

PROJECT_NAME="xau-gold-trading"
AWS_REGION="${AWS_REGION:-ap-southeast-1}"
API_URL="${API_URL:-https://api.xau.local}"
FRONTEND_URL="${FRONTEND_URL:-https://xau.local}"

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Counters
TESTS_PASSED=0
TESTS_FAILED=0
WARNINGS=0

# ============================================================================
# Helper Functions
# ============================================================================

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_pass() {
    echo -e "${GREEN}[PASS]${NC} $1"
    ((TESTS_PASSED++))
}

log_fail() {
    echo -e "${RED}[FAIL]${NC} $1"
    ((TESTS_FAILED++))
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
    ((WARNINGS++))
}

# ============================================================================
# Infrastructure Health Checks
# ============================================================================

check_aws_resources() {
    log_info "Checking AWS Resource Status..."
    
    # Check ECS Cluster
    if aws ecs describe-clusters --clusters "$PROJECT_NAME" --region "$AWS_REGION" --query 'clusters[0].status' --output text 2>/dev/null | grep -q "ACTIVE"; then
        log_pass "ECS Cluster is ACTIVE"
    else
        log_fail "ECS Cluster not found or not ACTIVE"
    fi
    
    # Check RDS Instance
    local rds_status
    rds_status=$(aws rds describe-db-instances --db-instance-identifier "${PROJECT_NAME}-postgres" --region "$AWS_REGION" --query 'DBInstances[0].DBInstanceStatus' --output text 2>/dev/null || echo "unknown")
    
    if [ "$rds_status" == "available" ]; then
        log_pass "RDS Instance is available"
    else
        log_fail "RDS Instance status: $rds_status"
    fi
    
    # Check ElastiCache
    if aws elasticache describe-cache-clusters --cache-cluster-id "${PROJECT_NAME}-redis" --region "$AWS_REGION" --query 'CacheClusters[0].CacheClusterStatus' --output text 2>/dev/null | grep -q "available"; then
        log_pass "ElastiCache cluster is available"
    else
        log_warn "ElastiCache cluster status check failed (may not exist yet)"
    fi
}

# ============================================================================
# Monitoring Stack Validation
# ============================================================================

check_monitoring_stack() {
    log_info "Validating Monitoring Stack..."
    
    # Check CloudWatch Alarms
    local alarms
    alarms=$(aws cloudwatch describe-alarms --alarm-name-prefix "$PROJECT_NAME" --region "$AWS_REGION" --query 'MetricAlarms[*].AlarmName' --output text 2>/dev/null || echo "")
    
    if [ -n "$alarms" ]; then
        local alarm_count
        alarm_count=$(echo "$alarms" | wc -w)
        log_pass "Found $alarm_count CloudWatch alarms configured"
    else
        log_warn "No CloudWatch alarms found (may need to run setup)"
    fi
    
    # Check CloudWatch Dashboards
    local dashboards
    dashboards=$(aws cloudwatch list-dashboards --dashboard-name-prefix "$PROJECT_NAME" --region "$AWS_REGION" --query 'DashboardEntries[*].DashboardName' --output text 2>/dev/null || echo "")
    
    if [ -n "$dashboards" ]; then
        local dashboard_count
        dashboard_count=$(echo "$dashboards" | wc -w)
        log_pass "Found $dashboard_count CloudWatch dashboards configured"
        
        # List dashboards
        for dashboard in $dashboards; do
            log_info "  - $dashboard"
        done
    else
        log_warn "No CloudWatch dashboards found (may need to run setup)"
    fi
    
    # Check Log Groups
    local log_groups
    log_groups=$(aws logs describe-log-groups --log-group-name-prefix "/aws/ecs/${PROJECT_NAME}" --region "$AWS_REGION" --query 'logGroups[*].logGroupName' --output text 2>/dev/null || echo "")
    
    if [ -n "$log_groups" ]; then
        local log_group_count
        log_group_count=$(echo "$log_groups" | wc -w)
        log_pass "Found $log_group_count CloudWatch log groups"
    else
        log_warn "No CloudWatch log groups found"
    fi
    
    # Check SNS Topic
    local sns_topics
    sns_topics=$(aws sns list-topics --region "$AWS_REGION" --query "Topics[?contains(TopicArn, '${PROJECT_NAME}')].TopicArn" --output text 2>/dev/null || echo "")
    
    if [ -n "$sns_topics" ]; then
        log_pass "SNS topic configured for alerts"
    else
        log_warn "No SNS topic found for alerts"
    fi
}

# ============================================================================
# Performance Metrics Validation
# ============================================================================

check_performance_metrics() {
    log_info "Checking Performance Metrics (Last 1 Hour)..."
    
    local start_time end_time
    end_time=$(date -u +%Y-%m-%dT%H:%M:%S)
    start_time=$(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%S)
    
    # Check API Latency
    local latency_p95
    latency_p95=$(aws cloudwatch get-metric-statistics \
        --namespace AWS/ApplicationELB \
        --metric-name TargetResponseTime \
        --dimensions Name=LoadBalancer,Value="app/${PROJECT_NAME}-alb/1234567890" \
        --start-time "$start_time" \
        --end-time "$end_time" \
        --period 3600 \
        --extended-statistics p95 \
        --region "$AWS_REGION" \
        --query 'Datapoints[0].ExtendedStatistics.p95' \
        --output text 2>/dev/null || echo "N/A")
    
    if [ "$latency_p95" != "N/A" ] && [ "$latency_p95" != "None" ]; then
        local latency_ms
        latency_ms=$(echo "$latency_p95 * 1000" | bc -l 2>/dev/null || echo "$latency_p95")
        log_info "API p95 Latency: ${latency_ms}ms"
        
        # Check against SLA
        if (( $(echo "$latency_p95 < 3" | bc -l 2>/dev/null || echo "1") )); then
            log_pass "API p95 latency within SLA (< 3s)"
        else
            log_warn "API p95 latency above target: ${latency_p95}s"
        fi
    else
        log_warn "No latency data available (may need traffic)"
    fi
    
    # Check Error Rate
    local error_count total_requests error_rate
    error_count=$(aws cloudwatch get-metric-statistics \
        --namespace AWS/ApplicationELB \
        --metric-name HTTPCode_Target_5XX_Count \
        --dimensions Name=LoadBalancer,Value="app/${PROJECT_NAME}-alb/1234567890" \
        --start-time "$start_time" \
        --end-time "$end_time" \
        --period 3600 \
        --statistics Sum \
        --region "$AWS_REGION" \
        --query 'Datapoints[0].Sum' \
        --output text 2>/dev/null || echo "0")
    
    total_requests=$(aws cloudwatch get-metric-statistics \
        --namespace AWS/ApplicationELB \
        --metric-name RequestCount \
        --dimensions Name=LoadBalancer,Value="app/${PROJECT_NAME}-alb/1234567890" \
        --start-time "$start_time" \
        --end-time "$end_time" \
        --period 3600 \
        --statistics Sum \
        --region "$AWS_REGION" \
        --query 'Datapoints[0].Sum' \
        --output text 2>/dev/null || echo "0")
    
    if [ "$total_requests" != "0" ] && [ "$total_requests" != "None" ]; then
        error_rate=$(echo "scale=4; ($error_count / $total_requests) * 100" | bc 2>/dev/null || echo "0")
        log_info "Error Rate: ${error_rate}%"
        
        if (( $(echo "$error_rate < 1" | bc -l 2>/dev/null || echo "0") )); then
            log_pass "Error rate within SLA (< 1%)"
        else
            log_warn "Error rate above target: ${error_rate}%"
        fi
    else
        log_warn "No request data available"
    fi
}

# ============================================================================
# Dashboard Accessibility Check
# ============================================================================

check_dashboard_access() {
    log_info "Verifying Dashboard Accessibility..."
    
    local dashboard_names
    dashboard_names=$(aws cloudwatch list-dashboards --dashboard-name-prefix "$PROJECT_NAME" --region "$AWS_REGION" --query 'DashboardEntries[*].DashboardName' --output text 2>/dev/null || echo "")
    
    if [ -n "$dashboard_names" ]; then
        for dashboard in $dashboard_names; do
            local dashboard_body
            dashboard_body=$(aws cloudwatch get-dashboard --dashboard-name "$dashboard" --region "$AWS_REGION" --query 'DashboardBody' --output text 2>/dev/null || echo "")
            
            if [ -n "$dashboard_body" ] && [ "$dashboard_body" != "None" ]; then
                log_pass "Dashboard accessible: $dashboard"
            else
                log_fail "Dashboard not accessible: $dashboard"
            fi
        done
        
        # Console URL
        log_info "CloudWatch Console URL:"
        log_info "  https://${AWS_REGION}.console.aws.amazon.com/cloudwatch/home?region=${AWS_REGION}#dashboards:"
    else
        log_warn "No dashboards to verify"
    fi
}

# ============================================================================
# Integration with QA/QC Health Check
# ============================================================================

run_qaqc_health_check() {
    log_info "Running QA/QC Health Check Integration..."
    
    if [ -f "$QA_QC_SCRIPT" ]; then
        log_info "Executing QA/QC health check script..."
        bash "$QA_QC_SCRIPT" --quick || log_warn "QA/QC health check returned non-zero"
    else
        log_warn "QA/QC health check script not found: $QA_QC_SCRIPT"
    fi
}

# ============================================================================
# Report Generation
# ============================================================================

generate_report() {
    echo
    echo "=========================================="
    echo "Operations Health Check Report"
    echo "=========================================="
    echo "Project: $PROJECT_NAME"
    echo "Environment: ${ENVIRONMENT:-production}"
    echo "Region: $AWS_REGION"
    echo "Timestamp: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
    echo "------------------------------------------"
    echo "Tests Passed: $TESTS_PASSED"
    echo "Tests Failed: $TESTS_FAILED"
    echo "Warnings: $WARNINGS"
    echo "=========================================="
    
    if [ $TESTS_FAILED -eq 0 ]; then
        echo -e "${GREEN}Overall Status: HEALTHY${NC}"
        return 0
    else
        echo -e "${RED}Overall Status: ISSUES DETECTED${NC}"
        return 1
    fi
}

# ============================================================================
# Main Execution
# ============================================================================

main() {
    local mode="${1:---quick}"
    
    echo "=========================================="
    echo "XAU Operations Health Check"
    echo "Mode: $mode"
    echo "=========================================="
    echo
    
    case "$mode" in
        --quick)
            check_aws_resources
            check_monitoring_stack
            ;;
        --comprehensive)
            check_aws_resources
            check_monitoring_stack
            check_performance_metrics
            check_dashboard_access
            run_qaqc_health_check
            ;;
        --monitoring)
            check_monitoring_stack
            ;;
        --dashboard)
            check_dashboard_access
            ;;
        *)
            echo "Usage: $0 [--quick|--comprehensive|--monitoring|--dashboard]"
            exit 1
            ;;
    esac
    
    generate_report
}

# Run main
main "$@"
