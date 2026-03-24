# Backup Script for XAU/Claw-Empire SQLite Database
# Team: Operations
# Date: 2026-03-24

param(
    [string]$BackupDir = ".\backups",
    [string]$ContainerName = "xau-app",
    [string]$DbPath = "/app/data/claw-empire.sqlite",
    [int]$RetentionDays = 7,
    [Parameter(ParameterSetName = "Restore")]
    [string]$Restore,
    [Parameter(ParameterSetName = "List")]
    [switch]$List
)

# Colors
$Red = "Red"
$Green = "Green"
$Yellow = "Yellow"

function Write-Info {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor $Green
}

function Write-Warn {
    param([string]$Message)
    Write-Host "[WARN] $Message" -ForegroundColor $Yellow
}

function Write-Error {
    param([string]$Message)
    Write-Host "[ERROR] $Message" -ForegroundColor $Red
}

# Check if container is running
function Test-Container {
    $containers = docker ps --format "{{.Names}}" | Select-String "^$ContainerName$"
    if (-not $containers) {
        Write-Error "Container '$ContainerName' is not running"
        exit 1
    }
}

# Create backup directory
function Initialize-BackupDir {
    if (-not (Test-Path $BackupDir)) {
        Write-Info "Creating backup directory: $BackupDir"
        New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null
    }
}

# Perform backup
function Backup-Database {
    $date = Get-Date -Format "yyyyMMdd_HHmmss"
    $backupFile = "xau-backup-${date}.sqlite"
    $backupPath = Join-Path $BackupDir $backupFile
    
    Write-Info "Starting database backup..."
    Write-Info "Source: $ContainerName`:$DbPath"
    Write-Info "Destination: $backupPath"
    
    try {
        docker cp "${ContainerName}:${DbPath}" "$backupPath"
        
        if ($LASTEXITCODE -eq 0) {
            $size = (Get-Item $backupPath).Length / 1MB
            Write-Info "Backup completed successfully (Size: $([math]::Round($size, 2)) MB)"
            return $true
        } else {
            Write-Error "Backup failed"
            return $false
        }
    } catch {
        Write-Error "Backup failed: $_"
        return $false
    }
}

# Clean old backups
function Remove-OldBackups {
    Write-Info "Cleaning up backups older than $RetentionDays days..."
    
    $cutoff = (Get-Date).AddDays(-$RetentionDays)
    $backups = Get-ChildItem -Path $BackupDir -Filter "xau-backup-*.sqlite" -ErrorAction SilentlyContinue | 
        Where-Object { $_.LastWriteTime -lt $cutoff }
    
    if ($backups) {
        $count = 0
        foreach ($backup in $backups) {
            Remove-Item $backup.FullName -Force
            Write-Info "Deleted: $($backup.Name)"
            $count++
        }
        Write-Info "Cleaned up $count old backup(s)"
    } else {
        Write-Info "No old backups to clean up"
    }
}

# List backups
function Get-BackupList {
    Write-Info "Available backups:"
    $backups = Get-ChildItem -Path $BackupDir -Filter "xau-backup-*.sqlite" -ErrorAction SilentlyContinue | 
        Sort-Object LastWriteTime -Descending | 
        Select-Object -First 10
    
    if ($backups) {
        $backups | Format-Table Name, @{N="Size";E={"{0:N2} MB" -f ($_.Length/1MB)}}, LastWriteTime
    } else {
        Write-Info "No backups found"
    }
}

# Restore backup
function Restore-FromBackup {
    param([string]$BackupFile)
    
    if (-not (Test-Path $BackupFile)) {
        Write-Error "Backup file not found: $BackupFile"
        exit 1
    }
    
    $confirm = Read-Host "This will replace the current database. Continue? (y/n)"
    if ($confirm -ne "y") {
        Write-Info "Restore cancelled"
        exit 0
    }
    
    Write-Info "Stopping container..."
    docker stop $ContainerName
    
    Write-Info "Restoring database from: $BackupFile"
    docker cp "$BackupFile" "${ContainerName}:${DbPath}"
    
    Write-Info "Starting container..."
    docker start $ContainerName
    
    Write-Info "Restore completed"
}

# Main function
function Start-Backup {
    Write-Host "======================================"
    Write-Host "XAU Database Backup"
    Write-Host "Started: $(Get-Date)"
    Write-Host "======================================"
    
    Test-Container
    Initialize-BackupDir
    $result = Backup-Database
    Remove-OldBackups
    Get-BackupList
    
    Write-Host ""
    Write-Host "======================================"
    if ($result) {
        Write-Info "Backup process completed successfully"
        exit 0
    } else {
        Write-Error "Backup process failed"
        exit 1
    }
    Write-Host "======================================"
}

# Handle command arguments
if ($Restore) {
    Restore-FromBackup -BackupFile $Restore
} elseif ($List) {
    Initialize-BackupDir
    Get-BackupList
} else {
    Start-Backup
}
