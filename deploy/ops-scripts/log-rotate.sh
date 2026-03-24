#!/bin/bash
# Log Rotation Script for XAU/Claw-Empire
# Team: Operations
# Date: 2026-03-24

set -e

# Configuration
CONTAINER_NAME="${CONTAINER_NAME:-xau-app}"
LOG_DIR="${LOG_DIR:-./logs}"
MAX_SIZE_MB=100
MAX_DAYS=7
DATE=$(date +%Y%m%d_%H%M%S)

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Functions
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Create log directory
setup_log_dir() {
    if [ ! -d "$LOG_DIR" ]; then
        log_info "Creating log directory: $LOG_DIR"
        mkdir -p "$LOG_DIR"
    fi
}

# Export Docker logs
export_logs() {
    log_info "Exporting Docker logs..."
    
    local log_file="${LOG_DIR}/xau-app-${DATE}.log"
    docker logs "$CONTAINER_NAME" > "$log_file" 2>&1 || {
        log_error "Failed to export logs from container"
        return 1
    }
    
    local size=$(du -m "$log_file" | cut -f1)
    log_info "Logs exported: $log_file (${size}MB)"
    
    # Compress if > 10MB
    if [ "$size" -gt 10 ]; then
        gzip "$log_file"
        log_info "Compressed: ${log_file}.gz"
    fi
}

# Clean old logs
cleanup_old_logs() {
    log_info "Cleaning up logs older than $MAX_DAYS days..."
    
    local deleted=0
    while IFS= read -r file; do
        if [ -n "$file" ]; then
            rm -f "$file"
            ((deleted++))
            log_info "Deleted: $file"
        fi
    done < <(find "$LOG_DIR" -name "xau-app-*.log*" -mtime +$MAX_DAYS)
    
    if [ $deleted -eq 0 ]; then
        log_info "No old logs to clean up"
    else
        log_info "Cleaned up $deleted old log file(s)"
    fi
}

# Clean large logs
cleanup_large_logs() {
    log_info "Checking for large log files (> ${MAX_SIZE_MB}MB)..."
    
    local cleaned=0
    while IFS= read -r file; do
        if [ -n "$file" ]; then
            gzip "$file"
            ((cleaned++))
            log_info "Compressed large log: ${file}.gz"
        fi
    done < <(find "$LOG_DIR" -name "xau-app-*.log" -size +${MAX_SIZE_MB}M)
    
    if [ $cleaned -eq 0 ]; then
        log_info "No large logs to compress"
    else
        log_info "Compressed $cleaned large log file(s)"
    fi
}

# Clear container logs
clear_container_logs() {
    log_info "Clearing container logs..."
    
    # Truncate Docker container logs
    docker logs "$CONTAINER_NAME" --tail 0 > /dev/null 2>&1 || true
    
    # Alternative: use log driver to clear
    local log_path=$(docker inspect --format='{{.LogPath}}' "$CONTAINER_NAME" 2>/dev/null)
    if [ -n "$log_path" ] && [ -f "$log_path" ]; then
        : > "$log_path"
        log_info "Container logs cleared"
    fi
}

# Show log stats
show_stats() {
    log_info "Log directory statistics:"
    du -sh "$LOG_DIR" 2>/dev/null || log_info "Directory empty"
    
    log_info "Recent log files:"
    ls -lh "$LOG_DIR"/xau-app-*.log* 2>/dev/null | tail -5 || log_info "No log files"
}

# Main function
main() {
    echo "======================================"
    echo "XAU Log Rotation"
    echo "Started: $(date)"
    echo "======================================"
    
    setup_log_dir
    export_logs
    cleanup_large_logs
    cleanup_old_logs
    show_stats
    
    echo ""
    echo "======================================"
    log_info "Log rotation completed"
    echo "======================================"
}

# Handle command arguments
case "${1:-}" in
    clear)
        clear_container_logs
        ;;
    stats)
        setup_log_dir
        show_stats
        ;;
    *)
        main
        ;;
esac
