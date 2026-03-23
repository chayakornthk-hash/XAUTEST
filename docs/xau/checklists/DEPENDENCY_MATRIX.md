# XAU Dependency Matrix

> ตารางแสดงความสัมพันธ์ของ Dependencies ระหว่าง Components และทีมต่างๆ

---

## 1. System Dependencies

| Component | Version | Required By | Install Method | Owner |
|-----------|---------|-------------|----------------|-------|
| Node.js | >= 22.0.0 | Frontend, Backend | Docker / nvm / apt | DevSecOps |
| pnpm | >= 10.30.1 | Package Management | npm install -g | DevSecOps |
| Docker | >= 24.0.0 | Containerization | Official repo | DevSecOps |
| Docker Compose | >= 2.20.0 | Multi-container | Bundled with Docker | DevSecOps |
| Nginx | >= 1.24.0 | Reverse Proxy | apt / yum | DevSecOps |
| Git | >= 2.40.0 | Source Control | apt / yum | DevSecOps |
| Python | >= 3.11.0 | AI/ML Services | apt / pyenv | Development |

---

## 2. Application Dependencies (Frontend)

| Package | Version | Purpose | Owner |
|---------|---------|---------|-------|
| react | ^19.2.0 | UI Framework | Development |
| react-dom | ^19.2.0 | DOM Renderer | Development |
| react-router-dom | ^7.6.2 | Client-side Routing | Development |
| vite | ^7.2.4 | Build Tool | Development |
| tailwindcss | ^4.1.8 | CSS Framework | Development |
| lucide-react | ^0.511.0 | Icon Library | Development |
| @tailwindcss/vite | ^4.1.8 | Tailwind Vite Plugin | Development |
| zustand | (TBD) | State Management | Development |
| axios | (TBD) | HTTP Client | Development |

### Dev Dependencies
| Package | Version | Purpose | Owner |
|---------|---------|---------|-------|
| typescript | ~5.9.3 | Type System | Development |
| @types/react | ^19.2.5 | React Types | Development |
| @vitejs/plugin-react | ^5.1.1 | Vite React Plugin | Development |
| vitest | ^3.0.3 | Testing Framework | QA/QC |
| @testing-library/react | ^16.0.1 | React Testing | QA/QC |

---

## 3. Application Dependencies (Backend)

| Package | Version | Purpose | Owner |
|---------|---------|---------|-------|
| express | ^5.2.1 | Web Framework | Development |
| cors | ^2.8.6 | CORS Middleware | Development |
| ws | ^8.19.0 | WebSocket Server | Development |
| zod | ^4.3.6 | Schema Validation | Development |
| swagger-ui-express | ^5.0.1 | API Documentation | Development |
| better-sqlite3 | (TBD) | SQLite Driver | Development |
| bcryptjs | (TBD) | Password Hashing | Development |
| jsonwebtoken | (TBD) | JWT Handling | Development |

### Dev Dependencies
| Package | Version | Purpose | Owner |
|---------|---------|---------|-------|
| @types/express | ^5.0.6 | Express Types | Development |
| @types/cors | ^2.8.19 | CORS Types | Development |
| @types/ws | ^8.18.1 | WebSocket Types | Development |
| tsx | ^4.21.0 | TS Executor | Development |
| nodemon | ^3.1.11 | Auto-restart | Development |
| supertest | ^7.0.0 | API Testing | QA/QC |

---

## 4. External Service Dependencies

| Service | Purpose | Required | Status | Owner |
|---------|---------|----------|--------|-------|
| Gold Price API | Real-time XAU/USD data | ✅ Required | ⏳ TBD | Planning |
| News API | Market News Feed | ❌ Optional | ⏳ TBD | Planning |
| GitHub OAuth | Authentication | ❌ Optional | ⏳ TBD | DevSecOps |
| Google OAuth | Authentication | ❌ Optional | ⏳ TBD | DevSecOps |
| OpenAI API | AI Predictions | ❌ Optional | ⏳ TBD | Planning |
| Google Cloud | AI/ML Services | ❌ Optional | ⏳ TBD | Planning |

### Gold Price API Options

| Provider | Pros | Cons | Decision |
|----------|------|------|----------|
| Yahoo Finance | Free, Reliable | Rate limits | ⏳ |
| Alpha Vantage | Good docs, Historical | API key required | ⏳ |
| Twelve Data | Real-time, WebSocket | Paid for real-time | ⏳ |
| Finnhub | Free tier, WebSocket | Limited history | ⏳ |

---

## 5. Cross-Team Dependencies

### Development รอข้อมูลจาก:

| From | Item | Impact | Status |
|------|------|--------|--------|
| Planning | Gold Price API decision | Data source integration | ⏳ |
| Planning | User authentication requirements | Auth implementation | ⏳ |
| Design | UI mockups & assets | Frontend implementation | ⏳ |
| Design | Responsive breakpoints | CSS implementation | ⏳ |
| QA/QC | Test requirements | Test coverage | ⏳ |
| DevSecOps | Security baseline | Secure coding practices | ⏳ |

### Design รอข้อมูลจาก:

| From | Item | Impact | Status |
|------|------|--------|--------|
| Planning | Brand guidelines | Color scheme, typography | ⏳ |
| Planning | Feature requirements | UI components needed | ⏳ |
| Development | Component library | Design system consistency | ⏳ |

### QA/QC รอข้อมูลจาก:

| From | Item | Impact | Status |
|------|------|--------|--------|
| Planning | Acceptance criteria | Test cases | ⏳ |
| Development | API contracts | API tests | ⏳ |
| Development | Build artifacts | E2E tests | ⏳ |
| DevSecOps | Security requirements | Security tests | ⏳ |

### DevSecOps รอข้อมูลจาก:

| From | Item | Impact | Status |
|------|------|--------|--------|
| Planning | Infrastructure requirements | Resource provisioning | ⏳ |
| Development | Docker specifications | Container setup | ⏳ |
| Development | Environment variables | Secret management | ⏳ |
| Development | Health check endpoints | Monitoring setup | ⏳ |

### Operations รอข้อมูลจาก:

| From | Item | Impact | Status |
|------|------|--------|--------|
| Planning | SLAs & uptime requirements | Monitoring thresholds | ⏳ |
| Development | Application metrics | Dashboard setup | ⏳ |
| DevSecOps | Infrastructure layout | Resource monitoring | ⏳ |
| QA/QC | Performance benchmarks | Alert thresholds | ⏳ |

---

## 6. Deployment Dependencies

```
Timeline:
==========================================================================

Phase 1: Pre-deployment (Parallel)
-----------------------------------
[Development] ──────┐
[Design] ──────────┤
[QA/QC] ───────────┼──> [All Complete] ──> Phase 2
[DevSecOps] ───────┤
[Operations] ──────┘

Phase 2: Deployment (Sequential)
--------------------------------
[DevSecOps: Setup] ──> [Development: Deploy] ──> [QA/QC: Verify]
                            │                         │
                            ▼                         ▼
                    [Operations: Monitor] <───────────┘

Phase 3: Post-deployment
------------------------
[All Teams: Monitor] ──> [Sign-off] ──> [Done]
```

---

## 7. Dependency Risk Assessment

| Risk | Impact | Probability | Mitigation |
|------|--------|-------------|------------|
| Gold Price API unavailable | High | Medium | มี backup provider |
| OAuth provider downtime | Medium | Low | มี local auth fallback |
| Node.js version conflict | Medium | Low | ใช้ Docker containerize |
| Database connection fail | High | Low | มี connection retry |
| Memory leak | Medium | Medium | มี monitoring + auto-restart |

---

## 8. Sign-off

| ทีม | ผู้ตรวจสอบ | วันที่ | Dependencies พร้อม |
|-----|-----------|-------|-------------------|
| Planning | _________________ | _______ | ⬜ |
| Development | _________________ | _______ | ⬜ |
| Design | _________________ | _______ | ⬜ |
| QA/QC | _________________ | _______ | ⬜ |
| DevSecOps | _________________ | _______ | ⬜ |
| Operations | _________________ | _______ | ⬜ |
