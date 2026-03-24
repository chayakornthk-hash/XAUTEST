# Post-Deployment Monitoring Script for XAU/Claw-Empire
# Team: Operations
# Date: 2026-03-24

param(
    [string]$HealthUrl = "http://localhost:8790/api/health",
    [int]$CheckInterval = 30
)

# Colors
$Red = "Red"
$Green = "Green"
$Yellow = "Yellow"
$Blue = "Cyan"

# Stats
$script:CheckCount = 0
$script:HealthyCount = 0
$script:UnhealthyCount = 0

Write-Host "======================================"
Write-Host "Post-Deployment Monitoring"
Write-Host "Project: XAU - AI Gold Chart Analysis"
Write-Host "Started: $(Get-Date)"
Write-Host "======================================"
Write-Host "Press Ctrl+C to stop"
Write-Host ""

# Cleanup function
function Stop-Monitoring {
    Write-Host ""
    Write-Host "======================================"
    Write-Host "Monitoring stopped"
    Write-Host "Total checks: $script:CheckCount"
    Write-Host "Healthy: $script:HealthyCount" -ForegroundColor $Green
    Write-Host "Unhealthy: $script:UnhealthyCount" -ForegroundColor $Red
    Write-Host "======================================"
    exit 0
}

# Handle Ctrl+C
$null = Register-EngineEvent -SourceIdentifier PowerShell.Exiting -Action { Stop-Monitoring }

# Check container status
function Get-ContainerStatus {
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Container Status:" -ForegroundColor $Blue
    $containers = docker ps --filter "name=xau" --format "table {{.Names}}`t{{.Status}}`t{{.Ports}}"
    if ($containers) {
        $containers
    } else {
        Write-Host "  No containers found"
    }
    Write-Host ""
}

# Check resource usage
function Get-ResourceUsage {
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Resource Usage:" -ForegroundColor $Blue
    $stats = docker stats --no-stream --format "table {{.Name}}`t{{.CPUPerc}}`t{{.MemUsage}}" 2>$null
    if ($stats) {
        $stats | Select-Object -First 5
    } else {
        Write-Host "  Cannot get stats"
    }
    Write-Host ""
}

# Health check
function Test-Health {
    try {
        $response = Invoke-WebRequest -Uri $HealthUrl -TimeoutSec 10 -ErrorAction Stop
        $script:CheckCount++
        
        if ($response.StatusCode -eq 200) {
            $script:HealthyCount++
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Health Check: OK (HTTP $($response.StatusCode))" -ForegroundColor $Green
            Write-Host "  Response: $($response.Content)"
            return $true
        } else {
            $script:UnhealthyCount++
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Health Check: FAILED (HTTP $($response.StatusCode))" -ForegroundColor $Red
            return $false
        }
    } catch {
        $script:CheckCount++
        $script:UnhealthyCount++
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Health Check: FAILED (Connection error)" -ForegroundColor $Red
        Write-Host "  Error: $_"
        return $false
    }
}

# Check recent errors
function Get-RecentErrors {
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Checking for errors..." -ForegroundColor $Blue
    try {
        $logs = docker logs xau-app --tail 20 2>&1 | Select-String -Pattern "error|fatal|exception" -CaseSensitive:$false | Select-Object -Last 5
        if ($logs) {
            $logs | ForEach-Object { Write-Host "  $_" -ForegroundColor $Red }
        } else {
            Write-Host "  No recent errors found" -ForegroundColor $Green
        }
    } catch {
        Write-Host "  Cannot retrieve logs"
    }
    Write-Host ""
}

# Main monitoring loop
$iteration = 0
Write-Host "Performing initial checks..."
Get-ContainerStatus
Get-ResourceUsage

while ($true) {
    $iteration++
    
    Write-Host "=== Check #$iteration at $(Get-Date) ===" -ForegroundColor $Yellow
    Write-Host ""
    
    Get-ContainerStatus
    Get-ResourceUsage
    Test-Health | Out-Null
    Get-RecentErrors
    
    Write-Host "--------------------------------------"
    Write-Host ""
    
    Start-Sleep -Seconds $CheckInterval
}
