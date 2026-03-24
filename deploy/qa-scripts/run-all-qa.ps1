#Requires -Version 5.1
# Run all QA checks for XAU/Claw-Empire Docker deployment

param(
    [string]$ImageName = "xau-app:latest",
    [string]$ContainerName = "xau-app",
    [string]$BaseUrl = "http://localhost:8790"
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "XAU/Claw-Empire QA Check Suite" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$qaDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$exitCode = 0

# 1. Security Scan
Write-Host "`n[1/4] Running Security Scan..." -ForegroundColor Yellow
& "$qaDir\security-scan.ps1" -ImageName $ImageName
if ($LASTEXITCODE -ne 0) { $exitCode = 1 }

# 2. Environment Validation
Write-Host "`n[2/4] Validating Environment..." -ForegroundColor Yellow
& "$qaDir\validate-env.ps1"
if ($LASTEXITCODE -ne 0) { $exitCode = 1 }

# 3. Health Check
Write-Host "`n[3/4] Running Health Check..." -ForegroundColor Yellow
& "$qaDir\health-check.ps1" -ContainerName $ContainerName -HealthUrl "$BaseUrl/api/health"
if ($LASTEXITCODE -ne 0) { $exitCode = 1 }

# 4. Smoke Tests
Write-Host "`n[4/4] Running Smoke Tests..." -ForegroundColor Yellow
& "$qaDir\smoke-test.ps1" -BaseUrl $BaseUrl
if ($LASTEXITCODE -ne 0) { $exitCode = 1 }

# Final Summary
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "QA Suite Complete" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
if ($exitCode -eq 0) {
    Write-Host "All checks PASSED!" -ForegroundColor Green
} else {
    Write-Host "Some checks FAILED!" -ForegroundColor Red
}

exit $exitCode
