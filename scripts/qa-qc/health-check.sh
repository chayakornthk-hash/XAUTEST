#!/bin/bash
# XAU Gold Trading Analysis - Post-Deployment Health Check Script
# สคริปต์สำหรับตรวจสอบสุขภาพระบบหลัง Deploy
#
# Usage: ./scripts/qa-qc/health-check.sh [--quick|--comprehensive|--continuous]

set -e

# Default configuration
MODE="${MODE:-quick}"
API_URL="${API_URL:-https://api.xau.local}"
FRONTEND_URL="${FRONTEND_URL:-https://xau.local}"
LOGS_DIR="${LOGS_DIR:-./logs}"

# Timing configuration
QUICK_DURATION=60
COMPREHENSIVE_DURATION=1800
CONTINUOUS_INTERVAL=30

# Alert thresholds
ALERT_THRESHOLD=3
RESPONSE_TIME_THRESHOLD=3000

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# State tracking
CONSECUTIVE_FAILURES=0
TOTAL_CHECKS=0
TOTAL_FAILURES=0
START_TIME=""

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --quick)
            MODE="quick"
            shift
            ;;
        --comprehensive)
            MODE="comprehensive"
            shift
            ;;
        --continuous)
            MODE="continuous"
            shift
            ;;
        --api-url)
            API_URL="$2"
            shift 2
            ;;
        --frontend-url)
            FRONTEND_URL="$2"
            shift 2
            ;;
        --help)
            echo "Usage: $0 [--quick|--comprehensive|--continuous] [--api-url <url>] [--frontend-url <url>]"
            echo ""
            echo "Modes:"
            echo "  --quick          Quick health check (60 seconds)"
            echo "  --comprehensive  Comprehensive check (30 minutes)"
            echo "  --continuous     Continuous monitoring"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Helper functions
log() {
    local level=$1
    local message=$2
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    
    case $level in
        INFO)
            echo -e "${BLUE}[$timestamp] INFO: $message${NC}"
            ;;
        SUCCESS)
            echo -e "${GREEN}[$timestamp] SUCCESS: $message${NC}"
            ;;
        WARNING)
            echo -e "${YELLOW}[$timestamp] WARNING: $message${NC}"
            ;;
        ERROR)
            echo -e "${RED}[$timestamp] ERROR: $message${NC}"
            ;;
    esac
}

# Check if endpoint is healthy
check_endpoint() {
    local url=$1
    local name=$2
    local max_time=${3:-10}
    
    local http_code
    local response_time
    local start_time
    local end_time
    
    start_time=$(date +%s%N)
    http_code=$(curl -s -o /dev/null -w "%{http_code}" --max-time "$max_time" "$url" 2>/dev/null || echo "000")
    end_time=$(date +%s%N)
    response_time=$(( (end_time - start_time) / 1000000 ))
    
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
    
    if [ "$http_code" = "200" ]; then
        if [ $CONSECUTIVE_FAILURES -gt 0 ]; then
            log "SUCCESS" "$name recovered after $CONSECUTIVE_FAILURES failures"
            CONSECUTIVE_FAILURES=0
        fi
        
        if [ $response_time -gt $RESPONSE_TIME_THRESHOLD ]; then
            log "WARNING" "$name OK (${response_time}ms) - exceeds ${RESPONSE_TIME_THRESHOLD}ms threshold"
        fi
        
        return 0
    else
        CONSECUTIVE_FAILURES=$((CONSECUTIVE_FAILURES + 1))
        TOTAL_FAILURES=$((TOTAL_FAILURES + 1))
        
        log "ERROR" "$name failed (HTTP $http_code, ${response_time}ms) - Failure #$CONSECUTIVE_FAILURES"
        
        if [ $CONSECUTIVE_FAILURES -eq $ALERT_THRESHOLD ]; then
            log "ERROR" "🚨 ALERT: Service unhealthy for $ALERT_THRESHOLD consecutive checks"
        fi
        
        return 1
    fi
}

# Quick health check
run_quick_check() {
    log "INFO" "Running quick health check..."
    log "INFO" "Duration: $QUICK_DURATION seconds"
    echo ""
    
    local end_time=$(( $(date +%s) + QUICK_DURATION ))
    local check_count=0
    
    while [ $(date +%s) -lt $end_time ]; do
        check_count=$((check_count + 1))
        echo -n "Check #$check_count: "
        
        # Check health endpoint
        if check_endpoint "$API_URL/health" "Health API" 5; then
            echo -e "${GREEN}✓${NC}"
        else
            echo -e "${RED}✗${NC}"
        fi
        
        sleep 5
    done
    
    echo ""
    log "INFO" "Quick check complete"
    log "INFO" "Total checks: $TOTAL_CHECKS"
    log "INFO" "Total failures: $TOTAL_FAILURES"
    
    if [ $TOTAL_FAILURES -eq 0 ]; then
        log "SUCCESS" "All health checks passed!"
        return 0
    else
        log "ERROR" "Some health checks failed"
        return 1
    fi
}

# Comprehensive health check
run_comprehensive_check() {
    log "INFO" "Running comprehensive health check..."
    log "INFO" "Duration: $COMPREHENSIVE_DURATION seconds"
    log "INFO" "API: $API_URL"
    log "INFO" "Frontend: $FRONTEND_URL"
    echo ""
    
    # Create log file
    mkdir -p "$LOGS_DIR"
    local log_file="$LOGS_DIR/health-check-$(date +%Y%m%d-%H%M%S).log"
    
    log "INFO" "Log file: $log_file"
    echo ""
    
    local end_time=$(( $(date +%s) + COMPREHENSIVE_DURATION ))
    local check_count=0
    
    while [ $(date +%s) -lt $end_time ]; do
        check_count=$((check_count + 1))
        local timestamp=$(date '+%H:%M:%S')
        
        echo "[$timestamp] Check #$check_count" | tee -a "$log_file"
        
        # Check 1: Health endpoint
        if check_endpoint "$API_URL/health" "Health API" 5; then
            echo "  Health API: ✓" | tee -a "$log_file"
        else
            echo "  Health API: ✗" | tee -a "$log_file"
        fi
        
        # Check 2: Gold price API
        if check_endpoint "$API_URL/api/gold/price" "Gold Price API" 10; then
            echo "  Gold Price: ✓" | tee -a "$log_file"
        else
            echo "  Gold Price: ✗" | tee -a "$log_file"
        fi
        
        # Check 3: Historical data API
        if check_endpoint "$API_URL/api/gold/historical?timeframe=1D" "Historical API" 15; then
            echo "  Historical: ✓" | tee -a "$log_file"
        else
            echo "  Historical: ✗" | tee -a "$log_file"
        fi
        
        # Check 4: Frontend homepage
        if check_endpoint "$FRONTEND_URL" "Frontend" 10; then
            echo "  Frontend: ✓" | tee -a "$log_file"
        else
            echo "  Frontend: ✗" | tee -a "$log_file"
        fi
        
        echo "" | tee -a "$log_file"
        
        # Progress indicator
        local remaining=$((end_time - $(date +%s)))
        local minutes=$((remaining / 60))
        echo -ne "Time remaining: ${minutes}m    \r"
        
        sleep 30
    done
    
    echo ""
    echo ""
    log "INFO" "Comprehensive check complete"
    log "INFO" "Log saved to: $log_file"
    log "INFO" "Total checks: $TOTAL_CHECKS"
    log "INFO" "Total failures: $TOTAL_FAILURES"
    
    if [ $TOTAL_FAILURES -eq 0 ]; then
        log "SUCCESS" "All health checks passed!"
        return 0
    else
        local failure_rate=$(echo "scale=2; ($TOTAL_FAILURES / $TOTAL_CHECKS) * 100" | bc 2>/dev/null || echo "N/A")
        log "ERROR" "Some health checks failed (Failure rate: ${failure_rate}%)"
        return 1
    fi
}

# Continuous monitoring
run_continuous_monitor() {
    log "INFO" "Starting continuous health monitoring..."
    log "INFO" "Press Ctrl+C to stop"
    log "INFO" "Check interval: ${CONTINUOUS_INTERVAL}s"
    echo ""
    
    # Trap Ctrl+C
    trap 'echo ""; log "INFO" "Monitoring stopped"; exit 0' INT
    
    while true; do
        local timestamp=$(date '+%H:%M:%S')
        
        if check_endpoint "$API_URL/health" "Health API" 5; then
            echo -n "."
        else
            echo -n "X"
        fi
        
        sleep $CONTINUOUS_INTERVAL
    done
}

# Main execution
main() {
    echo ""
    echo -e "${BLUE}╔══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║     XAU Gold Trading - Health Check Suite v1.0         ║${NC}"
    echo -e "${BLUE}╚══════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo "Mode: $MODE"
    echo "API URL: $API_URL"
    echo "Frontend URL: $FRONTEND_URL"
    echo ""
    
    case $MODE in
        quick)
            run_quick_check
            ;;
        comprehensive)
            run_comprehensive_check
            ;;
        continuous)
            run_continuous_monitor
            ;;
        *)
            echo "Unknown mode: $MODE"
            exit 1
            ;;
    esac
}

# Run main
main "$@"
