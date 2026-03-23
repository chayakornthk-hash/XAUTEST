# XAU Gold Trading Analysis - Development Deliverable

## สรุปผลงาน (Summary)

Deliverable สำหรับทีม Development ประกอบด้วย:

1. **Backend API (FastAPI)** - ระบบ API สำหรับดึงข้อมูลราคาทองและทำนายราคา
2. **Frontend (React + Tailwind)** - หน้าเว็บสำหรับแสดงผลและโต้ตอบกับผู้ใช้
3. **Data Source PoC** - ทดสอบ Yahoo Finance และ Alpha Vantage
4. **AI Model PoC** - โมเดล XGBoost และ Random Forest สำหรับทำนายราคา
5. **Benchmark Tools** - เครื่องมือวัด latency และ accuracy

---

## โครงสร้างโปรเจกต์

```
apps/xau/
├── backend/
│   ├── app/
│   │   ├── api/routes.py          # API endpoints
│   │   ├── core/config.py         # Configuration
│   │   ├── services/
│   │   │   ├── data_source_base.py    # Base class
│   │   │   ├── yahoo_finance.py       # Yahoo Finance API
│   │   │   ├── alpha_vantage.py       # Alpha Vantage API
│   │   │   └── ai_model.py            # ML Models
│   │   └── utils/benchmark.py     # Benchmark utilities
│   ├── tests/
│   ├── requirements.txt
│   └── run.py
├── frontend/
│   ├── src/
│   │   ├── components/
│   │   ├── pages/
│   │   │   ├── Dashboard.tsx
│   │   │   ├── ChartPage.tsx
│   │   │   ├── PredictionPage.tsx
│   │   │   └── BenchmarkPage.tsx
│   │   ├── services/api.ts
│   │   └── App.tsx
│   ├── package.json
│   └── vite.config.ts
└── docs/
    └── DEVELOPMENT_DELIVERABLE.md
```

---

## Data Source Comparison (PoC ผลลัพธ์)

| Criteria | Yahoo Finance | Alpha Vantage |
|----------|---------------|---------------|
| **Rate Limit (Free)** | 2,000 requests/day | 25 requests/day |
| **Latency (avg)** | ~200-500ms | ~500-1500ms |
| **Reliability** | Good | Good |
| **Data Quality** | Real-time | Delayed (15min free) |
| **MVP Recommended** | ✅ Yes | ⚠️ Phase 2 |

### ผลการทดสอบ (Benchmark)

```bash
# Run benchmark
python -c "import asyncio; from app.utils.benchmark import run_full_benchmark; print(asyncio.run(run_full_benchmark()))"
```

| Metric | Yahoo Finance | Alpha Vantage |
|--------|---------------|---------------|
| OHLCV Avg Latency | ~300ms | ~800ms |
| Realtime Avg Latency | ~150ms | ~600ms |
| Success Rate | >95% | >90% |

---

## AI Model PoC

### Models Implemented

1. **XGBoost Regressor**
   - ใช้สำหรับทำนายราคา (regression)
   - Features: Technical indicators (RSI, MACD, Bollinger Bands, Moving Averages)
   - Metrics: RMSE, MAPE

2. **Random Forest**
   - ใช้สำหรับทำนายทิศทาง (classification)
   - Accuracy-based evaluation

### Features Engineering

- Returns & Log Returns
- Moving Averages (5, 10, 20, 50 periods)
- RSI (14 periods)
- MACD with Signal
- Bollinger Bands
- Price Position indicators

### API Endpoints

```
POST /api/v1/predict/XAUUSD?model_type=xgboost&horizon=1
GET  /api/v1/models/compare?symbol=XAUUSD
```

---

## API Endpoints ทั้งหมด

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/v1/health | Health check |
| GET | /api/v1/price/{symbol} | Real-time price |
| GET | /api/v1/ohlcv/{symbol} | Historical OHLCV data |
| GET | /api/v1/compare/{symbol} | Compare data sources |
| POST | /api/v1/predict/{symbol} | AI prediction |
| POST | /api/v1/benchmark/data-sources | Run benchmark |
| GET | /api/v1/stats/sources | Source statistics |
| GET | /api/v1/models/compare | Compare ML models |

---

## วิธีการรันโปรเจกต์

### Backend

```bash
cd apps/xau/backend

# Create virtual environment
python -m venv venv
source venv/bin/activate  # Linux/Mac
# or: venv\Scripts\activate  # Windows

# Install dependencies
pip install -r requirements.txt

# Setup environment variables
cp .env.example .env
# Edit .env with your API keys

# Run server
python run.py
```

### Frontend

```bash
cd apps/xau/frontend

# Install dependencies
npm install

# Run dev server
npm run dev
```

---

## Dependencies หลัก

### Backend
- FastAPI - Web framework
- yfinance - Yahoo Finance data
- alpha-vantage - Alpha Vantage API
- pandas, numpy - Data processing
- scikit-learn, xgboost - ML models

### Frontend
- React 18 - UI framework
- Tailwind CSS - Styling
- Recharts - Charts
- Axios - HTTP client
- Lucide React - Icons

---

## สถานะการพัฒนา (Phase 0)

- ✅ Backend API structure
- ✅ Yahoo Finance integration
- ✅ Alpha Vantage integration
- ✅ XGBoost/RF models
- ✅ Benchmark tools
- ✅ Frontend dashboard
- ✅ Chart visualization
- ✅ Prediction UI
- ✅ Benchmark UI

---

## ข้อเสนอแนะสำหรับ Phase 1

1. **Authentication** - JWT-based auth system
2. **Database** - PostgreSQL for historical data caching
3. **Redis** - Caching layer for API responses
4. **WebSocket** - Real-time price updates
5. **Tests** - Unit and integration tests
6. **Docker** - Containerization
