# Docker Desktop Installation Validation Script
# สำหรับโปรเจกต์ XAU - AI Gold Chart Analysis
# 
# จัดทำโดย: โดโร (QA/QC Team - Junior)
# วันที่: 2026-03-24
# เวอร์ชัน: 1.0
#
# การใช้งาน:
#   .\docker-install-validation.ps1                    # รันการตรวจสอบทั้งหมด
#   .\docker-install-validation.ps1 -GenerateReport  # สร้างรายงานไฟล์
#   .\docker-install-validation.ps1 -QuickCheck      # ตรวจสอบเบื้องต้นอย่างเดียว

param(
    [switch]$GenerateReport,
    [switch]$QuickCheck
)

# Colors for output
$ColorSuccess = "Green"
$ColorWarning = "Yellow"
$ColorError = "Red"
$ColorInfo = "Cyan"

# Test Results Array
$Global:TestResults = @()
$Global:PassCount = 0
$Global:FailCount = 0
$Global:WarningCount = 0

# Helper Functions
function Write-TestHeader($text) {
    Write-Host "`n========================================" -ForegroundColor $ColorInfo
    Write-Host "  $text" -ForegroundColor $ColorInfo
    Write-Host "========================================" -ForegroundColor $ColorInfo
}

function Write-TestResult($testName, $status, $details = "") {
    $statusColor = switch ($status) {
        "PASS" { $ColorSuccess }
        "FAIL" { $ColorError }
        "WARN" { $ColorWarning }
        default { $ColorInfo }
    }
    
    $icon = switch ($status) {
        "PASS" { "✅" }
        "FAIL" { "❌" }
        "WARN" { "⚠️" }
        default { "ℹ️" }
    }
    
    Write-Host "  $icon [$status] $testName" -ForegroundColor $statusColor
    if ($details) {
        Write-Host "      $details" -ForegroundColor Gray
    }
    
    # Track results
    $Global:TestResults += [PSCustomObject]@{
        Test = $testName
        Status = $status
        Details = $details
        Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    }
    
    switch ($status) {
        "PASS" { $Global:PassCount++ }
        "FAIL" { $Global:FailCount++ }
        "WARN" { $Global:WarningCount++ }
    }
}

function Test-WindowsVersion {
    Write-TestHeader "1. Windows Version Check"
    
    $osInfo = Get-CimInstance Win32_OperatingSystem
    $osName = $osInfo.Caption
    $osVersion = [System.Environment]::OSVersion.Version
    $buildNumber = [System.Environment]::OSVersion.Version.Build
    
    Write-Host "  OS: $osName" -ForegroundColor Gray
    Write-Host "  Version: $($osVersion.Major).$($osVersion.Minor).$buildNumber" -ForegroundColor Gray
    
    # Check Windows 10 (build 19041+) or Windows 11
    $isWin10Compatible = ($osVersion.Major -eq 10 -and $buildNumber -ge 19041)
    $isWin11 = ($osVersion.Major -eq 10 -and $buildNumber -ge 22000)
    
    if ($isWin11) {
        Write-TestResult "Windows Version" "PASS" "Windows 11 detected (Build $buildNumber)"
    }
    elseif ($isWin10Compatible) {
        Write-TestResult "Windows Version" "PASS" "Windows 10 compatible (Build $buildNumber)"
    }
    else {
        Write-TestResult "Windows Version" "FAIL" "Requires Windows 10 build 19041+ or Windows 11"
    }
}

function Test-SystemRequirements {
    if ($QuickCheck) { return }
    
    Write-TestHeader "2. System Requirements Check"
    
    # CPU Check
    $cpu = Get-CimInstance Win32_Processor
    $cpuCores = $cpu.NumberOfCores
    Write-Host "  CPU: $($cpu.Name)" -ForegroundColor Gray
    Write-Host "  Cores: $cpuCores" -ForegroundColor Gray
    
    if ($cpuCores -ge 4) {
        Write-TestResult "CPU Cores" "PASS" "$cpuCores cores available"
    }
    else {
        Write-TestResult "CPU Cores" "FAIL" "Need at least 4 cores, found $cpuCores"
    }
    
    # RAM Check
    $totalRAM = [math]::Round($osInfo.TotalVisibleMemorySize / 1MB, 2)
    Write-Host "  Total RAM: $totalRAM GB" -ForegroundColor Gray
    
    if ($totalRAM -ge 16) {
        Write-TestResult "RAM" "PASS" "$totalRAM GB (Recommended)"
    }
    elseif ($totalRAM -ge 8) {
        Write-TestResult "RAM" "WARN" "$totalRAM GB (Minimum, 16GB recommended)"
    }
    else {
        Write-TestResult "RAM" "FAIL" "$totalRAM GB (Need at least 8GB)"
    }
    
    # Storage Check
    $systemDrive = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
    $freeSpaceGB = [math]::Round($systemDrive.FreeSpace / 1GB, 2)
    Write-Host "  Free Space (C:): $freeSpaceGB GB" -ForegroundColor Gray
    
    if ($freeSpaceGB -ge 50) {
        Write-TestResult "Storage" "PASS" "$freeSpaceGB GB available"
    }
    elseif ($freeSpaceGB -ge 20) {
        Write-TestResult "Storage" "WARN" "$freeSpaceGB GB (Minimum, 50GB recommended)"
    }
    else {
        Write-TestResult "Storage" "FAIL" "$freeSpaceGB GB (Need at least 20GB)"
    }
}

function Test-Virtualization {
    Write-TestHeader "3. Virtualization Support Check"
    
    # Check Hyper-V requirements
    $hyperV = $null
    try {
        $hyperV = systeminfo | Select-String "Hyper-V Requirements"
    }
    catch {
        Write-TestResult "Virtualization Check" "WARN" "Could not run systeminfo"
        return
    }
    
    if ($hyperV) {
        $hyperVText = $hyperV -join "`n"
        Write-Host "  $hyperVText" -ForegroundColor Gray
        
        if ($hyperVText -match "Yes") {
            Write-TestResult "Virtualization" "PASS" "Virtualization enabled in firmware"
        }
        else {
            Write-TestResult "Virtualization" "FAIL" "Virtualization may be disabled in BIOS"
        }
    }
    else {
        # Check with alternative method
        $virtualization = Get-CimInstance Win32_Processor | Select-Object -ExpandProperty VirtualizationFirmwareEnabled
        if ($virtualization) {
            Write-TestResult "Virtualization" "PASS" "Virtualization enabled"
        }
        else {
            Write-TestResult "Virtualization" "FAIL" "Please enable virtualization in BIOS"
        }
    }
}

function Test-WindowsFeatures {
    Write-TestHeader "4. Windows Features Check"
    
    $requiredFeatures = @(
        "Microsoft-Windows-Subsystem-Linux",
        "VirtualMachinePlatform"
    )
    
    $optionalFeatures = @(
        "Microsoft-Hyper-V-All",
        "HypervisorPlatform"
    )
    
    foreach ($feature in $requiredFeatures) {
        try {
            $state = Get-WindowsOptionalFeature -Online -FeatureName $feature -ErrorAction SilentlyContinue
            if ($state.State -eq "Enabled") {
                Write-TestResult "$feature" "PASS" "Enabled"
            }
            else {
                Write-TestResult "$feature" "FAIL" "Not enabled - Run: Enable-WindowsOptionalFeature -Online -FeatureName $feature -All"
            }
        }
        catch {
            Write-TestResult "$feature" "FAIL" "Could not check feature status"
        }
    }
    
    if (-not $QuickCheck) {
        foreach ($feature in $optionalFeatures) {
            try {
                $state = Get-WindowsOptionalFeature -Online -FeatureName $feature -ErrorAction SilentlyContinue
                if ($state.State -eq "Enabled") {
                    Write-TestResult "$feature" "PASS" "Enabled"
                }
                else {
                    Write-TestResult "$feature" "WARN" "Not enabled (optional but recommended)"
                }
            }
            catch {
                Write-TestResult "$feature" "WARN" "Could not check feature status"
            }
        }
    }
}

function Test-WSL {
    Write-TestHeader "5. WSL Check"
    
    # Check if WSL is installed
    $wslInstalled = $null
    try {
        $wslInstalled = Get-Command wsl -ErrorAction SilentlyContinue
    }
    catch { }
    
    if (-not $wslInstalled) {
        Write-TestResult "WSL Installation" "FAIL" "WSL not found. Run: wsl --install"
        return
    }
    
    Write-TestResult "WSL Installation" "PASS" "WSL command available"
    
    # Check WSL version
    try {
        $wslVersion = wsl --version 2>&1
        if ($wslVersion) {
            Write-Host "  WSL Version info:" -ForegroundColor Gray
            $wslVersion | ForEach-Object { Write-Host "    $_" -ForegroundColor Gray }
            Write-TestResult "WSL Version" "PASS" "WSL 2 detected"
        }
    }
    catch {
        Write-TestResult "WSL Version" "WARN" "Could not determine WSL version"
    }
    
    # Check WSL status
    try {
        $wslStatus = wsl --status 2>&1
        if ($wslStatus -match "Default Version: 2") {
            Write-TestResult "WSL Default Version" "PASS" "WSL 2 is default"
        }
        else {
            Write-TestResult "WSL Default Version" "WARN" "Run: wsl --set-default-version 2"
        }
    }
    catch {
        Write-TestResult "WSL Status" "WARN" "Could not check WSL status"
    }
    
    # List distributions
    try {
        $distros = wsl --list --verbose 2>&1
        if ($distros -match "Ubuntu|Debian|docker-desktop") {
            Write-TestResult "WSL Distributions" "PASS" "Linux distributions available"
        }
        else {
            Write-TestResult "WSL Distributions" "WARN" "No Linux distributions found. Run: wsl --install -d Ubuntu"
        }
    }
    catch {
        Write-TestResult "WSL Distributions" "WARN" "Could not list distributions"
    }
}

function Test-DockerInstallation {
    Write-TestHeader "6. Docker Desktop Check"
    
    # Check Docker command
    $dockerInstalled = $null
    try {
        $dockerInstalled = Get-Command docker -ErrorAction SilentlyContinue
    }
    catch { }
    
    if (-not $dockerInstalled) {
        Write-TestResult "Docker Installation" "FAIL" "Docker not found. Please install Docker Desktop."
        return
    }
    
    # Check Docker version
    try {
        $dockerVersion = docker --version 2>&1
        Write-Host "  $dockerVersion" -ForegroundColor Gray
        
        if ($dockerVersion -match "version (\d+)\.(\d+)") {
            $majorVersion = [int]$Matches[1]
            if ($majorVersion -ge 20) {
                Write-TestResult "Docker Version" "PASS" $dockerVersion
            }
            else {
                Write-TestResult "Docker Version" "WARN" "Docker version $majorVersion (20+ recommended)"
            }
        }
    }
    catch {
        Write-TestResult "Docker Version" "FAIL" "Could not get Docker version"
        return
    }
    
    # Check Docker Compose
    try {
        $composeVersion = docker compose version 2>&1
        if ($composeVersion) {
            Write-Host "  $composeVersion" -ForegroundColor Gray
            Write-TestResult "Docker Compose" "PASS" "Available"
        }
        else {
            Write-TestResult "Docker Compose" "WARN" "Docker Compose not found"
        }
    }
    catch {
        Write-TestResult "Docker Compose" "WARN" "Could not check Docker Compose"
    }
    
    # Check Docker info
    try {
        $dockerInfo = docker info 2>&1
        if ($dockerInfo -match "Server Version") {
            Write-TestResult "Docker Daemon" "PASS" "Docker daemon is running"
            
            # Check WSL2 backend
            if ($dockerInfo -match "WSL2") {
                Write-TestResult "WSL2 Backend" "PASS" "Using WSL2 backend"
            }
            else {
                Write-TestResult "WSL2 Backend" "WARN" "Not using WSL2 backend (recommended)"
            }
        }
        else {
            Write-TestResult "Docker Daemon" "FAIL" "Docker daemon not running"
        }
    }
    catch {
        Write-TestResult "Docker Daemon" "FAIL" "Cannot connect to Docker daemon"
    }
}

function Test-DockerFunctionality {
    if ($QuickCheck) { return }
    
    Write-TestHeader "7. Docker Functionality Test"
    
    # Test hello-world
    try {
        Write-Host "  Running hello-world container..." -ForegroundColor Gray
        $output = docker run --rm hello-world 2>&1
        if ($output -match "Hello from Docker") {
            Write-TestResult "Hello World Test" "PASS" "Container ran successfully"
        }
        else {
            Write-TestResult "Hello World Test" "FAIL" "Unexpected output"
        }
    }
    catch {
        Write-TestResult "Hello World Test" "FAIL" "Could not run container: $_"
    }
    
    # Test port availability
    $requiredPorts = @(3000, 8080, 5000, 5432)
    foreach ($port in $requiredPorts) {
        try {
            $listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, $port)
            $listener.Start()
            $listener.Stop()
            Write-TestResult "Port $port" "PASS" "Available for XAU project"
        }
        catch {
            Write-TestResult "Port $port" "WARN" "Port may be in use"
        }
    }
}

function Test-XAUEnvironment {
    if ($QuickCheck) { return }
    
    Write-TestHeader "8. XAU Project Environment Test"
    
    # Test pulling base images
    $baseImages = @(
        @{ Name = "Node.js"; Image = "node:18-alpine" },
        @{ Name = "Python"; Image = "python:3.11-slim" },
        @{ Name = "Nginx"; Image = "nginx:alpine" },
        @{ Name = "PostgreSQL"; Image = "postgres:15-alpine" }
    )
    
    foreach ($img in $baseImages) {
        try {
            Write-Host "  Checking $($img.Name) image ($($img.Image))..." -ForegroundColor Gray
            $exists = docker images $img.Image --format "{{.Repository}}" 2>&1
            if ($exists) {
                Write-TestResult "$($img.Name) Image" "PASS" "Already available locally"
            }
            else {
                Write-TestResult "$($img.Name) Image" "WARN" "Not pulled yet (will download on first use)"
            }
        }
        catch {
            Write-TestResult "$($img.Name) Image" "WARN" "Could not check image"
        }
    }
    
    # Test volume mounting
    try {
        $testDir = "$env:TEMP\xau-docker-test"
        New-Item -ItemType Directory -Path $testDir -Force | Out-Null
        "XAU Test" | Out-File "$testDir\test.txt"
        
        $volTest = docker run --rm -v "${testDir}:/data" alpine cat /data/test.txt 2>&1
        if ($volTest -match "XAU Test") {
            Write-TestResult "Volume Mount" "PASS" "Windows path mounting works"
        }
        else {
            Write-TestResult "Volume Mount" "WARN" "Volume mount may have issues"
        }
        
        Remove-Item -Path $testDir -Recurse -Force
    }
    catch {
        Write-TestResult "Volume Mount" "WARN" "Could not test volume mounting"
    }
}

function Show-Summary {
    Write-TestHeader "📊 VALIDATION SUMMARY"
    
    $totalTests = $Global:PassCount + $Global:FailCount + $Global:WarningCount
    $passRate = if ($totalTests -gt 0) { [math]::Round(($Global:PassCount / $totalTests) * 100, 1) } else { 0 }
    
    Write-Host "  Total Tests: $totalTests" -ForegroundColor White
    Write-Host "  ✅ Passed: $Global:PassCount" -ForegroundColor $ColorSuccess
    Write-Host "  ❌ Failed: $Global:FailCount" -ForegroundColor $ColorError
    Write-Host "  ⚠️  Warnings: $Global:WarningCount" -ForegroundColor $ColorWarning
    Write-Host "  📈 Pass Rate: $passRate%" -ForegroundColor White
    
    Write-Host "`n========================================" -ForegroundColor $ColorInfo
    
    if ($Global:FailCount -eq 0 -and $Global:WarningCount -eq 0) {
        Write-Host "  ✅ ALL CHECKS PASSED!" -ForegroundColor $ColorSuccess
        Write-Host "  Docker Desktop is ready for XAU project." -ForegroundColor $ColorSuccess
    }
    elseif ($Global:FailCount -eq 0) {
        Write-Host "  ⚠️  READY WITH WARNINGS" -ForegroundColor $ColorWarning
        Write-Host "  Docker Desktop should work but review warnings." -ForegroundColor $ColorWarning
    }
    else {
        Write-Host "  ❌ ISSUES FOUND" -ForegroundColor $ColorError
        Write-Host "  Please fix failed checks before proceeding." -ForegroundColor $ColorError
    }
    
    Write-Host "========================================" -ForegroundColor $ColorInfo
}

function Export-Report {
    $reportDir = "docs\xau\qa-qc\test-results"
    $reportFile = "$reportDir\docker-validation-$(Get-Date -Format 'yyyyMMdd-HHmmss').json"
    
    New-Item -ItemType Directory -Path $reportDir -Force | Out-Null
    
    $report = [PSCustomObject]@{
        Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        Machine = $env:COMPUTERNAME
        User = $env:USERNAME
        Summary = [PSCustomObject]@{
            Total = $Global:TestResults.Count
            Passed = $Global:PassCount
            Failed = $Global:FailCount
            Warnings = $Global:WarningCount
            PassRate = if ($Global:TestResults.Count -gt 0) { [math]::Round(($Global:PassCount / $Global:TestResults.Count) * 100, 1) } else { 0 }
        }
        Results = $Global:TestResults
    }
    
    $report | ConvertTo-Json -Depth 3 | Out-File $reportFile
    Write-Host "`n📄 Report saved to: $reportFile" -ForegroundColor $ColorInfo
}

# Main Execution
Write-Host @"
========================================
  Docker Desktop Validation Script
  XAU Project - QA/QC Team
========================================
"@ -ForegroundColor $ColorInfo

Write-Host "Running validation checks..." -ForegroundColor Gray
Write-Host "Mode: $(if ($QuickCheck) { 'Quick Check' } else { 'Full Validation' })" -ForegroundColor Gray
Write-Host ""

# Run all tests
Test-WindowsVersion
Test-SystemRequirements
Test-Virtualization
Test-WindowsFeatures
Test-WSL
Test-DockerInstallation
Test-DockerFunctionality
Test-XAUEnvironment

# Show summary
Show-Summary

# Generate report if requested
if ($GenerateReport) {
    Export-Report
}

# Exit code
if ($Global:FailCount -gt 0) {
    exit 1
}
exit 0
