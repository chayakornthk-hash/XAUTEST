"""Yahoo Finance Data Source"""
import yfinance as yf
import pandas as pd
from datetime import datetime, timedelta
from typing import Optional, Dict, Any
import asyncio
import time
from .data_source_base import DataSourceBase


class YahooFinanceSource(DataSourceBase):
    """Yahoo Finance data source implementation"""
    
    # Interval mapping
    INTERVAL_MAP = {
        "1m": "1m",
        "5m": "5m",
        "15m": "15m",
        "30m": "30m",
        "1h": "1h",
        "1d": "1d",
        "1wk": "1wk",
        "1mo": "1mo"
    }
    
    def __init__(self):
        super().__init__("Yahoo Finance")
        self.symbol_map = {
            "XAUUSD": "GC=F",  # Gold Futures
            "XAGUSD": "SI=F",  # Silver Futures
        }
    
    def _get_ticker_symbol(self, symbol: str) -> str:
        """Map symbol to Yahoo Finance ticker"""
        return self.symbol_map.get(symbol, symbol)
    
    async def fetch_ohlcv(
        self, 
        symbol: str = "XAUUSD", 
        interval: str = "1d",
        start_date: Optional[datetime] = None,
        end_date: Optional[datetime] = None
    ) -> pd.DataFrame:
        """Fetch OHLCV data from Yahoo Finance"""
        start_time = time.time()
        self.total_requests += 1
        
        try:
            ticker_symbol = self._get_ticker_symbol(symbol)
            ticker = yf.Ticker(ticker_symbol)
            
            # Default to last 1 year if no dates specified
            if not end_date:
                end_date = datetime.now()
            if not start_date:
                start_date = end_date - timedelta(days=365)
            
            # Run in thread pool to avoid blocking
            loop = asyncio.get_event_loop()
            df = await loop.run_in_executor(
                None,
                lambda: ticker.history(
                    start=start_date,
                    end=end_date,
                    interval=self.INTERVAL_MAP.get(interval, "1d")
                )
            )
            
            self._record_latency(start_time)
            
            # Standardize column names
            df = df.rename(columns={
                "Open": "open",
                "High": "high",
                "Low": "low",
                "Close": "close",
                "Volume": "volume"
            })
            
            # Add metadata
            df["symbol"] = symbol
            df["interval"] = interval
            df["source"] = self.name
            
            return df
            
        except Exception as e:
            self.failed_requests += 1
            raise Exception(f"Yahoo Finance fetch error: {str(e)}")
    
    async def fetch_realtime(self, symbol: str = "XAUUSD") -> Dict[str, Any]:
        """Fetch real-time price from Yahoo Finance"""
        start_time = time.time()
        self.total_requests += 1
        
        try:
            ticker_symbol = self._get_ticker_symbol(symbol)
            ticker = yf.Ticker(ticker_symbol)
            
            loop = asyncio.get_event_loop()
            info = await loop.run_in_executor(None, lambda: ticker.info)
            
            self._record_latency(start_time)
            
            return {
                "symbol": symbol,
                "price": info.get("regularMarketPrice", 0),
                "change": info.get("regularMarketChange", 0),
                "change_percent": info.get("regularMarketChangePercent", 0),
                "timestamp": datetime.now().isoformat(),
                "source": self.name,
                "latency_ms": round((time.time() - start_time) * 1000, 2)
            }
            
        except Exception as e:
            self.failed_requests += 1
            raise Exception(f"Yahoo Finance realtime error: {str(e)}")
    
    async def fetch_multiple_symbols(self, symbols: list) -> Dict[str, Any]:
        """Fetch multiple symbols at once"""
        results = {}
        for symbol in symbols:
            try:
                results[symbol] = await self.fetch_realtime(symbol)
            except Exception as e:
                results[symbol] = {"error": str(e)}
        return results
