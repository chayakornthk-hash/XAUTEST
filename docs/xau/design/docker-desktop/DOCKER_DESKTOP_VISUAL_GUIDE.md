# Docker Desktop for Windows - Visual Quick Start Guide

> สร้างโดย: Luna (Design Team)  
> สำหรับ: XAU AI Gold Chart Analysis Project  
> วันที่: 2026-03-24  
> สถานะ: ✅ พร้อมใช้งาน

---

## 📋 สารบัญ

1. [System Requirements Visual Overview](#1-system-requirements-visual-overview)
2. [Installation Flow Diagram](#2-installation-flow-diagram)
3. [Docker Desktop Interface Guide](#3-docker-desktop-interface-guide)
4. [Iconography for Docker Commands](#4-iconography-for-docker-commands)
5. [Color-Coded Status Indicators](#5-color-coded-status-indicators)
6. [Quick Reference Card](#6-quick-reference-card)

---

## 1. System Requirements Visual Overview

```
┌─────────────────────────────────────────────────────────────────┐
│  🖥️  WINDOWS SYSTEM REQUIREMENTS CHECKLIST                       │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐           │
│  │   WINDOWS    │  │     CPU      │  │     RAM      │           │
│  │    10/11     │  │   64-bit     │  │   8GB+ ⚡    │           │
│  │   64-bit     │  │   4 cores+   │  │  (16GB reco) │           │
│  │   (Pro/Ent)  │  │              │  │              │           │
│  │   ✅ ✅ ✅   │  │   ✅ ✅ ✅   │  │   ✅ ✅ ⚠️   │           │
│  └──────────────┘  └──────────────┘  └──────────────┘           │
│                                                                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐           │
│  │   STORAGE    │  │     WSL2     │  │  Virtualiz.  │           │
│  │   20GB+ 💾   │  │   Required   │  │  Hyper-V/    │           │
│  │  (SSD reco)  │  │   ✅ Enable  │  │  Container   │           │
│  │              │  │   in BIOS    │  │              │           │
│  │   ✅ ✅ ✅   │  │   ✅ ✅ ✅   │  │   ✅ ✅ ✅   │           │
│  └──────────────┘  └──────────────┘  └──────────────┘           │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### Visual Hardware Check

```
Pre-Flight Check 🛫
═══════════════════════════════════════════════════════════════

BIOS Settings (Restart → F2/Del/F10)
├── □ Virtualization Technology (VT-x/AMD-V) → ENABLE
├── □ Hyper-V Support → ENABLE  
└── □ VT-d (IOMMU) → ENABLE (optional but recommended)

Windows Features (Turn Windows features on/off)
├── ☑ Windows Subsystem for Linux
├── ☑ Virtual Machine Platform
├── ☑ Hyper-V (Windows Pro/Enterprise)
└── ☑ Windows Hypervisor Platform (optional)

═══════════════════════════════════════════════════════════════
```

---

## 2. Installation Flow Diagram

```
┌────────────────────────────────────────────────────────────────────────────┐
│                        DOCKER DESKTOP INSTALLATION FLOW                     │
└────────────────────────────────────────────────────────────────────────────┘

Step 1: Download                    Step 2: Install                     Step 3: Setup
┌─────────────┐                    ┌─────────────┐                    ┌─────────────┐
│  🌐         │                    │  📦         │                    │  ⚙️         │
│  Docker Hub │ ─────────────────→ │  Run MSI    │ ─────────────────→ │  WSL2       │
│  (Official) │                    │  Installer  │                    │  Kernel     │
│             │                    │             │                    │  Update     │
└─────────────┘                    └─────────────┘                    └─────────────┘
      │                                  │                                  │
      ▼                                  ▼                                  ▼
┌─────────────────┐              ┌─────────────────┐              ┌─────────────────┐
│ docker.com/     │              │ □ Desktop       │              │ □ Use WSL2      │
│ products/       │              │   Shortcut      │              │   (recommended) │
│ docker-desktop  │              │ □ Add to PATH   │              │ □ Start Docker  │
│                 │              │ □ Auto-start    │              │   at login      │
└─────────────────┘              └─────────────────┘              └─────────────────┘

Step 4: Verify                      Step 5: XAU Project Setup
┌─────────────┐                    ┌─────────────────────────────────┐
│  ✅         │                    │  🐳                             │
│  Test Run   │ ─────────────────→ │  Pull XAU Images                │
│             │                    │  docker-compose up              │
└─────────────┘                    └─────────────────────────────────┘
      │                                        │
      ▼                                        ▼
┌─────────────────┐              ┌─────────────────────────────────┐
│ $ docker --ver  │              │ services:                       │
│ $ docker ps     │              │   ├─ frontend  (port 3000) ✓    │
│ $ docker run    │              │   ├─ backend   (port 8080) ✓    │
│   hello-world   │              │   ├─ ai-model  (port 5000) ✓    │
│                 │              │   └─ database  (port 5432) ✓    │
└─────────────────┘              └─────────────────────────────────┘
```

---

## 3. Docker Desktop Interface Guide

### Main Dashboard Layout

```
┌─────────────────────────────────────────────────────────────────────────────────────┐
│  🐳 Docker Desktop                                                          ─ □ ✕  │
├─────────────────────────────────────────────────────────────────────────────────────┤
│                                                                                     │
│  ┌──────────┐  ┌──────────────────────────────────────────────────────────────┐    │
│  │          │  │  CONTAINERS                               [+ Run] [⋮]       │    │
│  │ 🧭 NAV   │  │  ═══════════════════════════════════════════════════════════ │    │
│  │          │  │                                                                │    │
│  │ 🗂️ Con-  │  │  ┌────────────────────────────────────────────────────────┐  │    │
│  │    tainers│  │  │ 🟢 xau-frontend    Running    3000:3000    ▶ ⏹ ⋮      │  │    │
│  │          │  │  │    Status: Healthy | CPU: 2% | Memory: 128MB           │  │    │
│  │ 📊 Images│  │  └────────────────────────────────────────────────────────┘  │    │
│  │          │  │                                                                │    │
│  │ 🌐 Volumes│  │  ┌────────────────────────────────────────────────────────┐  │    │
│  │          │  │  │ 🟢 xau-backend     Running    8080:8080    ▶ ⏹ ⋮      │  │    │
│  │ ⚙️ Dev   │  │  │    Status: Healthy | CPU: 5% | Memory: 256MB           │  │    │
│  │    Environ│  │  └────────────────────────────────────────────────────────┘  │    │
│  │          │  │                                                                │    │
│  │ 📈 Stats │  │  ┌────────────────────────────────────────────────────────┐  │    │
│  │          │  │  │ 🟢 xau-ai-model    Running    5000:5000    ▶ ⏹ ⋮      │  │    │
│  │ 🔧 Set-  │  │  │    Status: Healthy | CPU: 15% | Memory: 1.2GB          │  │    │
│  │    tings │  │  └────────────────────────────────────────────────────────┘  │    │
│  │          │  │                                                                │    │
│  │ ❓ Help  │  │  🔍 Search containers...                          [Filter ▼] │    │
│  │          │  │                                                                │    │
│  └──────────┘  └──────────────────────────────────────────────────────────────┘    │
│                                                                                     │
│  ┌─────────────────────────────────────────────────────────────────────────────┐   │
│  │  SYSTEM RESOURCES    CPU: ████████░░ 45%    Memory: ██████░░░░ 3.2/8 GB   │   │
│  └─────────────────────────────────────────────────────────────────────────────┘   │
│                                                                                     │
└─────────────────────────────────────────────────────────────────────────────────────┘
```

### Container Action Icons

| Icon | Meaning | Action |
|------|---------|--------|
| ▶️ | Start | Start the container |
| ⏹️ | Stop | Stop the container |
| 🔄 | Restart | Restart the container |
| 🗑️ | Delete | Remove the container |
| 📋 | Logs | View container logs |
| ⚙️ | Exec | Open shell in container |

---

## 4. Iconography for Docker Commands

### Visual Command Reference

```
┌────────────────────────────────────────────────────────────────────────────────┐
│                    DOCKER COMMAND ICONOGRAPHY                                   │
├────────────────────────────────────────────────────────────────────────────────┤
│                                                                                 │
│  BUILD & RUN                                                                    │
│  ═══════════════════════════════════════════════════════════════════════════   │
│                                                                                 │
│  🏗️  docker build -t xau-app .                                                 │
│      └── Build image from Dockerfile                                            │
│                                                                                 │
│  🚀  docker run -p 3000:3000 xau-app                                           │
│      └── Run container, map port 3000                                           │
│                                                                                 │
│  🔄  docker-compose up -d                                                      │
│      └── Start all services in background                                       │
│                                                                                 │
├────────────────────────────────────────────────────────────────────────────────┤
│                                                                                 │
│  MANAGE CONTAINERS                                                              │
│  ═══════════════════════════════════════════════════════════════════════════   │
│                                                                                 │
│  📋  docker ps                                                                 │
│      └── List running containers                                                │
│                                                                                 │
│  🛑  docker stop <container-id>                                                │
│      └── Stop a container                                                       │
│                                                                                 │
│  🗑️  docker rm <container-id>                                                  │
│      └── Remove a container                                                     │
│                                                                                 │
│  📊  docker stats                                                              │
│      └── Show resource usage                                                    │
│                                                                                 │
├────────────────────────────────────────────────────────────────────────────────┤
│                                                                                 │
│  IMAGES & VOLUMES                                                               │
│  ═══════════════════════════════════════════════════════════════════════════   │
│                                                                                 │
│  🖼️  docker images                                                             │
│      └── List downloaded images                                                 │
│                                                                                 │
│  💾  docker volume ls                                                          │
│      └── List data volumes                                                      │
│                                                                                 │
│  🧹  docker system prune                                                       │
│      └── Clean up unused resources                                              │
│                                                                                 │
└────────────────────────────────────────────────────────────────────────────────┘
```

### XAU Project Specific Commands

```
┌────────────────────────────────────────────────────────────────────────────────┐
│                    XAU PROJECT DOCKER WORKFLOW                                  │
├────────────────────────────────────────────────────────────────────────────────┤
│                                                                                 │
│  1️⃣  INITIAL SETUP                                                             │
│      ┌─────────────────────────────────────────────────────────────────────┐   │
│      │  📁 cd xau-project                                                  │   │
│      │  🐳 docker-compose pull                                             │   │
│      │  🚀 docker-compose up -d                                            │   │
│      └─────────────────────────────────────────────────────────────────────┘   │
│                                                                                 │
│  2️⃣  DAILY DEVELOPMENT                                                         │
│      ┌─────────────────────────────────────────────────────────────────────┐   │
│      │  ▶️  docker-compose start     # Start services                      │   │
│      │  ⏹️  docker-compose stop      # Stop services                       │   │
│      │  🔄  docker-compose restart   # Restart services                    │   │
│      │  📋  docker-compose logs -f   # Follow logs                         │   │
│      └─────────────────────────────────────────────────────────────────────┘   │
│                                                                                 │
│  3️⃣  TROUBLESHOOTING                                                           │
│      ┌─────────────────────────────────────────────────────────────────────┐   │
│      │  🔍  docker-compose ps        # Check status                        │   │
│      │  📋  docker logs xau-backend  # View backend logs                   │   │
│      │  🔄  docker-compose restart   # Full restart                        │   │
│      │  🧹  docker-compose down -v   # Clean restart (removes volumes)     │   │
│      └─────────────────────────────────────────────────────────────────────┘   │
│                                                                                 │
└────────────────────────────────────────────────────────────────────────────────┘
```

---

## 5. Color-Coded Status Indicators

### Container Status Colors

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                      STATUS INDICATOR LEGEND                                 │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  Container States:                                                          │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │                                                                     │   │
│  │   🟢 Running (Healthy)     Container is running and healthy        │   │
│  │   🟡 Running (Unhealthy)   Container running but health checks fail│   │
│  │   🔴 Stopped/Exited        Container has stopped                   │   │
│  │   🟠 Restarting            Container is restarting                 │   │
│  │   ⚪ Created               Container created but not started       │   │
│  │   🟣 Paused                Container is paused                     │   │
│  │                                                                     │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
│  Resource Usage:                                                            │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │                                                                     │   │
│  │   🟢 Green (0-50%)         Normal usage                            │   │
│  │   🟡 Yellow (51-80%)       Elevated usage, monitor                 │   │
│  │   🔴 Red (81-100%)         Critical, action needed                 │   │
│  │                                                                     │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
│  Service Health (XAU Project):                                              │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │                                                                     │   │
│  │   ✅ All Services Up         Ready for development                 │   │
│  │   ⚠️  Partial Degradation    Some services down                    │   │
│  │   ❌ Critical Failure        Immediate attention required          │   │
│  │   🔄 Updating                Deployment in progress                │   │
│  │                                                                     │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 6. Quick Reference Card

### Docker Desktop for XAU Project - Quick Card

```
╔══════════════════════════════════════════════════════════════════════════════════╗
║                    🐳 DOCKER DESKTOP - XAU PROJECT QUICK CARD                     ║
╠══════════════════════════════════════════════════════════════════════════════════╣
║                                                                                   ║
║  🚀 START PROJECT:              🛑 STOP PROJECT:                                  ║
║  docker-compose up -d           docker-compose down                               ║
║                                                                                   ║
║  📋 VIEW LOGS:                  🔍 CHECK STATUS:                                  ║
║  docker-compose logs -f         docker-compose ps                                 ║
║                                                                                   ║
║  🔄 RESTART:                    🧹 CLEAN RESET:                                   ║
║  docker-compose restart         docker-compose down -v && docker-compose up -d    ║
║                                                                                   ║
╠══════════════════════════════════════════════════════════════════════════════════╣
║                                                                                   ║
║  📍 PORT MAPPINGS:                                                                ║
║  ├── Frontend:  http://localhost:3000                                             ║
║  ├── Backend:   http://localhost:8080                                             ║
║  ├── AI Model:  http://localhost:5000                                             ║
║  └── Database:  localhost:5432                                                    ║
║                                                                                   ║
╠══════════════════════════════════════════════════════════════════════════════════╣
║                                                                                   ║
║  🔧 TROUBLESHOOTING:                                                              ║
║  ├── Port conflicts: docker ps → find → docker stop <id>                         ║
║  ├── Disk full:      docker system prune -a                                      ║
║  └── WSL2 issues:    wsl --shutdown → restart Docker Desktop                     ║
║                                                                                   ║
╚══════════════════════════════════════════════════════════════════════════════════╝
```

---

## 📎 Design Assets Summary

| Asset | Location | Format | Status |
|-------|----------|--------|--------|
| Installation Flow Diagram | This doc | ASCII Art | ✅ Complete |
| Interface Guide | This doc | ASCII Mockup | ✅ Complete |
| Command Iconography | This doc | Visual Reference | ✅ Complete |
| Status Indicators | This doc | Color Legend | ✅ Complete |
| Quick Reference Card | This doc | ASCII Card | ✅ Complete |

---

**Next Steps for Development Team:**
1. ✅ Review this visual guide
2. ⏳ Install Docker Desktop per the flow diagram
3. ⏳ Run `docker-compose up -d` to start XAU services
4. ⏳ Access frontend at http://localhost:3000

---

*สร้างโดย Luna (Design Team) - สำหรับโปรเจกต์ XAU AI Gold Chart Analysis*
