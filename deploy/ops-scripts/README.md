# Operations Scripts - XAU/Claw-Empire

This directory contains scripts for infrastructure readiness checks, monitoring, backup, and log management.

## Scripts Overview

| Script | Purpose | Platform |
|--------|---------|----------|
| `infrastructure-check.sh` / `.ps1` | Pre-deployment infrastructure verification | Linux/macOS / Windows |
| `monitor-deployment.sh` / `.ps1` | Post-deployment monitoring | Linux/macOS / Windows |
| `backup-script.sh` / `.ps1` | Database backup automation | Linux/macOS / Windows |
| `log-rotate.sh` / `.ps1` | Log rotation and cleanup | Linux/macOS / Windows |

## Quick Start

### Pre-Deployment Check

```bash
# Linux/macOS
./ops-scripts/infrastructure-check.sh

# Windows PowerShell
.\ops-scripts\infrastructure-check.ps1
```

### Post-Deployment Monitoring

```bash
# Linux/macOS
./ops-scripts/monitor-deployment.sh

# Windows PowerShell
.\ops-scripts\monitor-deployment.ps1
```

### Backup

```bash
# Linux/macOS - Create backup
./ops-scripts/backup-script.sh

# Linux/macOS - List backups
./ops-scripts/backup-script.sh list

# Linux/macOS - Restore from backup
./ops-scripts/backup-script.sh restore ./backups/xau-backup-20260324_120000.sqlite

# Windows PowerShell
.\ops-scripts\backup-script.ps1
.\ops-scripts\backup-script.ps1 -List
.\ops-scripts\backup-script.ps1 -Restore .\backups\xau-backup-20260324_120000.sqlite
```

### Log Rotation

```bash
# Linux/macOS
./ops-scripts/log-rotate.sh

# Windows PowerShell
.\ops-scripts\log-rotate.ps1
```

## PowerShell Execution Policy

If you encounter execution policy errors on Windows, run:

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

## Scheduling

### Linux/macOS (Cron)

```bash
# Backup daily at 2 AM
0 2 * * * /path/to/deploy/ops-scripts/backup-script.sh >> /var/log/xau-backup.log 2>&1

# Log rotation daily at 3 AM
0 3 * * * /path/to/deploy/ops-scripts/log-rotate.sh >> /var/log/xau-logrotate.log 2>&1
```

### Windows (Task Scheduler)

Create scheduled tasks to run the PowerShell scripts at desired intervals.

## Requirements

- Docker 20.10+
- Docker Compose 2.0+
- PowerShell 5.1+ (Windows)
- Bash 4.0+ (Linux/macOS)
