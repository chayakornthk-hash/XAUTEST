#!/bin/bash
# Post-Deployment Monitoring Script for XAU/Claw-Empire
# Team: Operations
# Date: 2026-03-24

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Configuration
HEALTH_URL="http://localhost:8790/api/health"
CHECK_INTERVAL=30
MAX_RETRIES=3

# Stats
CHECK_COUNT=0
HEALTHY_COUNT=0
UNHEALTHY_COUNT=0

echo "======================================"
echo "Post-Deployment Monitoring"
echo "Project: XAU - AI Gold Chart Analysis"
echo "Started: $(date)"
echo "======================================"
echo "Press Ctrl+C to stop"
echo ""

# Cleanup function
cleanup() {
    echo ""
    echo "======================================"
    echo "Monitoring stopped"
    echo "Total checks: $CHECK_COUNT"
    echo -e "${GREEN}Healthy: $HEALTHY_COUNT${NC}"
    echo -e "${RED}Unhealthy: $UNHEALTHY_COUNT${NC}"
    echo "======================================"
    exit 0
}

trap cleanup SIGINT SIGTERM

# Check container status
check_containers() {
    echo -e "${BLUE}[$(date '+%H:%M:%S')] Container Status:${NC}"
    docker-compose -f deploy/docker-compose.prod.yml ps 2>/dev/null || docker ps --filter "name=xau-app" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
    echo ""
}

# Check resource usage
check_resources() {
    echo -e "${BLUE}[$(date '+%H:%M:%S')] Resource Usage:${NC}"
    docker stats --no-stream --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}\t{{.BlockIO}}" 2>/dev/null | head -5
    echo ""
}

# Health check
health_check() {
    local response
    local http_code
    
    response=$(curl -s -w "\n%{http_code}" "$HEALTH_URL" 2>/dev/null)
    http_code=$(echo "$response" | tail -n1)
    body=$(echo "$response" | head -n-1)
    
    ((CHECK_COUNT++))
    
    if [ "$http_code" = "200" ]; then
        ((HEALTHY_COUNT++))
        echo -e "${GREEN}[$(date '+%H:%M:%S')] Health Check: OK (HTTP $http_code)${NC}"
        echo "  Response: $body"
        return 0
    else
        ((UNHEALTHY_COUNT++))
        echo -e "${RED}[$(date '+%H:%M:%S')] Health Check: FAILED (HTTP $http_code)${NC}"
        return 1
    fi
}

# Check logs for errors
check_logs() {
    echo -e "${BLUE}[$(date '+%H:%M:%S')] Recent Errors (last 5 lines):${NC}"
    docker-compose -f deploy/docker-compose.prod.yml logs --tail=20 2>/dev/null | grep -i "error\|fatal\|exception" | tail -5 || echo "  No recent errors found"
    echo ""
}

# Main monitoring loop
main() {
    local iteration=0
    
    while true; do
        ((iteration++))
        
        echo -e "${YELLOW}=== Check #$iteration at $(date) ===${NC}"
        echo ""
        
        # Run checks
        check_containers
        check_resources
        health_check
        check_logs
        
        echo "--------------------------------------"
        echo ""
        
        sleep $CHECK_INTERVAL
    done
}

# Initial check
echo "Performing initial checks..."
check_containers
check_resources

# Start monitoring
main
