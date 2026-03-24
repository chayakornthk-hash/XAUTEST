# Log Rotation Script for XAU/Claw-Empire
# Team: Operations
# Date: 2026-03-24

param(
    [string]$ContainerName = "xau-app",
    [string]$LogDir = ".\logs",
    [int]$MaxSizeMB = 100,
    [int]$MaxDays = 7,
    [switch]$Clear,
    [switch]$Stats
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

# Create log directory
function Initialize-LogDir {
    if (-not (Test-Path $LogDir)) {
        Write-Info "Creating log directory: $LogDir"
        New-Item -ItemType Directory -Path $LogDir -Force | Out-Null
    }
}

# Export Docker logs
function Export-Logs {
    Write-Info "Exporting Docker logs..."
    
    $date = Get-Date -Format "yyyyMMdd_HHmmss"
    $logFile = Join-Path $LogDir "xau-app-${date}.log"
    
    try {
        docker logs $ContainerName > $logFile 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            $sizeMB = (Get-Item $logFile).Length / 1MB
            Write-Info "Logs exported: $logFile ($([math]::Round($sizeMB, 2)) MB)"
            
            # Compress if > 10MB
            if ($sizeMB -gt 10) {
                Compress-Archive -Path $logFile -DestinationPath "${logFile}.zip" -Force
                Remove-Item $logFile
                Write-Info "Compressed: ${logFile}.zip"
            }
            
            return $true
        } else {
            Write-Error "Failed to export logs"
            return $false
        }
    } catch {
        Write-Error "Failed to export logs: $_"
        return $false
    }
}

# Clean old logs
function Remove-OldLogs {
    Write-Info "Cleaning up logs older than $MaxDays days..."
    
    $cutoff = (Get-Date).AddDays(-$MaxDays)
    $logs = Get-ChildItem -Path $LogDir -Filter "xau-app-*.log*" -ErrorAction SilentlyContinue | 
        Where-Object { $_.LastWriteTime -lt $cutoff }
    
    if ($logs) {
        $count = 0
        foreach ($log in $logs) {
            Remove-Item $log.FullName -Force
            Write-Info "Deleted: $($log.Name)"
            $count++
        }
        Write-Info "Cleaned up $count old log file(s)"
    } else {
        Write-Info "No old logs to clean up"
    }
}

# Clean large logs
function Compress-LargeLogs {
    Write-Info "Checking for large log files (> ${MaxSizeMB}MB)..."
    
    $logs = Get-ChildItem -Path $LogDir -Filter "xau-app-*.log" -ErrorAction SilentlyContinue | 
        Where-Object { $_.Length -gt ($MaxSizeMB * 1MB) }
    
    if ($logs) {
        $count = 0
        foreach ($log in $logs) {
            $zipPath = "${log}.zip"
            Compress-Archive -Path $log.FullName -DestinationPath $zipPath -Force
            Remove-Item $log.FullName
            Write-Info "Compressed: $($log.Name).zip"
            $count++
        }
        Write-Info "Compressed $count large log file(s)"
    } else {
        Write-Info "No large logs to compress"
    }
}

# Clear container logs
function Clear-ContainerLogs {
    Write-Info "Clearing container logs..."
    
    try {
        # Get log path
        $logPath = docker inspect --format='{{.LogPath}}' $ContainerName 2>$null
        
        if ($logPath -and (Test-Path $logPath)) {
            Clear-Content $logPath
            Write-Info "Container logs cleared"
        } else {
            Write-Warn "Cannot access container log path"
        }
    } catch {
        Write-Error "Failed to clear logs: $_"
    }
}

# Show log stats
function Get-LogStats {
    Write-Info "Log directory statistics:"
    
    if (Test-Path $LogDir) {
        $size = (Get-ChildItem $LogDir -Recurse -ErrorAction SilentlyContinue | 
            Measure-Object -Property Length -Sum).Sum / 1MB
        Write-Info "Total size: $([math]::Round($size, 2)) MB"
        
        Write-Info "Recent log files:"
        Get-ChildItem -Path $LogDir -Filter "xau-app-*.log*" -ErrorAction SilentlyContinue | 
            Sort-Object LastWriteTime -Descending | 
            Select-Object -First 5 | 
            Format-Table Name, @{N="Size(MB)";E={"{0:N2}" -f ($_.Length/1MB)}}, LastWriteTime
    } else {
        Write-Info "Log directory does not exist"
    }
}

# Main function
function Start-LogRotation {
    Write-Host "======================================"
    Write-Host "XAU Log Rotation"
    Write-Host "Started: $(Get-Date)"
    Write-Host "======================================"
    
    Initialize-LogDir
    Export-Logs | Out-Null
    Compress-LargeLogs
    Remove-OldLogs
    Get-LogStats
    
    Write-Host ""
    Write-Host "======================================"
    Write-Info "Log rotation completed"
    Write-Host "======================================"
}

# Handle command arguments
if ($Clear) {
    Clear-ContainerLogs
} elseif ($Stats) {
    Initialize-LogDir
    Get-LogStats
} else {
    Start-LogRotation
}
