# XAU Gold Trading Analysis - CloudWatch Alarms Terraform Configuration
# 
# Description: Terraform configuration for CloudWatch alarms and monitoring
# Author: Operations Team (เทอร์โบ)
# Version: 1.0
# Date: 2026-03-24

# ============================================================================
# Variables
# ============================================================================

variable "project_name" {
  description = "Project name for resource naming"
  default     = "xau-gold-trading"
}

variable "environment" {
  description = "Environment (production, staging, development)"
  default     = "production"
}

variable "sns_topic_arn" {
  description = "SNS Topic ARN for alarm notifications"
  type        = string
}

variable "ecs_cluster_name" {
  description = "ECS Cluster name"
  type        = string
}

variable "ecs_service_name" {
  description = "ECS Service name"
  type        = string
}

variable "rds_instance_id" {
  description = "RDS Instance ID"
  type        = string
}

variable "alb_arn_suffix" {
  description = "ALB ARN Suffix for target group metrics"
  type        = string
}

variable "target_group_arn_suffix" {
  description = "Target Group ARN Suffix"
  type        = string
}

# ============================================================================
# Local Values
# ============================================================================

locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
    Team        = "operations"
  }
}

# ============================================================================
# P1 (Critical) Alarms - Immediate Response Required
# ============================================================================

# ALB 5xx Error Rate > 10% - Site Down
resource "aws_cloudwatch_metric_alarm" "alb_5xx_error_rate" {
  alarm_name          = "${var.project_name}-alb-5xx-error-rate-critical"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  threshold           = 10
  alarm_description   = "Critical: ALB 5xx error rate > 10% for 2 minutes - Site may be down"
  alarm_actions       = [var.sns_topic_arn]
  ok_actions          = [var.sns_topic_arn]

  metric_query {
    id          = "error_rate"
    expression  = "(errors / total) * 100"
    label       = "5xx Error Rate (%)"
    return_data = true
  }

  metric_query {
    id = "errors"
    metric {
      metric_name = "HTTPCode_Target_5XX_Count"
      namespace   = "AWS/ApplicationELB"
      period      = 60
      stat        = "Sum"
      dimensions = {
        LoadBalancer = var.alb_arn_suffix
      }
    }
  }

  metric_query {
    id = "total"
    metric {
      metric_name = "RequestCount"
      namespace   = "AWS/ApplicationELB"
      period      = 60
      stat        = "Sum"
      dimensions = {
        LoadBalancer = var.alb_arn_suffix
      }
    }
  }

  tags = local.common_tags
}

# ECS Service Down - Zero Running Tasks
resource "aws_cloudwatch_metric_alarm" "ecs_service_down" {
  alarm_name          = "${var.project_name}-ecs-service-down-critical"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "RunningTaskCount"
  namespace           = "AWS/ECS"
  period              = 60
  statistic           = "Average"
  threshold           = 1
  alarm_description   = "Critical: ECS service has 0 running tasks - Service is down"
  alarm_actions       = [var.sns_topic_arn]
  ok_actions          = [var.sns_topic_arn]

  dimensions = {
    ClusterName = var.ecs_cluster_name
    ServiceName = var.ecs_service_name
  }

  tags = local.common_tags
}

# Database Connection Failure
resource "aws_cloudwatch_metric_alarm" "rds_connection_failure" {
  alarm_name          = "${var.project_name}-rds-connection-failure-critical"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "DatabaseConnections"
  namespace           = "AWS/RDS"
  period              = 60
  statistic           = "Average"
  threshold           = 1
  alarm_description   = "Critical: RDS has no connections - Database may be down"
  alarm_actions       = [var.sns_topic_arn]
  ok_actions          = [var.sns_topic_arn]

  dimensions = {
    DBInstanceIdentifier = var.rds_instance_id
  }

  tags = local.common_tags
}

# ============================================================================
# P2 (High) Alarms - Response within 1 Hour
# ============================================================================

# API High Latency - p95 > 3 seconds
resource "aws_cloudwatch_metric_alarm" "api_high_latency" {
  alarm_name          = "${var.project_name}-api-latency-p95-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 5
  metric_name         = "TargetResponseTime"
  namespace           = "AWS/ApplicationELB"
  period              = 60
  extended_statistic  = "p95"
  threshold           = 3
  alarm_description   = "High: API p95 latency > 3 seconds for 5 minutes"
  alarm_actions       = [var.sns_topic_arn]
  ok_actions          = [var.sns_topic_arn]

  dimensions = {
    LoadBalancer = var.alb_arn_suffix
  }

  tags = local.common_tags
}

# High Error Rate - > 5%
resource "aws_cloudwatch_metric_alarm" "high_error_rate" {
  alarm_name          = "${var.project_name}-error-rate-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 5
  threshold           = 5
  alarm_description   = "High: Error rate > 5% for 5 minutes"
  alarm_actions       = [var.sns_topic_arn]
  ok_actions          = [var.sns_topic_arn]

  metric_query {
    id          = "error_rate"
    expression  = "(errors / total) * 100"
    label       = "Error Rate (%)"
    return_data = true
  }

  metric_query {
    id = "errors"
    metric {
      metric_name = "HTTPCode_Target_4XX_Count"
      namespace   = "AWS/ApplicationELB"
      period      = 60
      stat        = "Sum"
      dimensions = {
        LoadBalancer = var.alb_arn_suffix
      }
    }
  }

  metric_query {
    id = "total"
    metric {
      metric_name = "RequestCount"
      namespace   = "AWS/ApplicationELB"
      period      = 60
      stat        = "Sum"
      dimensions = {
        LoadBalancer = var.alb_arn_suffix
      }
    }
  }

  tags = local.common_tags
}

# ECS High CPU Utilization
resource "aws_cloudwatch_metric_alarm" "ecs_high_cpu" {
  alarm_name          = "${var.project_name}-ecs-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 5
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = 60
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "High: ECS CPU utilization > 80% for 5 minutes"
  alarm_actions       = [var.sns_topic_arn]
  ok_actions          = [var.sns_topic_arn]

  dimensions = {
    ClusterName = var.ecs_cluster_name
    ServiceName = var.ecs_service_name
  }

  tags = local.common_tags
}

# ECS High Memory Utilization
resource "aws_cloudwatch_metric_alarm" "ecs_high_memory" {
  alarm_name          = "${var.project_name}-ecs-memory-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 5
  metric_name         = "MemoryUtilization"
  namespace           = "AWS/ECS"
  period              = 60
  statistic           = "Average"
  threshold           = 85
  alarm_description   = "High: ECS Memory utilization > 85% for 5 minutes"
  alarm_actions       = [var.sns_topic_arn]
  ok_actions          = [var.sns_topic_arn]

  dimensions = {
    ClusterName = var.ecs_cluster_name
    ServiceName = var.ecs_service_name
  }

  tags = local.common_tags
}

# RDS High CPU Utilization
resource "aws_cloudwatch_metric_alarm" "rds_high_cpu" {
  alarm_name          = "${var.project_name}-rds-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 5
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = 60
  statistic           = "Average"
  threshold           = 70
  alarm_description   = "High: RDS CPU utilization > 70% for 5 minutes"
  alarm_actions       = [var.sns_topic_arn]
  ok_actions          = [var.sns_topic_arn]

  dimensions = {
    DBInstanceIdentifier = var.rds_instance_id
  }

  tags = local.common_tags
}

# ============================================================================
# P3 (Medium) Alarms - Response within 4 Hours
# ============================================================================

# ECS CPU Warning
resource "aws_cloudwatch_metric_alarm" "ecs_cpu_warning" {
  alarm_name          = "${var.project_name}-ecs-cpu-warning"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 10
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = 60
  statistic           = "Average"
  threshold           = 70
  alarm_description   = "Warning: ECS CPU utilization > 70% for 10 minutes"
  alarm_actions       = [var.sns_topic_arn]
  ok_actions          = [var.sns_topic_arn]

  dimensions = {
    ClusterName = var.ecs_cluster_name
    ServiceName = var.ecs_service_name
  }

  tags = local.common_tags
}

# RDS Storage Space Warning
resource "aws_cloudwatch_metric_alarm" "rds_storage_warning" {
  alarm_name          = "${var.project_name}-rds-storage-warning"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 3
  metric_name         = "FreeStorageSpace"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = 5368709120  # 5GB in bytes
  alarm_description   = "Warning: RDS free storage < 5GB - Consider scaling"
  alarm_actions       = [var.sns_topic_arn]
  ok_actions          = [var.sns_topic_arn]

  dimensions = {
    DBInstanceIdentifier = var.rds_instance_id
  }

  tags = local.common_tags
}

# ============================================================================
# Custom Application Metrics (Require Application Instrumentation)
# ============================================================================

# Gold Price Data Pipeline - No Updates
resource "aws_cloudwatch_metric_alarm" "gold_price_stale" {
  alarm_name          = "${var.project_name}-gold-price-stale-critical"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 3
  metric_name         = "GoldPriceUpdatesPerMinute"
  namespace           = "XAU/Application"
  period              = 60
  statistic           = "Sum"
  threshold           = 1
  treat_missing_data  = "breaching"
  alarm_description   = "Critical: No gold price updates for 3 minutes - Data pipeline failure"
  alarm_actions       = [var.sns_topic_arn]
  ok_actions          = [var.sns_topic_arn]

  tags = local.common_tags
}

# AI Prediction Service - High Latency
resource "aws_cloudwatch_metric_alarm" "ai_prediction_latency" {
  alarm_name          = "${var.project_name}-ai-prediction-latency-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 5
  metric_name         = "AIPredictionLatency"
  namespace           = "XAU/Application"
  period              = 60
  extended_statistic  = "p95"
  threshold           = 2000  # 2 seconds
  alarm_description   = "High: AI prediction p95 latency > 2 seconds"
  alarm_actions       = [var.sns_topic_arn]
  ok_actions          = [var.sns_topic_arn]

  tags = local.common_tags
}

# ============================================================================
# Outputs
# ============================================================================

output "alarm_arns" {
  description = "List of created alarm ARNs"
  value = [
    aws_cloudwatch_metric_alarm.alb_5xx_error_rate.arn,
    aws_cloudwatch_metric_alarm.ecs_service_down.arn,
    aws_cloudwatch_metric_alarm.rds_connection_failure.arn,
    aws_cloudwatch_metric_alarm.api_high_latency.arn,
    aws_cloudwatch_metric_alarm.high_error_rate.arn,
    aws_cloudwatch_metric_alarm.ecs_high_cpu.arn,
    aws_cloudwatch_metric_alarm.ecs_high_memory.arn,
    aws_cloudwatch_metric_alarm.rds_high_cpu.arn,
    aws_cloudwatch_metric_alarm.gold_price_stale.arn,
    aws_cloudwatch_metric_alarm.ai_prediction_latency.arn,
  ]
}
