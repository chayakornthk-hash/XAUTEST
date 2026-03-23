"""Alpha Vantage Data Source"""
import httpx
import pandas as pd
from datetime import datetime
from typing import Optional, Dict, Any
import time
from .data_source_base import DataSourceBase
from app.core.config import settings


class AlphaVantageSource(DataSourceBase):
    """Alpha Vantage data source implementation"""
    
    BASE_URL = "https://www.alphavantage.co/query"
    
    # Interval mapping
    INTERVAL_MAP = {
        "1m": "1min",
        "5m": "5min",
        "15m": "15min",
        "30m": "30min",
        "60m": "60min",
        "1d": "daily"
    }
    
    def __init__(self, api_key: Optional[str] = None):
        super().__init__("Alpha Vantage")
        self.api_key = api_key or settings.alpha_vantage_api_key
        self.symbol_map = {
            "XAUUSD": "XAUUSD",  # Alpha Vantage uses forex format
            "XAGUSD": "XAGUSD",
        }
    
    def _get_ticker_symbol(self, symbol: str) -> str:
        """Map symbol to Alpha Vantage format"""
        return self.symbol_map.get(symbol, symbol)
    
    async def fetch_ohlcv(
        self, 
        symbol: str = "XAUUSD", 
        interval: str = "1d",
        start_date: Optional[datetime] = None,
        end_date: Optional[datetime] = None
    ) -> pd.DataFrame:
        """Fetch OHLCV data from Alpha Vantage"""
        start_time = time.time()
        self.total_requests += 1
        
        try:
            ticker_symbol = self._get_ticker_symbol(symbol)
            av_interval = self.INTERVAL_MAP.get(interval, "daily")
            
            if av_interval == "daily":
                function = "TIME_SERIES_DAILY"
                time_key = "Time Series (Daily)"
            else:
                function = f"TIME_SERIES_INTRADAY"
                time_key = f"Time Series ({av_interval})"
            
            params = {
                "function": function,
                "symbol": ticker_symbol,
                "apikey": self.api_key,
                "outputsize": "full"
            }
            
            if av_interval != "daily":
                params["interval"] = av_interval
            
            async with httpx.AsyncClient(timeout=30.0) as client:
                response = await client.get(self.BASE_URL, params=params)
                response.raise_for_status()
                data = response.json()
            
            self._record_latency(start_time)
            
            if time_key not in data:
                error_msg = data.get("Note", data.get("Information", "Unknown error"))
                raise Exception(f"Alpha Vantage API error: {error_msg}")
            
            # Parse time series data
            time_series = data[time_key]
            records = []
            
            for date_str, values in time_series.items():
                record = {
                    "date": datetime.strptime(date_str, "%Y-%m-%d" if av_interval == "daily" else "%Y-%m-%d %H:%M:%S"),
                    "open": float(values.get("1. open", 0)),
                    "high": float(values.get("2. high", 0)),
                    "low": float(values.get("3. low", 0)),
                    "close": float(values.get("4. close", 0)),
                    "volume": float(values.get("5. volume", 0))
                }
                records.append(record)
            
            df = pd.DataFrame(records)
            df = df.sort_values("date")
            df.set_index("date", inplace=True)
            
            # Filter by date range
            if start_date:
                df = df[df.index >= start_date]
            if end_date:
                df = df[df.index <= end_date]
            
            # Add metadata
            df["symbol"] = symbol
            df["interval"] = interval
            df["source"] = self.name
            
            return df
            
        except Exception as e:
            self.failed_requests += 1
            raise Exception(f"Alpha Vantage fetch error: {str(e)}")
    
    async def fetch_realtime(self, symbol: str = "XAUUSD") -> Dict[str, Any]:
        """Fetch real-time exchange rate from Alpha Vantage"""
        start_time = time.time()
        self.total_requests += 1
        
        try:
            # For forex/real-time rates
            params = {
                "function": "CURRENCY_EXCHANGE_RATE",
                "from_currency": "XAU",
                "to_currency": "USD",
                "apikey": self.api_key
            }
            
            async with httpx.AsyncClient(timeout=30.0) as client:
                response = await client.get(self.BASE_URL, params=params)
                response.raise_for_status()
                data = response.json()
            
            self._record_latency(start_time)
            
            if "Realtime Currency Exchange Rate" in data:
                rate_data = data["Realtime Currency Exchange Rate"]
                return {
                    "symbol": symbol,
                    "price": float(rate_data.get("5. Exchange Rate", 0)),
                    "bid": float(rate_data.get("8. Bid Price", 0)),
                    "ask": float(rate_data.get("9. Ask Price", 0)),
                    "timestamp": rate_data.get("6. Last Refreshed", datetime.now().isoformat()),
                    "source": self.name,
                    "latency_ms": round((time.time() - start_time) * 1000, 2)
                }
            else:
                error_msg = data.get("Note", data.get("Information", "Unknown error"))
                raise Exception(f"Alpha Vantage API error: {error_msg}")
                
        except Exception as e:
            self.failed_requests += 1
            raise Exception(f"Alpha Vantage realtime error: {str(e)}")
    
    async def get_remaining_calls(self) -> int:
        """Get remaining API calls for the day"""
        # Alpha Vantage has 25 calls/day for free tier, 75 for premium
        # This is a simple estimation
        return max(0, settings.alpha_vantage_rate_limit - self.total_requests)
