#Requires -Version 5.1
# Smoke Test Script for XAU/Claw-Empire

param(
    [string]$BaseUrl = "http://localhost:8790",
    [int]$Timeout = 30
)

Write-Host "Smoke Test - XAU/Claw-Empire" -ForegroundColor Cyan
Write-Host "Base URL: $BaseUrl"

$testsPassed = 0
$testsFailed = 0

function Test-Endpoint {
    param([string]$Name, [string]$Path, [int]$MaxTime = 10)
    
    Write-Host "Testing: $Name" -ForegroundColor Yellow
    $url = "$BaseUrl$Path"
    
    try {
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        $resp = Invoke-WebRequest -Uri $url -Method GET -TimeoutSec $MaxTime -ErrorAction Stop
        $sw.Stop()
        
        if ($resp.StatusCode -eq 200) {
            Write-Host "  [PASS] Status: 200, Time: $($sw.ElapsedMilliseconds)ms" -ForegroundColor Green
            return $true
        }
    } catch {
        Write-Host "  [FAIL] $_" -ForegroundColor Red
        return $false
    }
    return $false
}

# Run tests
if (Test-Endpoint -Name "Health Check" -Path "/api/health" -MaxTime 5) { $testsPassed++ } else { $testsFailed++ }
if (Test-Endpoint -Name "Main Page" -Path "/" -MaxTime 10) { $testsPassed++ } else { $testsFailed++ }

# Summary
Write-Host "`nTest Summary:" -ForegroundColor Cyan
Write-Host "Passed: $testsPassed" -ForegroundColor Green
Write-Host "Failed: $testsFailed" -ForegroundColor $(if($testsFailed -gt 0){'Red'}else{'Green'})

exit $testsFailed

