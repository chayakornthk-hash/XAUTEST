# XAU Gold Trading Analysis

> AI-powered gold price analysis and prediction platform

## Quick Start

### Prerequisites
- Python 3.11+
- Node.js 18+
- Alpha Vantage API Key (optional for MVP)

### Run Backend
```bash
cd apps/xau/backend
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python run.py
```

### Run Frontend
```bash
cd apps/xau/frontend
npm install
npm run dev
```

### Access Application
- Frontend: http://localhost:3000
- API: http://localhost:8000
- API Docs: http://localhost:8000/docs

## Features

- 📊 Real-time gold price (XAU/USD)
- 📈 Historical charts with technical indicators
- 🤖 AI price prediction (XGBoost/Random Forest)
- ⚡ Data source benchmark (Yahoo Finance vs Alpha Vantage)
- 🎯 Model comparison tools

## Architecture

```
Frontend (React + Tailwind)
    ↕
Backend API (FastAPI)
    ↕
Data Sources: Yahoo Finance, Alpha Vantage
```

## Development Team

Development Deliverable - Phase 0 (PoC)
