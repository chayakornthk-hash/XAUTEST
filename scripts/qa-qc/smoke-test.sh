#!/bin/bash
# XAU Gold Trading Analysis - Smoke Test Script
# สคริปต์สำหรับ Smoke Test ก่อน Deploy ขึ้น Production
#
# Usage: ./scripts/qa-qc/smoke-test.sh [--api-url <url>] [--frontend-url <url>]

set -e

# Default URLs
API_URL="${API_URL:-https://api.xau.local}"
FRONTEND_URL="${FRONTEND_URL:-https://xau.local}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Counters
TESTS_PASSED=0
TESTS_FAILED=0
TESTS_WARNINGS=0

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --api-url)
            API_URL="$2"
            shift 2
            ;;
        --frontend-url)
            FRONTEND_URL="$2"
            shift 2
            ;;
        --help)
            echo "Usage: $0 [--api-url <url>] [--frontend-url <url>]"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Helper functions
print_header() {
    echo ""
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
    ((TESTS_PASSED++))
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
    ((TESTS_FAILED++))
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
    ((TESTS_WARNINGS++))
}

# Check if curl is available
check_prerequisites() {
    if ! command -v curl &> /dev/null; then
        echo "Error: curl is required but not installed."
        exit 1
    fi
    
    if ! command -v jq &> /dev/null; then
        echo "Warning: jq is not installed. Some checks will be limited."
    fi
}

# Test 1: Environment Variables
test_environment_variables() {
    print_header "1. Environment Variables Check"
    
    # Check NODE_ENV
    if [ "$NODE_ENV" = "production" ]; then
        print_success "NODE_ENV is set to 'production'"
    else
        print_error "NODE_ENV is '$NODE_ENV' (expected 'production')"
    fi
    
    # Check required variables
    local required_vars=("INBOX_WEBHOOK_SECRET" "JWT_SECRET")
    for var in "${required_vars[@]}"; do
        if [ -n "${!var}" ]; then
            if [[ "${!var}" =~ (__CHANGE_ME__|TODO|FIXME|password|123456|secret) ]]; then
                print_error "$var contains forbidden/default value"
            else
                print_success "$var is set"
            fi
        else
            print_error "$var is not set"
        fi
    done
}

# Test 2: Health Endpoint
test_health_endpoint() {
    print_header "2. Health Endpoint Check"
    
    local response
    local http_code
    
    response=$(curl -s -w "\n%{http_code}" --max-time 10 "$API_URL/health" 2>/dev/null || echo -e "\n000")
    http_code=$(echo "$response" | tail -n1)
    
    if [ "$http_code" = "200" ]; then
        print_success "Health endpoint returns 200 OK"
        
        # Check response body if jq is available
        if command -v jq &> /dev/null; then
            local body=$(echo "$response" | sed '$d')
            local status=$(echo "$body" | jq -r '.status' 2>/dev/null || echo "unknown")
            
            if [ "$status" = "healthy" ]; then
                print_success "Health status is 'healthy'"
            else
                print_error "Health status is '$status' (expected 'healthy')"
            fi
        fi
    elif [ "$http_code" = "000" ]; then
        print_error "Health endpoint unreachable (connection failed)"
    else
        print_error "Health endpoint returned HTTP $http_code"
    fi
}

# Test 3: Gold Price API
test_gold_price_api() {
    print_header "3. Gold Price API Check"
    
    local response
    local http_code
    local start_time
    local end_time
    local response_time
    
    start_time=$(date +%s%N)
    response=$(curl -s -w "\n%{http_code}" --max-time 15 "$API_URL/api/gold/price" 2>/dev/null || echo -e "\n000")
    end_time=$(date +%s%N)
    http_code=$(echo "$response" | tail -n1)
    response_time=$(( (end_time - start_time) / 1000000 ))
    
    if [ "$http_code" = "200" ]; then
        print_success "Gold price API returns 200 OK (${response_time}ms)"
        
        if command -v jq &> /dev/null; then
            local body=$(echo "$response" | sed '$d')
            local bid=$(echo "$body" | jq -r '.bid' 2>/dev/null || echo "null")
            
            if [ "$bid" != "null" ] && [ -n "$bid" ]; then
                # Validate price range (XAU/USD typically 1000-5000)
                if (( $(echo "$bid > 1000 && $bid < 5000" | bc -l 2>/dev/null || echo 0) )); then
                    print_success "Gold price ($bid) is in valid range"
                else
                    print_warning "Gold price ($bid) is outside typical range"
                fi
            else
                print_error "Gold price response missing 'bid' field"
            fi
        fi
        
        if [ $response_time -gt 3000 ]; then
            print_warning "Response time (${response_time}ms) exceeds 3s threshold"
        fi
    elif [ "$http_code" = "000" ]; then
        print_error "Gold price API unreachable"
    else
        print_error "Gold price API returned HTTP $http_code"
    fi
}

# Test 4: Historical Data API
test_historical_api() {
    print_header "4. Historical Data API Check"
    
    local response
    local http_code
    
    response=$(curl -s -w "\n%{http_code}" --max-time 15 \
        "$API_URL/api/gold/historical?timeframe=1D" 2>/dev/null || echo -e "\n000")
    http_code=$(echo "$response" | tail -n1)
    
    if [ "$http_code" = "200" ]; then
        print_success "Historical data API returns 200 OK"
    elif [ "$http_code" = "000" ]; then
        print_error "Historical data API unreachable"
    else
        print_error "Historical data API returned HTTP $http_code"
    fi
}

# Test 5: AI Prediction API
test_ai_prediction_api() {
    print_header "5. AI Prediction API Check"
    
    local response
    local http_code
    local start_time
    local end_time
    local response_time
    
    start_time=$(date +%s%N)
    response=$(curl -s -w "\n%{http_code}" --max-time 20 -X POST \
        -H "Content-Type: application/json" \
        -d '{"timeframe": "4H"}' \
        "$API_URL/api/ai/predict" 2>/dev/null || echo -e "\n000")
    end_time=$(date +%s%N)
    http_code=$(echo "$response" | tail -n1)
    response_time=$(( (end_time - start_time) / 1000000 ))
    
    if [ "$http_code" = "200" ]; then
        print_success "AI prediction API returns 200 OK (${response_time}ms)"
        
        if command -v jq &> /dev/null; then
            local body=$(echo "$response" | sed '$d')
            local direction=$(echo "$body" | jq -r '.direction' 2>/dev/null || echo "null")
            
            if [[ "$direction" =~ ^(UP|DOWN|NEUTRAL)$ ]]; then
                print_success "AI prediction direction is valid: $direction"
            else
                print_warning "AI prediction direction '$direction' is unexpected"
            fi
        fi
        
        if [ $response_time -gt 5000 ]; then
            print_warning "AI prediction response time (${response_time}ms) exceeds 5s threshold"
        fi
    elif [ "$http_code" = "404" ] || [ "$http_code" = "501" ]; then
        print_warning "AI prediction API not implemented yet (HTTP $http_code)"
    elif [ "$http_code" = "000" ]; then
        print_error "AI prediction API unreachable"
    else
        print_error "AI prediction API returned HTTP $http_code"
    fi
}

# Test 6: Frontend Pages
test_frontend_pages() {
    print_header "6. Frontend Pages Check"
    
    local pages=("/" "/dashboard")
    
    for page in "${pages[@]}"; do
        local url="$FRONTEND_URL$page"
        local response
        local http_code
        local start_time
        local end_time
        local response_time
        
        start_time=$(date +%s%N)
        response=$(curl -s -w "\n%{http_code}" --max-time 15 "$url" 2>/dev/null || echo -e "\n000")
        end_time=$(date +%s%N)
        http_code=$(echo "$response" | tail -n1)
        response_time=$(( (end_time - start_time) / 1000000 ))
        
        if [ "$http_code" = "200" ]; then
            print_success "Page $page loads successfully (${response_time}ms)"
            
            if [ $response_time -gt 4000 ]; then
                print_warning "Page $page load time (${response_time}ms) exceeds 4s threshold"
            fi
        elif [ "$http_code" = "000" ]; then
            print_error "Page $page unreachable"
        else
            print_error "Page $page returned HTTP $http_code"
        fi
    done
}

# Test 7: Security Headers
test_security_headers() {
    print_header "7. Security Headers Check"
    
    local headers
    headers=$(curl -sI --max-time 10 "$API_URL/health" 2>/dev/null || echo "")
    
    if [ -z "$headers" ]; then
        print_error "Could not retrieve headers"
        return
    fi
    
    # Check required headers
    if echo "$headers" | grep -qi "strict-transport-security"; then
        print_success "HSTS header present"
    else
        print_warning "HSTS header missing"
    fi
    
    if echo "$headers" | grep -qi "x-content-type-options"; then
        print_success "X-Content-Type-Options header present"
    else
        print_warning "X-Content-Type-Options header missing"
    fi
    
    if echo "$headers" | grep -qi "x-frame-options"; then
        print_success "X-Frame-Options header present"
    else
        print_warning "X-Frame-Options header missing"
    fi
}

# Test 8: HTTPS Redirection
test_https_redirection() {
    print_header "8. HTTPS Redirection Check"
    
    local http_url="${API_URL/https:/http:}"
    local redirect
    
    redirect=$(curl -s -o /dev/null -w "%{redirect_url}" --max-time 10 "$http_url/health" 2>/dev/null || echo "")
    
    if echo "$redirect" | grep -q "https://"; then
        print_success "HTTP redirects to HTTPS"
    else
        print_warning "HTTP may not redirect to HTTPS"
    fi
}

# Main execution
main() {
    echo ""
    echo -e "${BLUE}╔══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║     XAU Gold Trading - Smoke Test Suite v1.0           ║${NC}"
    echo -e "${BLUE}╚══════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo "Configuration:"
    echo "  API URL:      $API_URL"
    echo "  Frontend URL: $FRONTEND_URL"
    echo ""
    
    check_prerequisites
    
    # Run all tests
    test_environment_variables
    test_health_endpoint
    test_gold_price_api
    test_historical_api
    test_ai_prediction_api
    test_frontend_pages
    test_security_headers
    test_https_redirection
    
    # Summary
    print_header "Test Summary"
    echo -e "Tests Passed:   ${GREEN}$TESTS_PASSED${NC}"
    echo -e "Tests Failed:   ${RED}$TESTS_FAILED${NC}"
    echo -e "Warnings:       ${YELLOW}$TESTS_WARNINGS${NC}"
    echo ""
    
    if [ $TESTS_FAILED -eq 0 ]; then
        echo -e "${GREEN}╔══════════════════════════════════════════════════════════╗${NC}"
        echo -e "${GREEN}║              ✅ SMOKE TEST PASSED ✅                      ║${NC}"
        echo -e "${GREEN}╚══════════════════════════════════════════════════════════╝${NC}"
        exit 0
    else
        echo -e "${RED}╔══════════════════════════════════════════════════════════╗${NC}"
        echo -e "${RED}║              ❌ SMOKE TEST FAILED ❌                      ║${NC}"
        echo -e "${RED}╚══════════════════════════════════════════════════════════╝${NC}"
        exit 1
    fi
}

# Run main function
main "$@"
