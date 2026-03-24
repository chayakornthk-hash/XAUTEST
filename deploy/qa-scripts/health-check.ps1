#Requires -Version 5.1
# Container Health Check Script for XAU/Claw-Empire

param(
    [Parameter(Mandatory = $true)]
    [string]$ContainerName,
    [string]$HealthUrl = "http://localhost:8790/api/health",
    [int]$Timeout = 60
)

$ErrorActionPreference = "Stop"

Write-Host "Container Health Check" -ForegroundColor Cyan
Write-Host "Container: $ContainerName"
Write-Host "Health URL: $HealthUrl"

# Check container status
$container = docker ps --filter "name=$ContainerName" --format "{{.Status}}" 2>$null
if (-not $container) {
    Write-Host "ERROR: Container not running!" -ForegroundColor Red
    exit 1
}
Write-Host "Container status: $container" -ForegroundColor Green

# Check health endpoint
$startTime = Get-Date
$passed = $false
while (((Get-Date) - $startTime).TotalSeconds -lt $Timeout) {
    try {
        $resp = Invoke-WebRequest -Uri $HealthUrl -Method GET -TimeoutSec 5 -ErrorAction Stop
        if ($resp.StatusCode -eq 200) {
            Write-Host "Health check PASSED (200 OK)" -ForegroundColor Green
            $passed = $true
            break
        }
    } catch {
        Write-Host "Waiting... ($([math]::Round(((Get-Date) - $startTime).TotalSeconds))s)" -ForegroundColor Yellow
        Start-Sleep -Seconds 5
    }
}

if (-not $passed) {
    Write-Host "ERROR: Health check failed after ${Timeout}s" -ForegroundColor Red
    exit 1
}

# Check logs for errors
$logs = docker logs --tail 30 $ContainerName 2>&1
$errors = $logs | Select-String -Pattern "error|Error|ERROR|fatal|Fatal|FATAL"
if ($errors) {
    Write-Host "WARNING: Errors found in logs:" -ForegroundColor Yellow
    $errors | Select-Object -First 5 | ForEach-Object { Write-Host "  $_" -ForegroundColor Red }
} else {
    Write-Host "No errors found in recent logs" -ForegroundColor Green
}

Write-Host "`nHealth check completed!" -ForegroundColor Green

