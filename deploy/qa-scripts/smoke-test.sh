#!/bin/bash
# Smoke Test Script for XAU/Claw-Empire (Linux/macOS)

BASE_URL="${1:-http://localhost:8790}"

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}Smoke Test - XAU/Claw-Empire${NC}"
echo "Base URL: $BASE_URL"

TESTS_PASSED=0
TESTS_FAILED=0

test_endpoint() {
    local name=$1
    local path=$2
    local max_time=${3:-10}
    
    echo -e "${YELLOW}Testing: $name${NC}"
    local url="$BASE_URL$path"
    
    local start_time=$(date +%s%N)
    if curl -sf --max-time $max_time "$url" > /dev/null 2>&1; then
        local end_time=$(date +%s%N)
        local elapsed=$(( (end_time - start_time) / 1000000 ))
        echo -e "${GREEN}  [PASS] Status: 200, Time: ${elapsed}ms${NC}"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}  [FAIL] Request failed${NC}"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
}

# Run tests
test_endpoint "Health Check" "/api/health" 5
test_endpoint "Main Page" "/" 10

# Summary
echo -e "${CYAN}Test Summary:${NC}"
echo -e "${GREEN}Passed: $TESTS_PASSED${NC}"
echo -e "${RED}Failed: $TESTS_FAILED${NC}"

exit $TESTS_FAILED
