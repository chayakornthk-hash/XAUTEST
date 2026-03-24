#Requires -Version 5.1
<#
.SYNOPSIS
    Docker Security Scan Script for XAU/Claw-Empire
.DESCRIPTION
    Run security scan on Docker image using Trivy and Dive
.PARAMETER ImageName
    Docker image name to scan
.PARAMETER FailOnHigh
    Fail if High severity vulnerabilities found
.PARAMETER FailOnMedium
    Fail if Medium severity vulnerabilities found
.EXAMPLE
    .\security-scan.ps1 -ImageName "xau-app:latest"
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$ImageName,
    [switch]$FailOnHigh,
    [switch]$FailOnMedium
)

$ErrorActionPreference = "Stop"
$exitCode = 0

function Write-Header {
    param([string]$Text)
    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host $Text -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
}

Write-Header "Docker Security Scan Report"
Write-Host "Image: $ImageName"
Write-Host "Date: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"

# Check if image exists
$imageExists = docker images -q $ImageName 2>$null
if (-not $imageExists) {
    Write-Host "Error: Image '$ImageName' not found!" -ForegroundColor Red
    exit 1
}
Write-Host "Image found" -ForegroundColor Green

# Trivy Vulnerability Scan
Write-Header "Trivy Vulnerability Scan"

$trivyInstalled = Get-Command trivy -ErrorAction SilentlyContinue
$vulnResults = @{ Critical = 0; High = 0; Medium = 0; Low = 0 }

if ($trivyInstalled) {
    Write-Host "Running Trivy scan..." -ForegroundColor Cyan
    try {
        $scanResult = trivy image --severity CRITICAL,HIGH,MEDIUM,LOW --exit-code 0 $ImageName 2>&1
        Write-Host $scanResult
        
        # Parse results
        if ($scanResult -match "Total: (\d+) \\(CRITICAL: (\d+), HIGH: (\d+), MEDIUM: (\d+), LOW: (\d+)\)") {
            $vulnResults.Critical = [int]$matches[2]
            $vulnResults.High = [int]$matches[3]
            $vulnResults.Medium = [int]$matches[4]
            $vulnResults.Low = [int]$matches[5]
        }
    } catch {
        Write-Host "Trivy scan warning: $_" -ForegroundColor Yellow
    }
} else {
    Write-Host "Trivy not found. Install from: https://aquasecurity.github.io/trivy" -ForegroundColor Yellow
    Write-Host "Alternative: docker scout cves $ImageName" -ForegroundColor Yellow
}

# Display results
Write-Host "`nVulnerability Summary:" -ForegroundColor Yellow
Write-Host "  Critical: $($vulnResults.Critical)" -ForegroundColor $(if($vulnResults.Critical -gt 0){'Red'}else{'Green'})
Write-Host "  High: $($vulnResults.High)" -ForegroundColor $(if($vulnResults.High -gt 0){'Red'}else{'Green'})
Write-Host "  Medium: $($vulnResults.Medium)" -ForegroundColor $(if($vulnResults.Medium -gt 0){'Yellow'}else{'Green'})
Write-Host "  Low: $($vulnResults.Low)" -ForegroundColor Green

# Check pass/fail
if ($vulnResults.Critical -gt 0) { 
    Write-Host "FAIL: Critical vulnerabilities found!" -ForegroundColor Red
    $exitCode = 1 
}
if ($FailOnHigh -and $vulnResults.High -gt 0) { 
    Write-Host "FAIL: High vulnerabilities found!" -ForegroundColor Red
    $exitCode = 1 
}
if ($FailOnMedium -and $vulnResults.Medium -gt 0) { 
    $exitCode = 1 
}

# Dive Image Analysis
Write-Header "Dive Image Analysis"

$diveInstalled = Get-Command dive -ErrorAction SilentlyContinue
if ($diveInstalled) {
    Write-Host "Running Dive analysis..." -ForegroundColor Cyan
    try {
        dive $ImageName --ci 2>&1 | ForEach-Object { Write-Host $_ }
    } catch {
        Write-Host "Dive analysis warning: $_" -ForegroundColor Yellow
    }
} else {
    Write-Host "Dive not found. Install from: https://github.com/wagoodman/dive" -ForegroundColor Yellow
}

# Summary
Write-Header "Security Scan Summary"
if ($exitCode -eq 0) {
    Write-Host "Status: PASSED" -ForegroundColor Green
} else {
    Write-Host "Status: FAILED" -ForegroundColor Red
}

exit $exitCode
