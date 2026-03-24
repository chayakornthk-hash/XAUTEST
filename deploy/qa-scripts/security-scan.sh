#!/bin/bash
# Docker Security Scan Script for XAU/Claw-Empire (Linux/macOS)

set -e

IMAGE_NAME="${1:-xau-app:latest}"
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}Docker Security Scan Report${NC}"
echo -e "${CYAN}========================================${NC}"
echo "Image: $IMAGE_NAME"
echo "Date: $(date '+%Y-%m-%d %H:%M:%S')"

# Check if image exists
if ! docker images -q "$IMAGE_NAME" > /dev/null 2>&1; then
    echo -e "${RED}Error: Image '$IMAGE_NAME' not found!${NC}"
    exit 1
fi
echo -e "${GREEN}Image found${NC}"

# Trivy Scan
echo -e "${CYAN}Running Trivy scan...${NC}"
if command -v trivy &> /dev/null; then
    trivy image --severity CRITICAL,HIGH,MEDIUM,LOW "$IMAGE_NAME" || true
else
    echo -e "${YELLOW}Trivy not found. Install: https://aquasecurity.github.io/trivy${NC}"
fi

# Dive Analysis
echo -e "${CYAN}Running Dive analysis...${NC}"
if command -v dive &> /dev/null; then
    dive "$IMAGE_NAME" --ci || true
else
    echo -e "${YELLOW}Dive not found. Install: https://github.com/wagoodman/dive${NC}"
fi

echo -e "${CYAN}Security scan complete!${NC}"
