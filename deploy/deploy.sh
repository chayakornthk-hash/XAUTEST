#!/bin/bash
# XAU/Claw-Empire Production Deployment Script
# สร้างโดย: Development Team (โบลต์)
# วันที่: 2026-03-24

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== XAU/Claw-Empire Production Deployment ===${NC}"
echo ""

# Check if .env file exists
if [ ! -f ".env" ]; then
    echo -e "${RED}Error: .env file not found!${NC}"
    echo "Please copy .env.prod.example to .env and configure it:"
    echo "  cp deploy/.env.prod.example deploy/.env"
    exit 1
fi

# Check required environment variables
source .env

if [ -z "$OAUTH_ENCRYPTION_SECRET" ] || [ "$OAUTH_ENCRYPTION_SECRET" = "__CHANGE_ME__" ]; then
    echo -e "${RED}Error: OAUTH_ENCRYPTION_SECRET is not set!${NC}"
    exit 1
fi

if [ -z "$INBOX_WEBHOOK_SECRET" ] || [ "$INBOX_WEBHOOK_SECRET" = "__CHANGE_ME__" ]; then
    echo -e "${RED}Error: INBOX_WEBHOOK_SECRET is not set!${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Environment variables validated${NC}"

# Pull latest code (optional)
# git pull origin main

# Build and start services
echo -e "${YELLOW}→ Building and starting services...${NC}"
docker-compose -f docker-compose.prod.yml down --remove-orphans 2>/dev/null || true
docker-compose -f docker-compose.prod.yml build --no-cache
docker-compose -f docker-compose.prod.yml up -d

# Wait for health check
echo -e "${YELLOW}→ Waiting for health check...${NC}"
sleep 10

# Check if service is healthy
if docker-compose -f docker-compose.prod.yml ps | grep -q "healthy"; then
    echo -e "${GREEN}✓ Deployment successful!${NC}"
    echo ""
    echo "Application is running at:"
    echo "  - Local: http://localhost:8790"
    echo "  - API Health: http://localhost:8790/api/health"
else
    echo -e "${YELLOW}⚠ Health check pending. Check logs with:${NC}"
    echo "  docker-compose -f docker-compose.prod.yml logs -f"
fi

echo ""
echo -e "${GREEN}=== Deployment Complete ===${NC}"
