#!/bin/bash
#
# XAU Gold Trading Analysis - Monitoring Setup Script
#
# Description: Automated setup for CloudWatch monitoring, alarms, and dashboards
# Author: Operations Team (เทอร์โบ)
# Version: 1.0
# Date: 2026-03-24
#
# Usage: ./setup-monitoring.sh [environment]
#   environment: production (default) | staging | development

set -euo pipefail

# ============================================================================
# Configuration
# ============================================================================

ENVIRONMENT="${1:-production}"
PROJECT_NAME="xau-gold-trading"
AWS_REGION="${AWS_REGION:-ap-southeast-1}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# ============================================================================
# Logging Functions
# ============================================================================

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# ============================================================================
# Validation
# ============================================================================

check_prerequisites() {
    log_info "Checking prerequisites..."
    
    # Check AWS CLI
    if ! command -v aws &> /dev/null; then
        log_error "AWS CLI is not installed"
        exit 1
    fi
    
    # Check AWS credentials
    if ! aws sts get-caller-identity &> /dev/null; then
        log_error "AWS credentials not configured"
        exit 1
    fi
    
    # Check Terraform (optional)
    if ! command -v terraform &> /dev/null; then
        log_warn "Terraform not found - dashboard creation will be skipped"
        TERRAFORM_AVAILABLE=false
    else
        TERRAFORM_AVAILABLE=true
    fi
    
    log_info "Prerequisites check passed"
}

# ============================================================================
# SNS Topic Setup
# ============================================================================

setup_sns_topic() {
    log_info "Setting up SNS topic for alerts..."
    
    local topic_name="${PROJECT_NAME}-alerts-${ENVIRONMENT}"
    local topic_arn
    
    # Check if topic exists
    topic_arn=$(aws sns list-topics --region "$AWS_REGION" \
        --query "Topics[?contains(TopicArn, '${topic_name}')].TopicArn | [0]" \
        --output text)
    
    if [ "$topic_arn" == "None" ] || [ -z "$topic_arn" ]; then
        log_info "Creating new SNS topic: $topic_name"
        topic_arn=$(aws sns create-topic --name "$topic_name" --region "$AWS_REGION" \
            --query 'TopicArn' --output text)
        
        # Add tags
        aws sns tag-resource --resource-arn "$topic_arn" --region "$AWS_REGION" \
            --tags Key=Project,Value="$PROJECT_NAME" Key=Environment,Value="$ENVIRONMENT"
    else
        log_info "Using existing SNS topic: $topic_arn"
    fi
    
    echo "$topic_arn" > "/tmp/${PROJECT_NAME}-sns-arn.txt"
    log_info "SNS Topic ARN: $topic_arn"
}

# ============================================================================
# CloudWatch Alarms Setup
# ============================================================================

setup_cloudwatch_alarms() {
    log_info "Setting up CloudWatch alarms..."
    
    local sns_arn
    sns_arn=$(cat "/tmp/${PROJECT_NAME}-sns-arn.txt")
    
    # Get resource ARNs (these would be parameterized in production)
    local ecs_cluster="${PROJECT_NAME}"
    local ecs_service="${PROJECT_NAME}-api"
    local rds_instance="${PROJECT_NAME}-postgres"
    local alb_suffix="app/${PROJECT_NAME}-alb/1234567890"
    
    # Create alarms using AWS CLI (simplified version)
    # In production, use Terraform for better management
    
    # P1: Site Down - 5xx Error Rate
    aws cloudwatch put-metric-alarm \
        --alarm-name "${PROJECT_NAME}-alb-5xx-error-rate-critical" \
        --alarm-description "Critical: ALB 5xx error rate > 10%" \
        --metric-name HTTPCode_Target_5XX_Count \
        --namespace AWS/ApplicationELB \
        --statistic Sum \
        --period 60 \
        --evaluation-periods 2 \
        --threshold 10 \
        --comparison-operator GreaterThanThreshold \
        --dimensions Name=LoadBalancer,Value="$alb_suffix" \
        --alarm-actions "$sns_arn" \
        --region "$AWS_REGION" 2>/dev/null || log_warn "Alarm alb-5xx-error-rate may already exist"
    
    # P1: ECS Service Down
    aws cloudwatch put-metric-alarm \
        --alarm-name "${PROJECT_NAME}-ecs-service-down-critical" \
        --alarm-description "Critical: ECS service has 0 running tasks" \
        --metric-name RunningTaskCount \
        --namespace AWS/ECS \
        --statistic Average \
        --period 60 \
        --evaluation-periods 2 \
        --threshold 1 \
        --comparison-operator LessThanThreshold \
        --dimensions Name=ClusterName,Value="$ecs_cluster" Name=ServiceName,Value="$ecs_service" \
        --alarm-actions "$sns_arn" \
        --region "$AWS_REGION" 2>/dev/null || log_warn "Alarm ecs-service-down may already exist"
    
    # P2: API High Latency
    aws cloudwatch put-metric-alarm \
        --alarm-name "${PROJECT_NAME}-api-latency-p95-high" \
        --alarm-description "High: API p95 latency > 3 seconds" \
        --metric-name TargetResponseTime \
        --namespace AWS/ApplicationELB \
        --extended-statistic p95 \
        --period 60 \
        --evaluation-periods 5 \
        --threshold 3 \
        --comparison-operator GreaterThanThreshold \
        --dimensions Name=LoadBalancer,Value="$alb_suffix" \
        --alarm-actions "$sns_arn" \
        --region "$AWS_REGION" 2>/dev/null || log_warn "Alarm api-latency may already exist"
    
    log_info "CloudWatch alarms created successfully"
}

# ============================================================================
# CloudWatch Dashboards Setup
# ============================================================================

setup_cloudwatch_dashboards() {
    log_info "Setting up CloudWatch dashboards..."
    
    local dashboard_file="${SCRIPT_DIR}/dashboards/cloudwatch-dashboards.json"
    
    if [ ! -f "$dashboard_file" ]; then
        log_warn "Dashboard JSON file not found: $dashboard_file"
        return
    fi
    
    # Create Executive Dashboard
    local executive_dashboard
    executive_dashboard=$(jq -c '.dashboards.executive' "$dashboard_file")
    
    aws cloudwatch put-dashboard \
        --dashboard-name "${PROJECT_NAME}-executive-overview" \
        --dashboard-body "$executive_dashboard" \
        --region "$AWS_REGION" 2>/dev/null || log_warn "Dashboard may already exist"
    
    # Create Operations Dashboard
    local operations_dashboard
    operations_dashboard=$(jq -c '.dashboards.operations' "$dashboard_file")
    
    aws cloudwatch put-dashboard \
        --dashboard-name "${PROJECT_NAME}-operations-technical" \
        --region "$AWS_REGION" 2>/dev/null || log_warn "Dashboard may already exist"
    
    log_info "CloudWatch dashboards created successfully"
}

# ============================================================================
# Log Groups Setup
# ============================================================================

setup_log_groups() {
    log_info "Setting up CloudWatch Log Groups..."
    
    local log_groups=(
        "/aws/ecs/${PROJECT_NAME}-api"
        "/aws/ecs/${PROJECT_NAME}-data-ingestion"
        "/aws/ecs/${PROJECT_NAME}-websocket"
        "/aws/ecs/${PROJECT_NAME}-ai-worker"
        "/aws/lambda/${PROJECT_NAME}-functions"
    )
    
    for log_group in "${log_groups[@]}"; do
        aws logs create-log-group --log-group-name "$log_group" --region "$AWS_REGION" 2>/dev/null || true
        
        # Set retention to 30 days
        aws logs put-retention-policy \
            --log-group-name "$log_group" \
            --retention-in-days 30 \
            --region "$AWS_REGION" 2>/dev/null || true
        
        log_info "Log group configured: $log_group"
    done
}

# ============================================================================
# Metric Filters Setup
# ============================================================================

setup_metric_filters() {
    log_info "Setting up CloudWatch Metric Filters..."
    
    local api_log_group="/aws/ecs/${PROJECT_NAME}-api"
    
    # Error count metric filter
    aws logs put-metric-filter \
        --log-group-name "$api_log_group" \
        --filter-name "ErrorCount" \
        --filter-pattern "[date, time, env, level=ERROR, ...]" \
        --metric-transformations \
            metricName=ErrorCount,metricNamespace="${PROJECT_NAME}/Application",metricValue=1 \
        --region "$AWS_REGION" 2>/dev/null || log_warn "Metric filter may already exist"
    
    # Gold price update metric filter
    aws logs put-metric-filter \
        --log-group-name "$api_log_group" \
        --filter-name "GoldPriceUpdate" \
        --filter-pattern "{ $.event = \"price_update\" }" \
        --metric-transformations \
            metricName=GoldPriceUpdatesPerMinute,metricNamespace="${PROJECT_NAME}/Application",metricValue=1 \
        --region "$AWS_REGION" 2>/dev/null || log_warn "Metric filter may already exist"
    
    log_info "Metric filters created successfully"
}

# ============================================================================
# Terraform Deployment (Optional)
# ============================================================================

deploy_terraform() {
    if [ "$TERRAFORM_AVAILABLE" != true ]; then
        log_warn "Skipping Terraform deployment (not available)"
        return
    fi
    
    log_info "Deploying with Terraform..."
    
    local tf_dir="${SCRIPT_DIR}/terraform"
    
    if [ ! -d "$tf_dir" ]; then
        log_warn "Terraform directory not found: $tf_dir"
        return
    fi
    
    cd "$tf_dir"
    
    # Initialize Terraform
    terraform init
    
    # Plan
    terraform plan -out=tfplan -var="environment=${ENVIRONMENT}"
    
    # Apply (requires confirmation)
    log_warn "Review the Terraform plan above"
    read -p "Do you want to apply the changes? (yes/no): " confirm
    
    if [ "$confirm" == "yes" ]; then
        terraform apply tfplan
        log_info "Terraform deployment completed"
    else
        log_info "Terraform deployment skipped"
    fi
    
    cd - > /dev/null
}

# ============================================================================
# Main Execution
# ============================================================================

main() {
    echo "=========================================="
    echo "XAU Monitoring Setup"
    echo "Environment: $ENVIRONMENT"
    echo "Region: $AWS_REGION"
    echo "=========================================="
    echo
    
    check_prerequisites
    setup_sns_topic
    setup_cloudwatch_alarms
    setup_cloudwatch_dashboards
    setup_log_groups
    setup_metric_filters
    
    # Optional Terraform deployment
    read -p "Deploy with Terraform? (yes/no): " use_terraform
    if [ "$use_terraform" == "yes" ]; then
        deploy_terraform
    fi
    
    echo
    echo "=========================================="
    log_info "Monitoring setup completed!"
    echo
    echo "Next steps:"
    echo "1. Subscribe to SNS topic for alerts"
    echo "2. Verify dashboard access in CloudWatch Console"
    echo "3. Test alarms manually"
    echo "4. Review runbooks in: ${SCRIPT_DIR}/runbooks/"
    echo "=========================================="
}

# Handle script interruption
trap 'log_error "Script interrupted"; exit 1' INT TERM

# Run main function
main "$@"
