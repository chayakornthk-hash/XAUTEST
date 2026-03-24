#!/bin/bash
# Infrastructure Readiness Check Script for XAU/Claw-Empire
# Team: Operations
# Date: 2026-03-24

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Counters
PASS=0
WARN=0
FAIL=0

echo "======================================"
echo "Infrastructure Readiness Check"
echo "Project: XAU - AI Gold Chart Analysis"
echo "Date: $(date)"
echo "======================================"
echo ""

# Function to print results
print_result() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}PASS${NC}: $2"
        ((PASS++))
    elif [ $1 -eq 1 ]; then
        echo -e "${YELLOW}WARN${NC}: $2"
        ((WARN++))
    else
        echo -e "${RED}FAIL${NC}: $2"
        ((FAIL++))
    fi
}

# 1. Check Docker
echo "[1/8] Checking Docker installation..."
if command -v docker &> /dev/null; then
    DOCKER_VERSION=$(docker --version | awk '{print $3}' | tr -d ',')
    print_result 0 "Docker installed: $DOCKER_VERSION"
else
    print_result 2 "Docker not installed"
fi

# 2. Check Docker Compose
echo "[2/8] Checking Docker Compose..."
if command -v docker-compose &> /dev/null; then
    COMPOSE_VERSION=$(docker-compose --version | awk '{print $3}' | tr -d ',')
    print_result 0 "Docker Compose installed: $COMPOSE_VERSION"
elif docker compose version &> /dev/null; then
    COMPOSE_VERSION=$(docker compose version --short)
    print_result 0 "Docker Compose (plugin) installed: $COMPOSE_VERSION"
else
    print_result 2 "Docker Compose not installed"
fi

# 3. Check disk space
echo "[3/8] Checking disk space..."
DISK_USAGE=$(df / | awk 'NR==2 {print $5}' | tr -d '%')
if [ "$DISK_USAGE" -lt 80 ]; then
    print_result 0 "Disk usage: ${DISK_USAGE}% (minimum 10GB free recommended)"
elif [ "$DISK_USAGE" -lt 90 ]; then
    print_result 1 "Disk usage: ${DISK_USAGE}% (consider freeing space)"
else
    print_result 2 "Disk usage: ${DISK_USAGE}% (critical!)"
fi

# 4. Check memory
echo "[4/8] Checking memory..."
if command -v free &> /dev/null; then
    MEM_AVAILABLE=$(free -m | awk 'NR==2{printf "%.0f", $7}')
    if [ "$MEM_AVAILABLE" -gt 4096 ]; then
        print_result 0 "Available memory: ${MEM_AVAILABLE}MB (recommended: 4GB+)"
    elif [ "$MEM_AVAILABLE" -gt 2048 ]; then
        print_result 1 "Available memory: ${MEM_AVAILABLE}MB (minimum 4GB recommended)"
    else
        print_result 2 "Available memory: ${MEM_AVAILABLE}MB (insufficient!)"
    fi
else
    print_result 1 "Cannot check memory (free command not available)"
fi

# 5. Check CPU cores
echo "[5/8] Checking CPU..."
CPU_CORES=$(nproc)
if [ "$CPU_CORES" -ge 2 ]; then
    print_result 0 "CPU cores: $CPU_CORES (minimum 2 required)"
else
    print_result 2 "CPU cores: $CPU_CORES (minimum 2 required)"
fi

# 6. Check port availability
echo "[6/8] Checking port availability..."
PORTS=(80 443 8790)
PORT_CHECK_PASS=true
for PORT in "${PORTS[@]}"; do
    if netstat -tlnp 2>/dev/null | grep -q ":$PORT "; then
        echo "  Port $PORT: IN USE"
        PORT_CHECK_PASS=false
    elif ss -tlnp 2>/dev/null | grep -q ":$PORT "; then
        echo "  Port $PORT: IN USE"
        PORT_CHECK_PASS=false
    else
        echo "  Port $PORT: AVAILABLE"
    fi
done

if [ "$PORT_CHECK_PASS" = true ]; then
    print_result 0 "All required ports available (80, 443, 8790)"
else
    print_result 1 "Some ports are in use (may conflict with deployment)"
fi

# 7. Check environment file
echo "[7/8] Checking environment configuration..."
if [ -f "deploy/.env" ]; then
    if grep -q "OAUTH_ENCRYPTION_SECRET" deploy/.env && grep -q "INBOX_WEBHOOK_SECRET" deploy/.env; then
        print_result 0 "Environment file exists with required secrets"
    else
        print_result 1 "Environment file missing required secrets"
    fi
else
    print_result 2 "Environment file not found (deploy/.env)"
fi

# 8. Check Docker daemon
echo "[8/8] Checking Docker daemon..."
if docker info &> /dev/null; then
    print_result 0 "Docker daemon is running"
else
    print_result 2 "Docker daemon is not running"
fi

# Summary
echo ""
echo "======================================"
echo "Summary"
echo "======================================"
echo -e "${GREEN}PASS${NC}: $PASS"
echo -e "${YELLOW}WARN${NC}: $WARN"
echo -e "${RED}FAIL${NC}: $FAIL"
echo ""

if [ $FAIL -eq 0 ]; then
    echo -e "${GREEN}Infrastructure is READY for deployment${NC}"
    exit 0
else
    echo -e "${RED}Infrastructure is NOT READY. Please fix FAIL items.${NC}"
    exit 1
fi
