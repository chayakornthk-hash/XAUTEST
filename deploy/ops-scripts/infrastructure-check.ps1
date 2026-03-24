# Infrastructure Readiness Check Script for XAU/Claw-Empire
# Team: Operations
# Date: 2026-03-24

param(
    [string]$ProjectPath = "."
)

# Colors
$Red = "Red"
$Green = "Green"
$Yellow = "Yellow"

# Counters
$Pass = 0
$Warn = 0
$Fail = 0

function Write-Result {
    param(
        [int]$Status,
        [string]$Message
    )
    
    switch ($Status) {
        0 { Write-Host "PASS: $Message" -ForegroundColor $Green; $script:Pass++ }
        1 { Write-Host "WARN: $Message" -ForegroundColor $Yellow; $script:Warn++ }
        2 { Write-Host "FAIL: $Message" -ForegroundColor $Red; $script:Fail++ }
    }
}

Write-Host "======================================"
Write-Host "Infrastructure Readiness Check"
Write-Host "Project: XAU - AI Gold Chart Analysis"
Write-Host "Date: $(Get-Date)"
Write-Host "======================================"
Write-Host ""

# 1. Check Docker
Write-Host "[1/8] Checking Docker installation..."
$dockerCmd = Get-Command docker -ErrorAction SilentlyContinue
if ($dockerCmd) {
    $dockerVersion = (docker --version) -replace 'Docker version ', '' -replace ',.*', ''
    Write-Result 0 "Docker installed: $dockerVersion"
} else {
    Write-Result 2 "Docker not installed"
}

# 2. Check Docker Compose
Write-Host "[2/8] Checking Docker Compose..."
$composeCmd = Get-Command docker-compose -ErrorAction SilentlyContinue
if ($composeCmd) {
    $composeVersion = (docker-compose --version) -replace 'docker-compose version ', '' -replace ',.*', ''
    Write-Result 0 "Docker Compose installed: $composeVersion"
} elseif (docker compose version 2>$null) {
    $composeVersion = (docker compose version --short)
    Write-Result 0 "Docker Compose (plugin) installed: $composeVersion"
} else {
    Write-Result 2 "Docker Compose not installed"
}

# 3. Check disk space
Write-Host "[3/8] Checking disk space..."
$drive = Get-PSDrive C
$freeGB = [math]::Round($drive.Free / 1GB, 2)
$usedPercent = [math]::Round(($drive.Used / ($drive.Used + $drive.Free)) * 100)

if ($usedPercent -lt 80) {
    Write-Result 0 "Disk usage: ${usedPercent}% (${freeGB}GB free)"
} elseif ($usedPercent -lt 90) {
    Write-Result 1 "Disk usage: ${usedPercent}% (${freeGB}GB free - consider freeing space)"
} else {
    Write-Result 2 "Disk usage: ${usedPercent}% (${freeGB}GB free - critical!)"
}

# 4. Check memory
Write-Host "[4/8] Checking memory..."
$os = Get-CimInstance Win32_OperatingSystem
$totalGB = [math]::Round($os.TotalVisibleMemorySize / 1MB, 2)
$freeGB = [math]::Round($os.FreePhysicalMemory / 1MB, 2)

if ($freeGB -gt 4) {
    Write-Result 0 "Available memory: ${freeGB}GB (recommended: 4GB+)"
} elseif ($freeGB -gt 2) {
    Write-Result 1 "Available memory: ${freeGB}GB (minimum 4GB recommended)"
} else {
    Write-Result 2 "Available memory: ${freeGB}GB (insufficient!)"
}

# 5. Check CPU cores
Write-Host "[5/8] Checking CPU..."
$cpu = Get-CimInstance Win32_Processor
$cores = $cpu.NumberOfCores

if ($cores -ge 2) {
    Write-Result 0 "CPU cores: $cores (minimum 2 required)"
} else {
    Write-Result 2 "CPU cores: $cores (minimum 2 required)"
}

# 6. Check port availability
Write-Host "[6/8] Checking port availability..."
$ports = @(80, 443, 8790)
$portCheckPass = $true

foreach ($port in $ports) {
    $connection = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue
    if ($connection) {
        Write-Host "  Port $port`: IN USE"
        $portCheckPass = $false
    } else {
        Write-Host "  Port $port`: AVAILABLE"
    }
}

if ($portCheckPass) {
    Write-Result 0 "All required ports available (80, 443, 8790)"
} else {
    Write-Result 1 "Some ports are in use (may conflict with deployment)"
}

# 7. Check environment file
Write-Host "[7/8] Checking environment configuration..."
$envPath = Join-Path $ProjectPath "deploy\.env"
if (Test-Path $envPath) {
    $content = Get-Content $envPath -Raw
    if ($content -match "OAUTH_ENCRYPTION_SECRET" -and $content -match "INBOX_WEBHOOK_SECRET") {
        Write-Result 0 "Environment file exists with required secrets"
    } else {
        Write-Result 1 "Environment file missing required secrets"
    }
} else {
    Write-Result 2 "Environment file not found (deploy\.env)"
}

# 8. Check Docker daemon and PowerShell ExecutionPolicy
Write-Host "[8/8] Checking Docker daemon and PowerShell policy..."
try {
    $null = docker info 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Result 0 "Docker daemon is running"
    } else {
        Write-Result 2 "Docker daemon is not running"
    }
} catch {
    Write-Result 2 "Docker daemon is not running"
}

# Check ExecutionPolicy
$execPolicy = Get-ExecutionPolicy
if ($execPolicy -eq "Restricted") {
    Write-Host "WARN: PowerShell ExecutionPolicy is Restricted. Run: Set-ExecutionPolicy RemoteSigned -Scope CurrentUser" -ForegroundColor $Yellow
    $script:Warn++
}

# Summary
Write-Host ""
Write-Host "======================================"
Write-Host "Summary"
Write-Host "======================================"
Write-Host "PASS: $Pass" -ForegroundColor $Green
Write-Host "WARN: $Warn" -ForegroundColor $Yellow
Write-Host "FAIL: $Fail" -ForegroundColor $Red
Write-Host ""

if ($Fail -eq 0) {
    Write-Host "Infrastructure is READY for deployment" -ForegroundColor $Green
    exit 0
} else {
    Write-Host "Infrastructure is NOT READY. Please fix FAIL items." -ForegroundColor $Red
    exit 1
}
