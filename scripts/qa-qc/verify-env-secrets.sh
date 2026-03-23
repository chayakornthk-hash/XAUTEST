#!/bin/bash
# XAU Gold Trading Analysis - Environment & Secrets Verification Script
# สคริปต์สำหรับตรวจสอบ Environment Variables และ Secrets
#
# Usage: ./scripts/qa-qc/verify-env-secrets.sh

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Counters
ERRORS=0
WARNINGS=0
PASSED=0

# Helper functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[PASS]${NC} $1"
    ((PASSED++))
}

log_error() {
    echo -e "${RED}[FAIL]${NC} $1"
    ((ERRORS++))
}

log_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
    ((WARNINGS++))
}

# Check if variable is set
check_var() {
    local var_name=$1
    local required=$2
    local value="${!var_name}"
    
    if [ -z "$value" ]; then
        if [ "$required" = "CRITICAL" ]; then
            log_error "$var_name is not set (CRITICAL)"
        else
            log_warning "$var_name is not set ($required)"
        fi
        return 1
    else
        log_success "$var_name is set"
        return 0
    fi
}

# Check secret strength
check_secret_strength() {
    local var_name=$1
    local value="${!var_name}"
    
    if [ -z "$value" ]; then
        return 1
    fi
    
    local length=${#value}
    local issues=()
    
    # Check length
    if [ $length -lt 32 ]; then
        issues+=("too short ($length chars, min 32)")
    fi
    
    # Check for forbidden values
    if [[ "$value" =~ (__CHANGE_ME__|TODO|FIXME) ]]; then
        issues+=("contains placeholder")
    fi
    
    if [[ "$value" =~ ^(password|secret|admin|123456|qwerty)$ ]]; then
        issues+=("is common/default value")
    fi
    
    # Check complexity (only if length is sufficient)
    if [ $length -ge 32 ]; then
        if [[ ! "$value" =~ [A-Z] ]]; then
            issues+=("missing uppercase")
        fi
        if [[ ! "$value" =~ [a-z] ]]; then
            issues+=("missing lowercase")
        fi
        if [[ ! "$value" =~ [0-9] ]]; then
            issues+=("missing number")
        fi
        if [[ ! "$value" =~ [!@#$%^&*\(\)_+\-=\[\]\{\}\|;':",./<>\?] ]]; then
            issues+=("missing special character")
        fi
    fi
    
    if [ ${#issues[@]} -eq 0 ]; then
        log_success "$var_name has strong value ($length chars)"
        return 0
    else
        log_error "$var_name: ${issues[*]}"
        return 1
    fi
}

# Check for secrets in code
check_secrets_in_code() {
    log_info "Checking for secrets in source code..."
    
    local found_secrets=false
    
    # Patterns to search for
    local patterns=(
        "api[_-]?key.*=.*['\"][a-zA-Z0-9]{20,}['\"]"
        "password.*=.*['\"][^'\"]+['\"]"
        "secret.*=.*['\"][a-zA-Z0-9]{10,}['\"]"
        "AKIA[0-9A-Z]{16}"  # AWS Access Key
        "gh[pousr]_[A-Za-z0-9_]{36,}"  # GitHub tokens
    )
    
    for pattern in "${patterns[@]}"; do
        if grep -r -i -n "$pattern" --include="*.ts" --include="*.tsx" --include="*.js" --include="*.json" . 2>/dev/null | grep -v node_modules | head -5; then
            found_secrets=true
        fi
    done
    
    if [ "$found_secrets" = true ]; then
        log_warning "Potential secrets found in source code (see above)"
    else
        log_success "No obvious secrets found in source code"
    fi
}

# Check file permissions
check_file_permissions() {
    log_info "Checking .env file permissions..."
    
    if [ -f ".env" ]; then
        # Get permissions (cross-platform)
        local perms
        if command -v stat &> /dev/null; then
            if [[ "$OSTYPE" == "darwin"* ]]; then
                # macOS
                perms=$(stat -f "%Lp" .env)
            else
                # Linux
                perms=$(stat -c "%a" .env)
            fi
            
            if [ "$perms" = "600" ] || [ "$perms" = "640" ]; then
                log_success ".env has correct permissions ($perms)"
            else
                log_warning ".env permissions are $perms (recommended: 600 or 640)"
            fi
        else
            log_warning "Cannot check file permissions (stat not available)"
        fi
    else
        log_warning ".env file not found in current directory"
    fi
}

# Main checks
main() {
    echo ""
    echo -e "${BLUE}╔══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║     Environment & Secrets Verification v1.0            ║${NC}"
    echo -e "${BLUE}╚══════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    # Section 1: Required Variables
    echo -e "${BLUE}=== Required Environment Variables ===${NC}"
    check_var "NODE_ENV" "CRITICAL"
    check_var "PORT" "CRITICAL"
    check_var "HOST" "CRITICAL"
    check_var "DB_PATH" "CRITICAL"
    check_var "INBOX_WEBHOOK_SECRET" "CRITICAL"
    check_var "JWT_SECRET" "CRITICAL"
    check_var "GOLD_API_KEY" "CRITICAL"
    echo ""
    
    # Section 2: Optional Variables
    echo -e "${BLUE}=== Optional Environment Variables ===${NC}"
    check_var "LOGS_DIR" "HIGH"
    check_var "LOG_LEVEL" "MEDIUM"
    check_var "GOLD_API_PROVIDER" "HIGH"
    check_var "VITE_API_BASE_URL" "HIGH"
    echo ""
    
    # Section 3: Secret Strength
    echo -e "${BLUE}=== Secret Strength Check ===${NC}"
    check_secret_strength "INBOX_WEBHOOK_SECRET"
    check_secret_strength "JWT_SECRET"
    check_secret_strength "GOLD_API_KEY"
    echo ""
    
    # Section 4: NODE_ENV
    echo -e "${BLUE}=== NODE_ENV Check ===${NC}"
    if [ -n "$NODE_ENV" ]; then
        if [ "$NODE_ENV" = "production" ]; then
            log_success "NODE_ENV is 'production'"
        else
            log_error "NODE_ENV is '$NODE_ENV' (expected 'production')"
        fi
    fi
    echo ""
    
    # Section 5: File checks
    echo -e "${BLUE}=== File Checks ===${NC}"
    check_file_permissions
    echo ""
    
    # Section 6: Code scan
    echo -e "${BLUE}=== Source Code Scan ===${NC}"
    check_secrets_in_code
    echo ""
    
    # Summary
    echo -e "${BLUE}==================================${NC}"
    echo -e "Verification Summary:"
    echo -e "  ${GREEN}Passed:   $PASSED${NC}"
    echo -e "  ${YELLOW}Warnings: $WARNINGS${NC}"
    echo -e "  ${RED}Errors:   $ERRORS${NC}"
    echo -e "${BLUE}==================================${NC}"
    echo ""
    
    if [ $ERRORS -eq 0 ]; then
        echo -e "${GREEN}✅ VERIFICATION PASSED${NC}"
        if [ $WARNINGS -gt 0 ]; then
            echo -e "${YELLOW}⚠️  Please review $WARNINGS warning(s)${NC}"
        fi
        exit 0
    else
        echo -e "${RED}❌ VERIFICATION FAILED - $ERRORS error(s) found${NC}"
        exit 1
    fi
}

# Run main
main "$@"
