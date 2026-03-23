#!/bin/bash
# XAU Gold Trading Analysis - Container Security Scan Script
# สร้างโดย: DevSecOps Team (วอลต์/ไพพ์)
# วันที่: 2026-03-24
#
# Usage: ./scripts/container-security-scan.sh [IMAGE_NAME] [IMAGE_TAG]

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
IMAGE_NAME="${1:-xau-app}"
IMAGE_TAG="${2:-latest}"
FULL_IMAGE_NAME="${IMAGE_NAME}:${IMAGE_TAG}"

# Severity threshold
SEVERITY_THRESHOLD="HIGH,CRITICAL"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}   XAU Container Security Scanner${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""
echo -e "Image: ${YELLOW}${FULL_IMAGE_NAME}${NC}"
echo -e "Severity Threshold: ${YELLOW}${SEVERITY_THRESHOLD}${NC}"
echo ""

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo -e "${RED}❌ Docker is not running${NC}"
    exit 1
fi

# Check if image exists
if ! docker image inspect "${FULL_IMAGE_NAME}" > /dev/null 2>&1; then
    echo -e "${YELLOW}⚠️  Image not found locally. Building...${NC}"
    docker build -t "${FULL_IMAGE_NAME}" .
fi

# Create reports directory
mkdir -p reports

echo -e "${BLUE}----------------------------------------${NC}"
echo -e "${BLUE}Step 1: Trivy Vulnerability Scan${NC}"
echo -e "${BLUE}----------------------------------------${NC}"

# Check if Trivy is installed
if command -v trivy &> /dev/null; then
    echo -e "${GREEN}✅ Trivy found, running scan...${NC}"
    
    # Table output for console
    trivy image \
        --severity "${SEVERITY_THRESHOLD}" \
        --no-progress \
        --format table \
        "${FULL_IMAGE_NAME}" || true
    
    # JSON output for reports
    trivy image \
        --severity "${SEVERITY_THRESHOLD}" \
        --no-progress \
        --format json \
        --output "reports/trivy-${IMAGE_NAME}-${IMAGE_TAG}.json" \
        "${FULL_IMAGE_NAME}" || true
    
    # SARIF output for GitHub
    trivy image \
        --severity "${SEVERITY_THRESHOLD}" \
        --no-progress \
        --format sarif \
        --output "reports/trivy-${IMAGE_NAME}-${IMAGE_TAG}.sarif" \
        "${FULL_IMAGE_NAME}" || true
    
    echo -e "${GREEN}✅ Trivy scan completed${NC}"
else
    echo -e "${YELLOW}⚠️  Trivy not found. Running with Docker...${NC}"
    
    docker run --rm \
        -v /var/run/docker.sock:/var/run/docker.sock \
        -v "$(pwd)/reports:/reports" \
        aquasec/trivy:latest image \
        --severity "${SEVERITY_THRESHOLD}" \
        --no-progress \
        --format table \
        "${FULL_IMAGE_NAME}" || true
fi

echo ""
echo -e "${BLUE}----------------------------------------${NC}"
echo -e "${BLUE}Step 2: Docker Bench Security${NC}"
echo -e "${BLUE}----------------------------------------${NC}"

if command -v docker-bench-security &> /dev/null; then
    echo -e "${GREEN}✅ Running Docker Bench Security...${NC}"
    docker-bench-security | tee "reports/docker-bench-${IMAGE_NAME}.log" || true
else
    echo -e "${YELLOW}⚠️  Running Docker Bench via container...${NC}"
    docker run --rm --net host --pid host --userns host --cap-add audit_control \
        -e DOCKER_CONTENT_TRUST=1 \
        -v /etc:/etc:ro \
        -v /lib/systemd/system:/lib/systemd/system:ro \
        -v /usr/bin/containerd:/usr/bin/containerd:ro \
        -v /usr/bin/runc:/usr/bin/runc:ro \
        -v /usr/lib/systemd:/usr/lib/systemd:ro \
        -v /var/lib:/var/lib:ro \
        -v /var/run/docker.sock:/var/run/docker.sock:ro \
        -v "$(pwd)/reports:/reports" \
        --label docker_bench_security \
        docker/docker-bench-security | tee "reports/docker-bench-${IMAGE_NAME}.log" || true
fi

echo ""
echo -e "${BLUE}----------------------------------------${NC}"
echo -e "${BLUE}Step 3: Image Inspection${NC}"
echo -e "${BLUE}----------------------------------------${NC}"

echo -e "${YELLOW}🔍 Image metadata:${NC}"
docker inspect "${FULL_IMAGE_NAME}" --format='
  Image ID: {{.Id}}
  Size: {{.Size}} bytes ({{humanSize .Size}})
  Created: {{.Created}}
  Architecture: {{.Os}}/{{.Architecture}}
  User: {{.Config.User}}
  Entrypoint: {{json .Config.Entrypoint}}
  Cmd: {{json .Config.Cmd}}
' 2>/dev/null || docker inspect "${FULL_IMAGE_NAME}"

echo ""
echo -e "${YELLOW}🔍 Checking for secrets in image layers...${NC}"
docker history --no-trunc "${FULL_IMAGE_NAME}" | grep -i -E '(password|secret|key|token|api)' || echo -e "${GREEN}✅ No obvious secrets found in layer history${NC}"

echo ""
echo -e "${BLUE}----------------------------------------${NC}"
echo -e "${BLUE}Step 4: Container Runtime Security Check${NC}"
echo -e "${BLUE}----------------------------------------${NC}"

echo -e "${YELLOW}🔍 Running container with security options...${NC}"
CONTAINER_ID=$(docker run -d \
    --read-only \
    --user 1001:1001 \
    --security-opt no-new-privileges:true \
    --cap-drop ALL \
    --cap-add NET_BIND_SERVICE \
    --tmpfs /tmp:noexec,nosuid,size=100m \
    --health-cmd "node -e \"require('http').get('http://localhost:3000/health', (r) => process.exit(r.statusCode === 200 ? 0 : 1))\"" \
    --health-interval 30s \
    --health-timeout 10s \
    --health-retries 3 \
    "${FULL_IMAGE_NAME}")

echo -e "${GREEN}✅ Container started: ${CONTAINER_ID:0:12}${NC}"

# Wait for health check
echo -e "${YELLOW}⏳ Waiting for health check...${NC}"
sleep 5

HEALTH_STATUS=$(docker inspect --format='{{.State.Health.Status}}' "${CONTAINER_ID}")
echo -e "Health Status: ${HEALTH_STATUS}"

# Cleanup
docker stop "${CONTAINER_ID}" > /dev/null 2>&1
docker rm "${CONTAINER_ID}" > /dev/null 2>&1

echo ""
echo -e "${BLUE}----------------------------------------${NC}"
echo -e "${BLUE}Scan Summary${NC}"
echo -e "${BLUE}----------------------------------------${NC}"

echo -e "${GREEN}✅ Container security scan completed!${NC}"
echo ""
echo -e "Reports saved to: ${YELLOW}reports/${NC}"
ls -la reports/ 2>/dev/null || echo "No reports directory"

echo ""
echo -e "${BLUE}Recommendations:${NC}"
echo "  1. Review Trivy scan results for CRITICAL/HIGH vulnerabilities"
echo "  2. Fix Docker Bench Security warnings"
echo "  3. Ensure container runs as non-root user"
echo "  4. Verify no secrets are embedded in image layers"
echo "  5. Enable Docker Content Trust for image signing"
