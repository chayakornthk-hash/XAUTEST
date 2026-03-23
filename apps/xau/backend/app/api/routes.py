"""API Routes for XAU Gold Trading Analysis"""
from fastapi import APIRouter, HTTPException, Query
from fastapi.responses import JSONResponse
from typing import Optional, List
from datetime import datetime, timedelta
import asyncio

from app.services.yahoo_finance import YahooFinanceSource
from app.services.alpha_vantage import AlphaVantageSource
from app.services.ai_model import GoldPricePredictor, ModelBenchmark
from app.utils.benchmark import DataSourceBenchmark

router = APIRouter()

# Data source instances
yahoo_source = YahooFinanceSource()
alpha_source = AlphaVantageSource()


@router.get("/health")
async def health_check():
    """Health check endpoint"""
    return {"status": "healthy", "timestamp": datetime.now().isoformat()}


@router.get("/price/{symbol}")
async def get_price(
    symbol: str = "XAUUSD",
    source: str = Query("yahoo", description="Data source: yahoo or alphavantage")
):
    """Get real-time price for a symbol"""
    try:
        if source.lower() == "yahoo":
            data = await yahoo_source.fetch_realtime(symbol)
        elif source.lower() == "alphavantage":
            data = await alpha_source.fetch_realtime(symbol)
        else:
            raise HTTPException(status_code=400, detail=f"Unknown source: {source}")
        
        return data
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/ohlcv/{symbol}")
async def get_ohlcv(
    symbol: str = "XAUUSD",
    interval: str = Query("1d", description="Interval: 1m, 5m, 15m, 30m, 1h, 1d, 1wk, 1mo"),
    days: int = Query(30, description="Number of days of data"),
    source: str = Query("yahoo", description="Data source: yahoo or alphavantage")
):
    """Get OHLCV data for a symbol"""
    try:
        end_date = datetime.now()
        start_date = end_date - timedelta(days=days)
        
        if source.lower() == "yahoo":
            df = await yahoo_source.fetch_ohlcv(symbol, interval, start_date, end_date)
        elif source.lower() == "alphavantage":
            df = await alpha_source.fetch_ohlcv(symbol, interval, start_date, end_date)
        else:
            raise HTTPException(status_code=400, detail=f"Unknown source: {source}")
        
        # Convert DataFrame to JSON
        records = df.reset_index().to_dict("records")
        
        # Convert datetime to string for JSON serialization
        for record in records:
            if "Date" in record:
                record["date"] = record.pop("Date").isoformat() if hasattr(record["Date"], "isoformat") else record["Date"]
            elif "date" in record and hasattr(record["date"], "isoformat"):
                record["date"] = record["date"].isoformat()
        
        return {
            "symbol": symbol,
            "interval": interval,
            "source": source,
            "records": records,
            "count": len(records)
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/compare/{symbol}")
async def compare_sources(symbol: str = "XAUUSD"):
    """Compare price data from multiple sources"""
    try:
        # Fetch from both sources concurrently
        yahoo_task = yahoo_source.fetch_realtime(symbol)
        alpha_task = alpha_source.fetch_realtime(symbol)
        
        yahoo_data, alpha_data = await asyncio.gather(
            yahoo_task, alpha_task, return_exceptions=True
        )
        
        comparison = {
            "symbol": symbol,
            "timestamp": datetime.now().isoformat(),
            "sources": {}
        }
        
        if not isinstance(yahoo_data, Exception):
            comparison["sources"]["yahoo_finance"] = yahoo_data
        else:
            comparison["sources"]["yahoo_finance"] = {"error": str(yahoo_data)}
        
        if not isinstance(alpha_data, Exception):
            comparison["sources"]["alpha_vantage"] = alpha_data
        else:
            comparison["sources"]["alpha_vantage"] = {"error": str(alpha_data)}
        
        # Calculate price difference if both sources available
        if "price" in comparison["sources"].get("yahoo_finance", {}) and \
           "price" in comparison["sources"].get("alpha_vantage", {}):
            yahoo_price = comparison["sources"]["yahoo_finance"]["price"]
            alpha_price = comparison["sources"]["alpha_vantage"]["price"]
            comparison["price_difference"] = abs(yahoo_price - alpha_price)
            comparison["price_difference_percent"] = (comparison["price_difference"] / yahoo_price) * 100
        
        return comparison
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/predict/{symbol}")
async def predict_price(
    symbol: str = "XAUUSD",
    model_type: str = Query("xgboost", description="Model type: xgboost or random_forest"),
    horizon: int = Query(1, description="Prediction horizon (periods ahead)")
):
    """Train model and predict future price"""
    try:
        # Get historical data
        df = await yahoo_source.fetch_ohlcv(
            symbol, "1d", 
            datetime.now() - timedelta(days=365), 
            datetime.now()
        )
        
        # Train model
        predictor = GoldPricePredictor(model_type=model_type)
        metrics = predictor.train(df, prediction_horizon=horizon)
        
        # Make prediction
        prediction = predictor.predict(df)
        
        return {
            "symbol": symbol,
            "model_type": model_type,
            "horizon": horizon,
            "metrics": metrics,
            "prediction": prediction
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/benchmark/data-sources")
async def benchmark_data_sources(test_runs: int = Query(5, ge=1, le=10)):
    """Run benchmark on data sources"""
    try:
        benchmark = DataSourceBenchmark()
        
        # Benchmark Yahoo Finance
        yahoo_results = await benchmark.benchmark_data_source(
            yahoo_source, test_runs=test_runs
        )
        
        # Benchmark Alpha Vantage (limited calls)
        alpha_results = await benchmark.benchmark_data_source(
            alpha_source, test_runs=min(test_runs, 3)
        )
        
        return {
            "timestamp": datetime.now().isoformat(),
            "test_runs": test_runs,
            "results": {
                "yahoo_finance": yahoo_results,
                "alpha_vantage": alpha_results
            }
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/stats/sources")
async def get_source_stats():
    """Get current statistics for all data sources"""
    return {
        "yahoo_finance": yahoo_source.get_stats(),
        "alpha_vantage": alpha_source.get_stats()
    }


@router.get("/models/compare")
async def compare_models(symbol: str = "XAUUSD"):
    """Compare XGBoost vs Random Forest models"""
    try:
        # Get historical data
        df = await yahoo_source.fetch_ohlcv(
            symbol, "1d",
            datetime.now() - timedelta(days=365),
            datetime.now()
        )
        
        # Compare models
        results = ModelBenchmark.compare_models(df)
        
        return {
            "symbol": symbol,
            "timestamp": datetime.now().isoformat(),
            "comparison": {
                name: {
                    "metrics": data["metrics"],
                    "model_type": data["model"].model_type
                }
                for name, data in results.items()
            }
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
