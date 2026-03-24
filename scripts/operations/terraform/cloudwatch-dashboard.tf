# XAU Gold Trading Analysis - CloudWatch Dashboard Terraform Configuration
#
# Description: Terraform configuration for CloudWatch Dashboards
# Author: Operations Team (เทอร์โบ)
# Version: 1.0
# Date: 2026-03-24

# ============================================================================
# Executive Dashboard - High Level Overview
# ============================================================================

resource "aws_cloudwatch_dashboard" "executive" {
  dashboard_name = "${var.project_name}-executive-overview"

  dashboard_body = jsonencode({
    widgets = [
      # System Status Header
      {
        type   = "text"
        x      = 0
        y      = 0
        width  = 24
        height = 1
        properties = {
          markdown = "# XAU Trading Platform - Executive Dashboard"
        }
      },
      # System Health Status
      {
        type   = "metric"
        x      = 0
        y      = 1
        width  = 6
        height = 3
        properties = {
          title  = "System Status"
          region = "ap-southeast-1"
          metrics = [
            ["AWS/ECS", "ServiceStatus", "ClusterName", var.ecs_cluster_name, "ServiceName", var.ecs_service_name, { color = "#2ca02c", label = "ECS Service" }],
            ["AWS/RDS", "Status", "DBInstanceIdentifier", var.rds_instance_id, { color = "#2ca02c", label = "Database" }],
            ["AWS/ApplicationELB", "ActiveConnectionCount", "LoadBalancer", var.alb_arn_suffix, { color = "#2ca02c", label = "ALB" }]
          ]
          annotations = {
            horizontal = [
              { value = 1, label = "Healthy", color = "#2ca02c" }
            ]
          }
        }
      },
      # Concurrent Users
      {
        type   = "metric"
        x      = 6
        y      = 1
        width  = 6
        height = 3
        properties = {
          title  = "Concurrent Users"
          region = "ap-southeast-1"
          metrics = [
            ["XAU/Application", "ConcurrentUsers", { color = "#1f77b4", label = "Users" }]
          ]
          annotations = {
            horizontal = [
              { value = 500, label = "Target", color = "#ff7f0e" },
              { value = 1000, label = "Scale Threshold", color = "#d62728" }
            ]
          }
        }
      },
      # API Response Time (p95)
      {
        type   = "metric"
        x      = 12
        y      = 1
        width  = 6
        height = 3
        properties = {
          title  = "API Response Time (p95)"
          region = "ap-southeast-1"
          metrics = [
            ["AWS/ApplicationELB", "TargetResponseTime", "LoadBalancer", var.alb_arn_suffix, { color = "#1f77b4", stat = "p95", label = "p95 Latency" }]
          ]
          annotations = {
            horizontal = [
              { value = 1, label = "Target", color = "#2ca02c" },
              { value = 3, label = "Alert Threshold", color = "#d62728" }
            ]
          }
          yAxis = {
            left = {
              min = 0
              max = 5
            }
          }
        }
      },
      # Error Rate
      {
        type   = "metric"
        x      = 18
        y      = 1
        width  = 6
        height = 3
        properties = {
          title  = "Error Rate (%)"
          region = "ap-southeast-1"
          metrics = [
            [{ expression = "(m1 / m2) * 100", label = "Error Rate %", id = "e1", color = "#d62728" }],
            ["AWS/ApplicationELB", "HTTPCode_Target_5XX_Count", "LoadBalancer", var.alb_arn_suffix, { id = "m1", visible = false }],
            [".", "RequestCount", ".", ".", { id = "m2", visible = false }]
          ]
          annotations = {
            horizontal = [
              { value = 1, label = "Target", color = "#2ca02c" },
              { value = 5, label = "Warning", color = "#ff7f0e" }
            ]
          }
        }
      },
      # Gold Price Update Lag
      {
        type   = "metric"
        x      = 0
        y      = 4
        width  = 8
        height = 3
        properties = {
          title  = "Gold Price Update Lag"
          region = "ap-southeast-1"
          metrics = [
            ["XAU/Application", "PriceUpdateLag", { color = "#ff7f0e", label = "Lag (seconds)", stat = "Average" }]
          ]
          annotations = {
            horizontal = [
              { value = 5, label = "Target", color = "#2ca02c" },
              { value = 15, label = "Warning", color = "#d62728" }
            ]
          }
        }
      },
      # AI Prediction Latency
      {
        type   = "metric"
        x      = 8
        y      = 4
        width  = 8
        height = 3
        properties = {
          title  = "AI Prediction Latency"
          region = "ap-southeast-1"
          metrics = [
            ["XAU/Application", "AIPredictionLatency", { color = "#9467bd", stat = "p95", label = "p95 Latency" }],
            ["...", { color = "#9467bd", stat = "p50", label = "p50 Latency" }]
          ]
          annotations = {
            horizontal = [
              { value = 2000, label = "Target (2s)", color = "#2ca02c" }
            ]
          }
        }
      },
      # API Uptime (24h)
      {
        type   = "metric"
        x      = 16
        y      = 4
        width  = 8
        height = 3
        properties = {
          title  = "API Uptime (24h)"
          region = "ap-southeast-1"
          metrics = [
            [{ expression = "100 - ((m1 / 86400) * 100)", label = "Uptime %", id = "e1", color = "#2ca02c" }],
            ["AWS/ApplicationELB", "HTTPCode_Target_5XX_Count", "LoadBalancer", var.alb_arn_suffix, { id = "m1", visible = false, stat = "Sum", period = 86400 }]
          ]
          annotations = {
            horizontal = [
              { value = 99.9, label = "SLA", color = "#2ca02c" },
              { value = 99.0, label = "Minimum", color = "#d62728" }
            ]
          }
        }
      }
    ]
  })
}

# ============================================================================
# Operations Dashboard - Technical Metrics
# ============================================================================

resource "aws_cloudwatch_dashboard" "operations" {
  dashboard_name = "${var.project_name}-operations-technical"

  dashboard_body = jsonencode({
    widgets = [
      # Header
      {
        type   = "text"
        x      = 0
        y      = 0
        width  = 24
        height = 1
        properties = {
          markdown = "# XAU Operations Dashboard - Infrastructure Metrics"
        }
      },
      # ECS CPU Utilization
      {
        type   = "metric"
        x      = 0
        y      = 1
        width  = 8
        height = 6
        properties = {
          title  = "ECS CPU Utilization (%)"
          region = "ap-southeast-1"
          metrics = [
            ["AWS/ECS", "CPUUtilization", "ClusterName", var.ecs_cluster_name, "ServiceName", var.ecs_service_name, { color = "#1f77b4" }]
          ]
          annotations = {
            horizontal = [
              { value = 70, label = "Warning", color = "#ff7f0e" },
              { value = 80, label = "Critical", color = "#d62728" }
            ]
          }
          yAxis = {
            left = {
              min = 0
              max = 100
            }
          }
        }
      },
      # ECS Memory Utilization
      {
        type   = "metric"
        x      = 8
        y      = 1
        width  = 8
        height = 6
        properties = {
          title  = "ECS Memory Utilization (%)"
          region = "ap-southeast-1"
          metrics = [
            ["AWS/ECS", "MemoryUtilization", "ClusterName", var.ecs_cluster_name, "ServiceName", var.ecs_service_name, { color = "#ff7f0e" }]
          ]
          annotations = {
            horizontal = [
              { value = 85, label = "Critical", color = "#d62728" }
            ]
          }
          yAxis = {
            left = {
              min = 0
              max = 100
            }
          }
        }
      },
      # ECS Running Tasks
      {
        type   = "metric"
        x      = 16
        y      = 1
        width  = 8
        height = 6
        properties = {
          title  = "ECS Running Tasks"
          region = "ap-southeast-1"
          metrics = [
            ["AWS/ECS", "RunningTaskCount", "ClusterName", var.ecs_cluster_name, "ServiceName", var.ecs_service_name, { color = "#2ca02c" }]
          ]
          annotations = {
            horizontal = [
              { value = 2, label = "Minimum", color = "#d62728" }
            ]
          }
        }
      },
      # RDS CPU Utilization
      {
        type   = "metric"
        x      = 0
        y      = 7
        width  = 8
        height = 6
        properties = {
          title  = "RDS CPU Utilization (%)"
          region = "ap-southeast-1"
          metrics = [
            ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", var.rds_instance_id, { color = "#9467bd" }]
          ]
          annotations = {
            horizontal = [
              { value = 70, label = "Warning", color = "#ff7f0e" },
              { value = 85, label = "Critical", color = "#d62728" }
            ]
          }
        }
      },
      # RDS Connections
      {
        type   = "metric"
        x      = 8
        y      = 7
        width  = 8
        height = 6
        properties = {
          title  = "RDS Database Connections"
          region = "ap-southeast-1"
          metrics = [
            ["AWS/RDS", "DatabaseConnections", "DBInstanceIdentifier", var.rds_instance_id, { color = "#8c564b" }]
          ]
        }
      },
      # RDS Free Storage
      {
        type   = "metric"
        x      = 16
        y      = 7
        width  = 8
        height = 6
        properties = {
          title  = "RDS Free Storage (GB)"
          region = "ap-southeast-1"
          metrics = [
            [{ expression = "m1 / 1073741824", label = "Free GB", id = "e1", color = "#e377c2" }],
            ["AWS/RDS", "FreeStorageSpace", "DBInstanceIdentifier", var.rds_instance_id, { id = "m1", visible = false }]
          ]
          annotations = {
            horizontal = [
              { value = 5, label = "Warning", color = "#ff7f0e" },
              { value = 1, label = "Critical", color = "#d62728" }
            ]
          }
        }
      },
      # ALB Request Count
      {
        type   = "metric"
        x      = 0
        y      = 13
        width  = 12
        height = 6
        properties = {
          title  = "ALB Request Count"
          region = "ap-southeast-1"
          metrics = [
            ["AWS/ApplicationELB", "RequestCount", "LoadBalancer", var.alb_arn_suffix, { color = "#1f77b4", stat = "Sum" }]
          ]
        }
      },
      # ALB Response Time Distribution
      {
        type   = "metric"
        x      = 12
        y      = 13
        width  = 12
        height = 6
        properties = {
          title  = "ALB Response Time Distribution"
          region = "ap-southeast-1"
          metrics = [
            ["AWS/ApplicationELB", "TargetResponseTime", "LoadBalancer", var.alb_arn_suffix, { color = "#2ca02c", stat = "p50", label = "p50" }],
            ["...", { color = "#ff7f0e", stat = "p95", label = "p95" }],
            ["...", { color = "#d62728", stat = "p99", label = "p99" }]
          ]
        }
      }
    ]
  })
}

# ============================================================================
# Real-time Data Pipeline Dashboard
# ============================================================================

resource "aws_cloudwatch_dashboard" "data_pipeline" {
  dashboard_name = "${var.project_name}-data-pipeline"

  dashboard_body = jsonencode({
    widgets = [
      # Header
      {
        type   = "text"
        x      = 0
        y      = 0
        width  = 24
        height = 1
        properties = {
          markdown = "# XAU Real-time Data Pipeline Dashboard"
        }
      },
      # Data Source Status
      {
        type   = "metric"
        x      = 0
        y      = 1
        width  = 6
        height = 4
        properties = {
          title  = "Data Source Status"
          region = "ap-southeast-1"
          metrics = [
            ["XAU/Application", "DataSourceStatus", "Source", "YahooFinance", { color = "#2ca02c", label = "Yahoo Finance" }],
            ["...", "Source", "AlphaVantage", { color = "#ff7f0e", label = "Alpha Vantage" }],
            ["...", "Source", "Fallback", { color = "#1f77b4", label = "Fallback" }]
          ]
        }
      },
      # Price Updates Per Minute
      {
        type   = "metric"
        x      = 6
        y      = 1
        width  = 6
        height = 4
        properties = {
          title  = "Price Updates Per Minute"
          region = "ap-southeast-1"
          metrics = [
            ["XAU/Application", "GoldPriceUpdatesPerMinute", { color = "#ff7f0e", stat = "Sum" }]
          ]
          annotations = {
            horizontal = [
              { value = 6, label = "Expected (10s interval)", color = "#2ca02c" }
            ]
          }
        }
      },
      # WebSocket Connections
      {
        type   = "metric"
        x      = 12
        y      = 1
        width  = 6
        height = 4
        properties = {
          title  = "WebSocket Active Connections"
          region = "ap-southeast-1"
          metrics = [
            ["XAU/Application", "WebSocketConnections", { color = "#9467bd" }]
          ]
        }
      },
      # Cache Hit Rate
      {
        type   = "metric"
        x      = 18
        y      = 1
        width  = 6
        height = 4
        properties = {
          title  = "Cache Hit Rate (%)"
          region = "ap-southeast-1"
          metrics = [
            [{ expression = "(m1 / (m1 + m2)) * 100", label = "Hit Rate %", id = "e1", color = "#2ca02c" }],
            ["AWS/ElastiCache", "CacheHits", "CacheClusterId", "${var.project_name}-redis", { id = "m1", visible = false }],
            [".", "CacheMisses", ".", ".", { id = "m2", visible = false }]
          ]
        }
      },
      # Price Update Timeline
      {
        type   = "log"
        x      = 0
        y      = 5
        width  = 24
        height = 6
        properties = {
          title  = "Price Update Log Timeline"
          region = "ap-southeast-1"
          query  = "SOURCE '/aws/ecs/${var.project_name}' | fields @timestamp, @message | filter @message like /price_update/ | sort @timestamp desc | limit 100"
        }
      }
    ]
  })
}
