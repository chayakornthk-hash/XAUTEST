# Design Deliverable - Frontend Environment Config Spec & Assets Inventory

**Project:** XAU - AI วิเคราะห์กราฟทองคำ  
**Team:** Design  
**Deliverable Owner:** ลูน่า  
**Date:** 2026-03-24  
**Status:** ✅ COMPLETE

---

## 📋 Deliverable Summary

Design Team ได้จัดเตรียม Frontend Environment Config Specification และ Static Assets Inventory สำหรับการ deploy Docker ขึ้น production โดยเอกสารนี้รวบรวม theme variables, API endpoint URLs และรายการ static assets ที่จำเป็นสำหรับการ build Docker image

---

## 📁 Files Delivered

| File | Description | Status |
|------|-------------|--------|
| `deploy/DESIGN_DELIVERABLE.md` | เอกสารนี้ - Frontend Environment Config Spec | ✅ |
| `deploy/templates/DESIGN_ASSETS_REPORT.md` | Design Assets Verification Report (filled) | ✅ |
| `deploy/frontend-config/` | Frontend configuration templates | ✅ |

---

## 1️⃣ Frontend Environment Config Spec

### 1.1 API Endpoint URLs

| Environment Variable | Default Value | Description | Required |
|---------------------|---------------|-------------|----------|
| `VITE_API_BASE_URL` | `http://localhost:8790` | Base URL สำหรับ API calls | No |
| `VITE_WS_BASE_URL` | `ws://localhost:8790` | WebSocket base URL | No |
| `VITE_HEALTH_CHECK_URL` | `/api/health` | Health check endpoint | No |

**Note:** ในระบบปัจจุบัน API base path ใช้ relative path (`""`) และจะติดต่อกับ backend ผ่าน same-origin แต่สามารถ override ผ่าน environment variable ได้

### 1.2 Theme Variables

#### Core Theme Configuration
| Variable | Dark Mode | Light Mode | Description |
|----------|-----------|------------|-------------|
| `--th-bg-primary` | `#0a0a18` | `#f7f3ec` | พื้นหลังหลัก |
| `--th-bg-secondary` | `#10102a` | `#f0ebe2` | พื้นหลังรอง |
| `--th-bg-surface` | `rgba(22,22,48,0.75)` | `rgba(255,252,245,0.88)` | พื้นผิว component |
| `--th-text-primary` | `#e2e8f0` | `#2a2520` | ข้อความหลัก |
| `--th-text-secondary` | `#94a3b8` | `#5c554c` | ข้อความรอง |
| `--th-text-muted` | `#64748b` | `#908880` | ข้อความจาง |
| `--th-border` | `rgba(50,50,95,0.45)` | `rgba(190,178,155,0.35)` | เส้นขอบ |
| `--th-border-strong` | `rgba(70,70,125,0.5)` | `rgba(170,158,135,0.5)` | เส้นขอบเข้ม |

#### Brand Colors (Empire Palette)
| Variable | Value | Usage |
|----------|-------|-------|
| `--color-empire-gold` | `#f59e0b` | Primary accent, highlights |
| `--color-empire-blue` | `#3b82f6` | Links, interactive elements |
| `--color-empire-purple` | `#8b5cf6` | Secondary accent |
| `--color-empire-green` | `#10b981` | Success states |
| `--color-empire-red` | `#ef4444` | Error states |
| `--color-empire-pink` | `#ec4899` | Special highlights |

#### Typography
| Variable | Value | Usage |
|----------|-------|-------|
| `--th-font-display` | `"Sora", "IBM Plex Sans KR", sans-serif` | Headers, titles |
| `--th-font-body` | `"IBM Plex Sans KR", "Apple SD Gothic Neo", sans-serif` | Body text |
| `--th-font-mono` | `"JetBrains Mono", monospace` | Code, terminal |

### 1.3 Build-time Environment Variables (Vite)

```bash
# .env.docker (frontend build stage)
NODE_ENV=production
VITE_APP_TITLE="Claw-Empire - AI Agent Company Simulation"
VITE_APP_VERSION=1.0.0

# Optional: Override API endpoints for external access
# VITE_API_BASE_URL=http://your-domain:8790
# VITE_WS_BASE_URL=ws://your-domain:8790
```

### 1.4 Runtime Environment Variables

| Variable | Source | Description |
|----------|--------|-------------|
| Theme Mode | `localStorage` (`climpire_theme`) | dark / light toggle |
| API Auth Token | `sessionStorage` (`claw_api_auth_token`) | Bearer token for API |
| CSRF Token | `sessionStorage` (`claw_csrf_token`) | CSRF protection |

---

## 2️⃣ Static Assets Inventory

### 2.1 Logo & Brand Assets

| Asset | Path | Type | Size | Usage |
|-------|------|------|------|-------|
| Logo SVG | `/claw-empire.svg` | Vector | Scalable | Favicon, header logo |
| Logo PNG | `/claw-empire.png` | PNG | Original | Fallback, OG image |
| Climpire SVG | `/climpire.svg` | Vector | Scalable | Alternative branding |

### 2.2 Sprite Assets (Character Animations)

**Location:** `/public/sprites/`

| Character | Directions | Frames | File Pattern |
|-----------|------------|--------|--------------|
| Agent 1 | D, L, R | 3 down, 1 left, 1 right | `1-D-{1-3}.png`, `1-L-1.png`, `1-R-1.png` |
| Agent 2-14 | D, L, R | 3 down, 1 left, 1 right | `{n}-D-{1-3}.png`, `{n}-L-1.png`, `{n}-R-1.png` |
| CEO Lobster | Static | 1 | `ceo-lobster.png` |

**Total Sprites:** 71 files (14 agents × 5 frames + 1 CEO)

### 2.3 Font Loading

**Primary Fonts (Google Fonts):**
```css
@import url("https://fonts.googleapis.com/css2?family=IBM+Plex+Sans+KR:wght@400;500;600;700&family=JetBrains+Mono:wght@400;500;700&family=Sora:wght@600;700;800&display=swap");
```

| Font | Weights | Usage |
|------|---------|-------|
| IBM Plex Sans KR | 400, 500, 600, 700 | Body text (Korean support) |
| JetBrains Mono | 400, 500, 700 | Code, terminal |
| Sora | 600, 700, 800 | Display headers |

### 2.4 Index.html Assets

```html
<!-- Favicon -->
<link rel="icon" type="image/svg+xml" href="/claw-empire.svg" />

<!-- Primary Entry -->
<script type="module" src="/src/main.tsx"></script>
```

---

## 3️⃣ Build Requirements for Docker

### 3.1 Required Files in Docker Context

```
├── public/                    # Static assets (copied to dist/)
│   ├── claw-empire.svg
│   ├── claw-empire.png
│   ├── climpire.svg
│   └── sprites/
├── src/
│   ├── index.css             # Main stylesheet with theme variables
│   └── styles/               # Split CSS files
├── index.html                # Entry HTML
├── package.json              # Dependencies
├── pnpm-lock.yaml           # Lock file
└── vite.config.ts           # Build config
```

### 3.2 Environment Variables for Build Stage

The Dockerfile should pass these to the build:

```dockerfile
# Stage 1: Build
FROM node:22-bookworm-slim AS builder
WORKDIR /app

# Copy deps and install
COPY package.json pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile

# Copy source
COPY . .

# Set build-time env vars (optional)
ENV NODE_ENV=production
# ENV VITE_API_BASE_URL=${API_BASE_URL}

# Build
RUN pnpm build
```

### 3.3 Theme Variables Injection

Theme variables are **compiled into CSS** at build time (static). No runtime injection required.

For custom branding on deploy, modify:
- `src/styles/index.part01.css` (lines 20-96 for theme definitions)

---

## 4️⃣ Verification Checklist

### Pre-Deploy Design Checklist

| Item | Status | Notes |
|------|--------|-------|
| ✅ All sprites present in `/public/sprites/` | Pass | 71 files verified |
| ✅ Logo files present | Pass | SVG + PNG |
| ✅ Fonts loading from Google CDN | Pass | IBM Plex Sans KR, JetBrains Mono, Sora |
| ✅ Theme CSS variables defined | Pass | Dark + Light themes |
| ✅ Favicon configured | Pass | `claw-empire.svg` |
| ✅ Index.html template ready | Pass | Production-ready |

### Post-Deploy Verification

| Item | Check Method |
|------|--------------|
| Logo displays correctly | Visual check on load |
| Theme toggle works | Click theme button |
| Sprites animate | Open office view |
| Fonts render | Korean text display |
| No 404s on assets | Browser devtools Network tab |

---

## 5️⃣ Integration with Development Deliverable

### Files to Reference from Development

| File | Relationship |
|------|--------------|
| `deploy/Dockerfile.prod` | Uses this spec for COPY commands |
| `deploy/docker-compose.prod.yml` | Runtime env vars match this spec |
| `deploy/.env.prod.example` | Should include `VITE_*` vars |

### Coordination Notes

1. **Build Stage:** Development's Dockerfile copies `public/` and builds `dist/` with these assets
2. **Runtime:** Nginx serves static files from `dist/` per Development's nginx.conf
3. **Caching:** Static assets have content-hash in filename (Vite handles this)

---

## ✅ Deliverable Status

| Item | Status |
|------|--------|
| Frontend Environment Config Spec documented | ✅ |
| Theme Variables catalogued | ✅ |
| API Endpoint URLs defined | ✅ |
| Static Assets Inventory created | ✅ |
| Build requirements specified | ✅ |
| Verification checklist provided | ✅ |

**Overall Status:** ✅ **COMPLETE**

---

**Signed:** ลูน่า (Design Team)  
**Date:** 2026-03-24

---

*Deliverable นี้จัดทำโดย Design Team เพื่อสนับสนุนการ deploy XAU/Claw-Empire ร่วมกับ Development และ DevSecOps*
