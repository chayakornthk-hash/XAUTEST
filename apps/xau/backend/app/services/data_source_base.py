"""Base class for data sources"""
from abc import ABC, abstractmethod
from typing import Optional, Dict, Any, List
import pandas as pd
from datetime import datetime
import time


class DataSourceBase(ABC):
    """Abstract base class for gold price data sources"""
    
    def __init__(self, name: str):
        self.name = name
        self.rate_limit_remaining: Optional[int] = None
        self.last_request_time: Optional[float] = None
        self.total_requests: int = 0
        self.failed_requests: int = 0
        self.latency_ms: List[float] = []
    
    @abstractmethod
    async def fetch_ohlcv(
        self, 
        symbol: str = "XAUUSD", 
        interval: str = "1d",
        start_date: Optional[datetime] = None,
        end_date: Optional[datetime] = None
    ) -> pd.DataFrame:
        """Fetch OHLCV data"""
        pass
    
    @abstractmethod
    async def fetch_realtime(self, symbol: str = "XAUUSD") -> Dict[str, Any]:
        """Fetch real-time price"""
        pass
    
    def get_stats(self) -> Dict[str, Any]:
        """Get data source statistics"""
        avg_latency = sum(self.latency_ms) / len(self.latency_ms) if self.latency_ms else 0
        return {
            "name": self.name,
            "total_requests": self.total_requests,
            "failed_requests": self.failed_requests,
            "success_rate": (self.total_requests - self.failed_requests) / max(self.total_requests, 1) * 100,
            "avg_latency_ms": round(avg_latency, 2),
            "rate_limit_remaining": self.rate_limit_remaining
        }
    
    def _record_latency(self, start_time: float):
        """Record request latency"""
        self.latency_ms.append((time.time() - start_time) * 1000)
        # Keep only last 100 measurements
        self.latency_ms = self.latency_ms[-100:]
