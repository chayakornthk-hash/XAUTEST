#!/bin/bash
# Environment Variables Validation Script (Linux/macOS)

ENV_FILE="${1:-.env.docker}"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}Environment Variables Validation${NC}"

# Load from file if exists
if [ -f "$ENV_FILE" ]; then
    echo "Loading from $ENV_FILE"
    export $(grep -v '^#' "$ENV_FILE" | xargs)
fi

# Required variables
REQUIRED=("OAUTH_ENCRYPTION_SECRET" "INBOX_WEBHOOK_SECRET")
OPTIONAL=("API_AUTH_TOKEN" "ALLOWED_ORIGINS" "OPENAI_API_KEY")

EXIT_CODE=0

# Check required
echo -e "${YELLOW}Required Variables:${NC}"
for var in "${REQUIRED[@]}"; do
    if [ -n "${!var}" ]; then
        echo -e "${GREEN}  [OK] $var is set${NC}"
    else
        echo -e "${RED}  [MISSING] $var is NOT set!${NC}"
        EXIT_CODE=1
    fi
done

# Check optional
echo -e "${YELLOW}Optional Variables:${NC}"
for var in "${OPTIONAL[@]}"; do
    if [ -n "${!var}" ]; then
        echo -e "${GREEN}  [SET] $var${NC}"
    else
        echo -e "  [NOT SET] $var (optional)"
    fi
done

if [ $EXIT_CODE -eq 0 ]; then
    echo -e "${GREEN}Validation PASSED!${NC}"
else
    echo -e "${RED}Validation FAILED!${NC}"
fi

exit $EXIT_CODE
