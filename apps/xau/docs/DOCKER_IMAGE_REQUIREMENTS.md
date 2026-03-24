# Docker Image Requirements for XAU Project

## ภาพรวม (Overview)

เอกสารนี้ระบุข้อกำหนด Docker images สำหรับโปรเจกต์ XAU (AI Gold Chart Analysis) บน Windows

---

## Base Images

### 1. Backend API (Python/ML)

| Component | Base Image | Version | Size |
|-----------|-----------|---------|------|
| **Python Runtime** | `python:3.11-slim-bookworm` | 3.11 | ~150MB |
| **Builder Stage** | `python:3.11-slim-bookworm` | 3.11 | ~150MB |
| **Final Image** | Multi-stage build | - | ~400-500MB |

#### Python Dependencies

```
fastapi==0.109.0          # Web framework
uvicorn[standard]==0.27.0 # ASGI server
pydantic==2.6.0           # Data validation
pydantic-settings==2.1.0  # Configuration
python-dotenv==1.0.0      # Environment variables

# Data Processing
pandas==2.2.0             # Data manipulation
numpy==1.26.3             # Numerical computing

# Machine Learning
scikit-learn==1.4.0       # ML algorithms
xgboost==2.0.3            # Gradient boosting

# Data Sources
yfinance==0.2.36          # Yahoo Finance
alpha-vantage==2.3.1      # Alpha Vantage API

# Utilities
requests==2.31.0          # HTTP client
aiohttp==3.9.1            # Async HTTP
httpx==0.26.0             # Modern HTTP client
redis==5.0.1              # Redis client
python-multipart==0.0.6   # Form parsing

# Testing
pytest==8.0.0             # Test framework
pytest-asyncio==0.23.3    # Async testing
```

### 2. Supporting Services

| Service | Image | Version | Purpose |
|---------|-------|---------|---------|
| **Redis** | `redis:7-alpine` | 7.x | Caching, session storage |
| **Frontend Dev** | `node:20-alpine` | 20.x | React development server |

---

## Resource Requirements

### Backend Service

| Resource | Minimum | Recommended | Notes |
|----------|---------|-------------|-------|
| **CPU** | 1 core | 2+ cores | ML training benefits from multi-core |
| **Memory** | 512MB | 1-2GB | XGBoost models can use significant RAM |
| **Disk** | 1GB | 5GB | For models, data caching, logs |
| **Network** | Standard | Standard | External API calls to Yahoo/Alpha Vantage |

### Redis Service

| Resource | Minimum | Recommended | Notes |
|----------|---------|-------------|-------|
| **Memory** | 64MB | 256MB | Depends on cache size |
| **Persistence** | Optional | AOF enabled | Data durability |

### Total Stack Requirements

| Resource | Minimum | Recommended |
|----------|---------|-------------|
| **CPU** | 2 cores | 4 cores |
| **Memory** | 2GB | 4GB |
| **Disk** | 5GB | 10GB |

---

## Container Specifications

### Security Configuration

```yaml
# Security options applied
security_opt:
  - no-new-privileges:true    # Prevent privilege escalation

# Non-root user
user: app (UID 10001)         # Run as unprivileged user

# Read-only root filesystem (optional hardening)
read_only: true
```

### Port Mappings

| Service | Container Port | Host Port | Protocol |
|---------|---------------|-----------|----------|
| Backend | 8000 | 8000 | HTTP |
| Frontend | 5173 | 5173 | HTTP (dev) |
| Redis | 6379 | 6379 | TCP |

### Volume Mounts

| Service | Path | Purpose |
|---------|------|---------|
| Backend | `/app/models` | ML model storage |
| Backend | `/app/data` | Application data |
| Redis | `/data` | Persistence |
| Frontend | `/app` | Source code (dev) |

---

## Windows-Specific Considerations

### WSL2 Integration

- **File system performance**: Use WSL2 filesystem for project files, not Windows mounted drives
- **Line endings**: Configure Git to use LF line endings in containers
  ```bash
  git config --global core.autocrlf false
  ```

### Docker Desktop Settings

1. **Resources > WSL Integration**: Enable for default distro
2. **Resources > Memory**: Allocate at least 4GB for ML workloads
3. **General > Use WSL 2**: Enabled (recommended)

### Known Issues on Windows

| Issue | Solution |
|-------|----------|
| File watching not working | Use polling mode or WSL2 backend |
| Slow volume mounts | Move project to WSL2 filesystem (`\\wsl$\Ubuntu\home\...`) |
| Permission errors | Ensure consistent UID/GID (10001:10001) |

---

## Build Instructions

### Build Backend Image

```powershell
# Navigate to backend directory
cd apps\xau\backend

# Build image
docker build -t xau-backend:latest .

# Run container
docker run -p 8000:8000 --env-file .env xau-backend:latest
```

### Build with Docker Compose

```powershell
# Navigate to xau project directory
cd apps\xau

# Build all services
docker-compose -f docker-compose.xau.yml build

# Start all services
docker-compose -f docker-compose.xau.yml up -d

# View logs
docker-compose -f docker-compose.xau.yml logs -f

# Stop all services
docker-compose -f docker-compose.xau.yml down
```

---

## Image Layers Breakdown

### Backend Image Layers

| Layer | Size | Description |
|-------|------|-------------|
| `python:3.11-slim` | ~150MB | Base Python runtime |
| System dependencies | ~50MB | libgomp1, curl |
| Python packages | ~200MB | ML libraries (numpy, pandas, xgboost) |
| Application code | ~5MB | Source code |
| **Total** | ~400MB | Compressed size |

### Optimization Notes

- Multi-stage build reduces final image size by ~300MB
- Only runtime dependencies included in final image
- Build tools (gcc, g++) excluded from runtime
