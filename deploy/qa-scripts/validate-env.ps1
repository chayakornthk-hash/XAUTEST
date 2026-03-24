#Requires -Version 5.1
# Environment Variables Validation Script

param(
    [string]$EnvFile = ".env.docker",
    [switch]$Strict
)

Write-Host "Environment Variables Validation" -ForegroundColor Cyan

# Required variables
$required = @("OAUTH_ENCRYPTION_SECRET", "INBOX_WEBHOOK_SECRET")
$optional = @("API_AUTH_TOKEN", "ALLOWED_ORIGINS", "OPENAI_API_KEY")

# Load from file if exists
if (Test-Path $EnvFile) {
    Write-Host "Loading from $EnvFile"
    Get-Content $EnvFile | ForEach-Object {
        if ($_ -match "^([^#][^=]+)=(.*)$") {
            $key = $matches[1].Trim()
            $val = $matches[2].Trim() -replace '^[""'']|[""'']$'
            [Environment]::SetEnvironmentVariable($key, $val, "Process")
        }
    }
}

$exitCode = 0

# Check required
Write-Host "`nRequired Variables:" -ForegroundColor Yellow
foreach ($var in $required) {
    $value = [Environment]::GetEnvironmentVariable($var)
    if ($value) {
        Write-Host "  [OK] $var is set" -ForegroundColor Green
    } else {
        Write-Host "  [MISSING] $var is NOT set!" -ForegroundColor Red
        $exitCode = 1
    }
}

# Check optional
Write-Host "`nOptional Variables:" -ForegroundColor Yellow
foreach ($var in $optional) {
    $value = [Environment]::GetEnvironmentVariable($var)
    if ($value) {
        Write-Host "  [SET] $var" -ForegroundColor Green
    } else {
        Write-Host "  [NOT SET] $var (optional)" -ForegroundColor Gray
    }
}

if ($exitCode -eq 0) {
    Write-Host "`nValidation PASSED!" -ForegroundColor Green
} else {
    Write-Host "`nValidation FAILED!" -ForegroundColor Red
}

exit $exitCode

