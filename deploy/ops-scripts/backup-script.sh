#!/bin/bash
# Backup Script for XAU/Claw-Empire SQLite Database
# Team: Operations
# Date: 2026-03-24

set -e

# Configuration
BACKUP_DIR="${BACKUP_DIR:-./backups}"
CONTAINER_NAME="${CONTAINER_NAME:-xau-app}"
DB_PATH="/app/data/claw-empire.sqlite"
RETENTION_DAYS=7
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="xau-backup-${DATE}.sqlite"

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

# Check if container is running
check_container() {
    if ! docker ps --format "{{.Names}}" | grep -q "^${CONTAINER_NAME}$"; then
        log_error "Container '$CONTAINER_NAME' is not running"
        exit 1
    fi
}

# Create backup directory
setup_backup_dir() {
    if [ ! -d "$BACKUP_DIR" ]; then
        log_info "Creating backup directory: $BACKUP_DIR"
        mkdir -p "$BACKUP_DIR"
    fi
}

# Perform backup
backup_database() {
    local backup_path="${BACKUP_DIR}/${BACKUP_FILE}"
    
    log_info "Starting database backup..."
    log_info "Source: $CONTAINER_NAME:$DB_PATH"
    log_info "Destination: $backup_path"
    
    # Copy database from container
    docker cp "${CONTAINER_NAME}:${DB_PATH}" "$backup_path"
    
    if [ $? -eq 0 ]; then
        # Get file size
        local size=$(du -h "$backup_path" | cut -f1)
        log_info "Backup completed successfully (Size: $size)"
        
        # Verify backup integrity
        if sqlite3 "$backup_path" "PRAGMA integrity_check;" | grep -q "ok"; then
            log_info "Backup integrity verified"
        else
            log_warn "Backup integrity check failed"
        fi
        
        return 0
    else
        log_error "Backup failed"
        return 1
    fi
}

# Clean old backups
cleanup_old_backups() {
    log_info "Cleaning up backups older than $RETENTION_DAYS days..."
    
    local deleted=0
    while IFS= read -r file; do
        if [ -n "$file" ]; then
            rm -f "$file"
            ((deleted++))
            log_info "Deleted: $file"
        fi
    done < <(find "$BACKUP_DIR" -name "xau-backup-*.sqlite" -mtime +$RETENTION_DAYS)
    
    if [ $deleted -eq 0 ]; then
        log_info "No old backups to clean up"
    else
        log_info "Cleaned up $deleted old backup(s)"
    fi
}

# List backups
list_backups() {
    log_info "Available backups:"
    ls -lh "$BACKUP_DIR"/xau-backup-*.sqlite 2>/dev/null | tail -10 || log_info "No backups found"
}

# Main function
main() {
    echo "======================================"
    echo "XAU Database Backup"
    echo "Started: $(date)"
    echo "======================================"
    
    check_container
    setup_backup_dir
    backup_database
    local result=$?
    cleanup_old_backups
    list_backups
    
    echo ""
    echo "======================================"
    if [ $result -eq 0 ]; then
        log_info "Backup process completed successfully"
    else
        log_error "Backup process failed"
    fi
    echo "======================================"
    
    exit $result
}

# Restore function (manual usage)
restore_backup() {
    local backup_file="$1"
    
    if [ -z "$backup_file" ]; then
        log_error "Usage: $0 restore <backup-file>"
        list_backups
        exit 1
    fi
    
    if [ ! -f "$backup_file" ]; then
        log_error "Backup file not found: $backup_file"
        exit 1
    fi
    
    log_warn "This will replace the current database. Continue? (y/n)"
    read -r confirm
    if [ "$confirm" != "y" ]; then
        log_info "Restore cancelled"
        exit 0
    fi
    
    log_info "Stopping container..."
    docker stop "$CONTAINER_NAME"
    
    log_info "Restoring database from: $backup_file"
    docker cp "$backup_file" "${CONTAINER_NAME}:${DB_PATH}"
    
    log_info "Starting container..."
    docker start "$CONTAINER_NAME"
    
    log_info "Restore completed"
}

# Handle command arguments
case "${1:-}" in
    restore)
        restore_backup "$2"
        ;;
    list)
        setup_backup_dir
        list_backups
        ;;
    *)
        main
        ;;
esac
