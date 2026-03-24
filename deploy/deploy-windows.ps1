# XAU/Claw-Empire Docker Deployment Script for Windows
# สร้างโดย: Operations Team (เทอร์โบ)
# วันที่: 2026-03-24
#
# วิธีใช้:
#   .\deploy\deploy-windows.ps1
# หรือ
#   powershell -ExecutionPolicy Bypass -File .\deploy\deploy-windows.ps1

param(
    [switch]$Production,
    [switch]$XAU,
    [switch]$BuildOnly,
    [switch]$Stop,
    [switch]$SkipHealthCheck,
    [switch]$SkipRollback,
    [int]$HealthCheckTimeout = 60,
    [string]$EnvFile = ".env.docker"
)

$ErrorActionPreference = "Stop"

# State file for rollback
$RollbackStateFile = ".deploy-rollback-state.json"

# Colors
$Green = "`e[32m"
$Yellow = "`e[33m"
$Red = "`e[31m"
$Blue = "`e[34m"
$NC = "`e[0m"

function Write-ColorOutput($Color, $Message) {
    Write-Host "$Color$Message$NC"
}

function Write-Step($Message) {
    Write-ColorOutput $Blue "→ $Message"
}

function Write-Success($Message) {
    Write-ColorOutput $Green "✓ $Message"
}

function Write-Warning($Message) {
    Write-ColorOutput $Yellow "⚠ $Message"
}

function Write-Error($Message) {
    Write-ColorOutput $Red "✗ $Message"
}

# ============================================
# Rollback Functions
# ============================================
function Save-RollbackState {
    param($ProjectName, $ComposeFile)
    
    Write-Step "บันทึกสถานะสำหรับ Rollback..."
    
    try {
        $containers = docker compose -f $ComposeFile -p $ProjectName ps -q 2>$null
        $state = @{
            timestamp = (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
            projectName = $ProjectName
            composeFile = $ComposeFile
            containers = @()
        }
        
        foreach ($containerId in $containers) {
            if ($containerId) {
                $containerInfo = docker inspect $containerId | ConvertFrom-Json
                $state.containers += @{
                    id = $containerId
                    name = $containerInfo[0].Name
                    image = $containerInfo[0].Config.Image
                    status = $containerInfo[0].State.Status
                }
            }
        }
        
        $state | ConvertTo-Json -Depth 3 | Out-File -FilePath $RollbackStateFile -Encoding UTF8
        Write-Success "บันทึกสถานะ rollback แล้ว ($RollbackStateFile)"
    } catch {
        Write-Warning "ไม่สามารถบันทึกสถานะ rollback: $_"
    }
}

function Invoke-Rollback {
    param($ProjectName, $ComposeFile)
    
    Write-Error "Deployment ล้มเหลว! กำลัง Rollback..."
    
    if (Test-Path $RollbackStateFile) {
        try {
            $state = Get-Content $RollbackStateFile | ConvertFrom-Json
            Write-Step "กำลัง rollback ไปยังสถานะก่อนหน้า..."
            
            # Stop current deployment
            docker compose -f $ComposeFile -p $ProjectName down --remove-orphans 2>$null
            
            # Restore previous containers if available
            if ($state.containers -and $state.containers.Count -gt 0) {
                Write-Step "กำลัง restart containers เดิม..."
                foreach ($container in $state.containers) {
                    if ($container.id) {
                        docker start $container.id 2>$null | Out-Null
                    }
                }
            }
            
            Write-Success "Rollback เสร็จสิ้น"
        } catch {
            Write-Error "Rollback ล้มเหลว: $_"
        } finally {
            Remove-Item $RollbackStateFile -ErrorAction SilentlyContinue
        }
    } else {
        Write-Warning "ไม่พบข้อมูล rollback state"
        # Fallback: just try to stop the deployment
        docker compose -f $ComposeFile -p $ProjectName down --remove-orphans 2>$null
    }
    
    exit 1
}

function Clear-RollbackState {
    if (Test-Path $RollbackStateFile) {
        Remove-Item $RollbackStateFile -ErrorAction SilentlyContinue
        Write-Success "ลบไฟล์ rollback state แล้ว"
    }
}

# ============================================
# Health Check Functions
# ============================================
function Test-ContainerHealth {
    param(
        $ProjectName,
        $ComposeFile,
        $Timeout = 60
    )
    
    Write-Step "ตรวจสอบ Container Health (timeout: ${Timeout}s)..."
    
    $startTime = Get-Date
    $healthy = $false
    $attempt = 0
    
    while (((Get-Date) - $startTime).TotalSeconds -lt $Timeout) {
        $attempt++
        $containers = docker compose -f $ComposeFile -p $ProjectName ps --format json 2>$null | ConvertFrom-Json
        
        $allHealthy = $true
        $runningCount = 0
        $totalCount = 0
        
        foreach ($container in $containers) {
            $totalCount++
            $containerName = $container.Name
            $containerState = $container.State
            $healthStatus = $container.Health
            
            if ($containerState -eq "running") {
                $runningCount++
            }
            
            # Check if container has health check
            if ($healthStatus -and $healthStatus -ne "") {
                if ($healthStatus -ne "healthy") {
                    $allHealthy = $false
                }
            } elseif ($containerState -ne "running") {
                $allHealthy = $false
            }
        }
        
        if ($totalCount -gt 0 -and $runningCount -eq $totalCount -and $allHealthy) {
            $healthy = $true
            break
        }
        
        Write-Host "  รอบที่ $attempt - Containers ทำงาน: $runningCount/$totalCount" -NoNewline
        if (-not $allHealthy) {
            Write-Host " (รอ health check...)" -ForegroundColor Yellow
        } else {
            Write-Host ""
        }
        
        Start-Sleep -Seconds 3
    }
    
    if ($healthy) {
        Write-Success "ทุก containers ทำงานปกติและ healthy"
        return $true
    } else {
        Write-Error "Health check ล้มเหลวหลังจากรอ ${Timeout} วินาที"
        return $false
    }
}

function Test-EndpointHealth {
    param(
        $Url,
        $Timeout = 30
    )
    
    Write-Step "ตรวจสอบ Health Endpoint: $Url"
    
    try {
        $response = Invoke-WebRequest -Uri $Url -Method GET -TimeoutSec $Timeout -UseBasicParsing
        if ($response.StatusCode -eq 200) {
            Write-Success "Health endpoint ตอบสนองปกติ (HTTP 200)"
            return $true
        } else {
            Write-Error "Health endpoint ตอบสนองด้วย HTTP $($response.StatusCode)"
            return $false
        }
    } catch {
        Write-Error "ไม่สามารถเชื่อมต่อ health endpoint: $_"
        return $false
    }
}

# ============================================
# Main Script
# ============================================
Write-Host ""
Write-ColorOutput $Green "=== XAU/Claw-Empire Docker Deployment (Windows) ==="
Write-Host ""

# Check Docker availability
Write-Step "ตรวจสอบ Docker..."
try {
    $dockerVersion = docker --version 2>$null
    if ($LASTEXITCODE -ne 0) { throw }
    Write-Success "Docker found: $dockerVersion"
} catch {
    Write-Error "Docker ไม่พบในระบบ"
    Write-Host "กรุณาติดตั้ง Docker Desktop สำหรับ Windows ก่อน:"
    Write-Host "  https://docs.docker.com/desktop/install/windows-install/"
    exit 1
}

try {
    $composeVersion = docker compose version 2>$null
    if ($LASTEXITCODE -ne 0) { throw }
    Write-Success "Docker Compose found: $composeVersion"
} catch {
    Write-Error "Docker Compose ไม่พร้อมใช้งาน"
    exit 1
}

# Check WSL2 status
Write-Step "ตรวจสอบ WSL2..."
try {
    $wslInfo = wsl --status 2>$null
    Write-Success "WSL2 พร้อมใช้งาน"
} catch {
    Write-Warning "WSL2 อาจไม่ได้เปิดใช้งาน (แนะนำให้เปิดใช้ WSL2 backend)"
}

# Determine deployment mode
$ComposeFile = "docker-compose.yml"
$ProjectName = "claw-empire"
$HealthCheckUrl = "http://localhost:8790/api/health"

if ($Production) {
    $ComposeFile = "deploy/docker-compose.prod.yml"
    $ProjectName = "xau-prod"
    $HealthCheckUrl = "http://localhost:8790/api/health"
    Write-ColorOutput $Yellow "→ โหมด: Production"
} elseif ($XAU) {
    $ComposeFile = "apps/xau/docker-compose.xau.yml"
    $ProjectName = "xau-dev"
    $HealthCheckUrl = "http://localhost:8000/health"
    Write-ColorOutput $Yellow "→ โหมด: XAU Development"
} else {
    Write-ColorOutput $Yellow "→ โหมด: Development (ค่าเริ่มต้น)"
}

# Check if compose file exists
if (-not (Test-Path $ComposeFile)) {
    Write-Error "ไม่พบไฟล์: $ComposeFile"
    exit 1
}
Write-Success "พบไฟล์ compose: $ComposeFile"

# Stop services if requested
if ($Stop) {
    Write-Step "กำลังหยุด services..."
    docker compose -f $ComposeFile -p $ProjectName down --remove-orphans
    Write-Success "Services หยุดแล้ว"
    Clear-RollbackState
    exit 0
}

# Check .env.docker exists for default mode
if ((-not $Production) -and (-not $XAU)) {
    if (-not (Test-Path $EnvFile)) {
        Write-Error "ไม่พบไฟล์ $EnvFile"
        Write-Host "กรุณาสร้างไฟล์ $EnvFile จาก .env.example"
        exit 1
    }
    Write-Success "พบไฟล์ environment: $EnvFile"
}

# Save rollback state before deployment
if (-not $SkipRollback) {
    Save-RollbackState -ProjectName $ProjectName -ComposeFile $ComposeFile
}

# Build and deploy
Write-Step "กำลัง build Docker images..."
try {
    docker compose -f $ComposeFile -p $ProjectName build --no-cache
    Write-Success "Build เสร็จสิ้น"
} catch {
    if (-not $SkipRollback) { Invoke-Rollback -ProjectName $ProjectName -ComposeFile $ComposeFile }
    exit 1
}

if ($BuildOnly) {
    Write-Success "Build เสร็จสิ้น (ไม่ได้เริ่ม services)"
    Clear-RollbackState
    exit 0
}

Write-Step "กำลังเริ่ม services..."
try {
    docker compose -f $ComposeFile -p $ProjectName up -d
    Write-Success "Services เริ่มทำงานแล้ว"
} catch {
    if (-not $SkipRollback) { Invoke-Rollback -ProjectName $ProjectName -ComposeFile $ComposeFile }
    exit 1
}

# Health Check
$deploymentSuccess = $true

if (-not $SkipHealthCheck) {
    Write-Host ""
    Write-ColorOutput $Blue "=== Health Check Phase ==="
    
    # Check container health
    $containerHealthy = Test-ContainerHealth -ProjectName $ProjectName -ComposeFile $ComposeFile -Timeout $HealthCheckTimeout
    
    if (-not $containerHealthy) {
        $deploymentSuccess = $false
    }
    
    # Check endpoint health (with delay for services to start)
    if ($deploymentSuccess) {
        Write-Step "รอให้ services พร้อมรับ request (5 วินาที)..."
        Start-Sleep -Seconds 5
        
        $endpointHealthy = Test-EndpointHealth -Url $HealthCheckUrl -Timeout 30
        
        if (-not $endpointHealthy) {
            Write-Warning "Health endpoint ไม่พร้อมใช้งาน แต่ containers ทำงานปกติ"
        }
    }
} else {
    Write-Warning "ข้าม health check (ตามคำขอ)"
}

# Final status
Write-Host ""
if ($deploymentSuccess) {
    Clear-RollbackState
    Write-ColorOutput $Green "=== Deploy เสร็จสิ้น! ==="
    Write-Host ""
    
    # Show status
    Write-Host "Services ที่กำลังทำงาน:"
    docker compose -f $ComposeFile -p $ProjectName ps
    
    Write-Host ""
    Write-Host "Logs:"
    Write-Host "  docker compose -f $ComposeFile -p $ProjectName logs -f"
    Write-Host ""
    
    if ($Production) {
        Write-Host "URLs:"
        Write-Host "  - Application: http://localhost:8790"
        Write-Host "  - Health Check: http://localhost:8790/api/health"
    } elseif ($XAU) {
        Write-Host "URLs:"
        Write-Host "  - Frontend: http://localhost:5173"
        Write-Host "  - Backend API: http://localhost:8000"
        Write-Host "  - Health Check: http://localhost:8000/health"
        Write-Host "  - Redis: localhost:6379"
    } else {
        Write-Host "URLs:"
        Write-Host "  - Application: http://localhost:8790"
        Write-Host "  - Health Check: http://localhost:8790/api/health"
    }
    
    Write-Host ""
    Write-Success "Deployment Complete!"
    exit 0
} else {
    if (-not $SkipRollback) {
        Invoke-Rollback -ProjectName $ProjectName -ComposeFile $ComposeFile
    } else {
        Write-Error "Deployment มีปัญหา แต่ rollback ถูกปิดใช้งาน"
        exit 1
    }
}
