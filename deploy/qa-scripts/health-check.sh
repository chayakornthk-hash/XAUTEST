#!/bin/bash
# Container Health Check Script (Linux/macOS)

set -e

CONTAINER_NAME="${1:-xau-app}"
HEALTH_URL="${2:-http://localhost:8790/api/health}"
TIMEOUT="${3:-60}"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}Container Health Check${NC}"
echo "Container: $CONTAINER_NAME"
echo "Health URL: $HEALTH_URL"

# Check container status
if ! docker ps --filter "name=$CONTAINER_NAME" --format "{{.Status}}" | grep -q .; then
    echo -e "${RED}ERROR: Container not running!${NC}"
    exit 1
fi
STATUS=$(docker ps --filter "name=$CONTAINER_NAME" --format "{{.Status}}")
echo -e "${GREEN}Container status: $STATUS${NC}"

# Check health endpoint
echo "Checking health endpoint..."
START_TIME=$(date +%s)
PASSED=false

while [ $(($(date +%s) - START_TIME)) -lt $TIMEOUT ]; do
    if curl -sf "$HEALTH_URL" > /dev/null 2>&1; then
        echo -e "${GREEN}Health check PASSED (200 OK)${NC}"
        PASSED=true
        break
    fi
    ELAPSED=$(($(date +%s) - START_TIME))
    echo -e "${YELLOW}Waiting... (${ELAPSED}s)${NC}"
    sleep 5
done

if [ "$PASSED" = false ]; then
    echo -e "${RED}ERROR: Health check failed after ${TIMEOUT}s${NC}"
    exit 1
fi

# Check logs for errors
echo "Checking logs for errors..."
ERRORS=$(docker logs --tail 30 "$CONTAINER_NAME" 2>&1 | grep -iE "error|fatal" || true)
if [ -n "$ERRORS" ]; then
    echo -e "${YELLOW}WARNING: Errors found:${NC}"
    echo "$ERRORS" | head -5
else
    echo -e "${GREEN}No errors found in recent logs${NC}"
fi

echo -e "${GREEN}Health check completed!${NC}"
