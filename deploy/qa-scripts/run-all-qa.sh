#!/bin/bash
# Run all QA checks for XAU/Claw-Empire (Linux/macOS)

set -e

IMAGE_NAME="${1:-xau-app:latest}"
CONTAINER_NAME="${2:-xau-app}"
BASE_URL="${3:-http://localhost:8790}"

CYAN='\033[0;36m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}XAU/Claw-Empire QA Check Suite${NC}"
echo -e "${CYAN}========================================${NC}"

EXIT_CODE=0

# 1. Security Scan
echo -e "${YELLOW}[1/4] Running Security Scan...${NC}"
bash "$SCRIPT_DIR/security-scan.sh" "$IMAGE_NAME" || EXIT_CODE=1

# 2. Environment Validation
echo -e "${YELLOW}[2/4] Validating Environment...${NC}"
bash "$SCRIPT_DIR/validate-env.sh" || EXIT_CODE=1

# 3. Health Check
echo -e "${YELLOW}[3/4] Running Health Check...${NC}"
bash "$SCRIPT_DIR/health-check.sh" "$CONTAINER_NAME" "$BASE_URL/api/health" || EXIT_CODE=1

# 4. Smoke Tests
echo -e "${YELLOW}[4/4] Running Smoke Tests...${NC}"
bash "$SCRIPT_DIR/smoke-test.sh" "$BASE_URL" || EXIT_CODE=1

# Summary
echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}QA Suite Complete${NC}"
echo -e "${CYAN}========================================${NC}"

if [ $EXIT_CODE -eq 0 ]; then
    echo -e "${GREEN}All checks PASSED!${NC}"
else
    echo -e "${RED}Some checks FAILED!${NC}"
fi

exit $EXIT_CODE
