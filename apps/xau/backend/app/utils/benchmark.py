"""Benchmark utility for data sources and models"""
import asyncio
import time
from typing import Dict, Any, List
from datetime import datetime, timedelta
import json


class DataSourceBenchmark:
    """Benchmark data source performance"""
    
    def __init__(self):
        self.results = []
    
    async def benchmark_data_source(
        self, 
        data_source, 
        symbol: str = "XAUUSD",
        test_runs: int = 10
    ) -> Dict[str, Any]:
        """
        Benchmark a data source
        
        Args:
            data_source: Data source instance
            symbol: Symbol to test
            test_runs: Number of test iterations
        """
        print(f"Benchmarking {data_source.name}...")
        
        # Test OHLCV fetch
        ohlcv_latencies = []
        ohlcv_errors = 0
        
        for i in range(test_runs):
            try:
                start = time.time()
                df = await data_source.fetch_ohlcv(
                    symbol=symbol,
                    interval="1d",
                    start_date=datetime.now() - timedelta(days=30),
                    end_date=datetime.now()
                )
                elapsed = (time.time() - start) * 1000
                ohlcv_latencies.append(elapsed)
            except Exception as e:
                ohlcv_errors += 1
                print(f"  OHLCV error run {i+1}: {e}")
        
        # Test realtime fetch
        realtime_latencies = []
        realtime_errors = 0
        
        for i in range(test_runs):
            try:
                start = time.time()
                data = await data_source.fetch_realtime(symbol)
                elapsed = (time.time() - start) * 1000
                realtime_latencies.append(elapsed)
                await asyncio.sleep(0.5)  # Rate limit protection
            except Exception as e:
                realtime_errors += 1
                print(f"  Realtime error run {i+1}: {e}")
        
        # Calculate statistics
        def calc_stats(latencies: List[float]) -> Dict[str, float]:
            if not latencies:
                return {"avg": 0, "min": 0, "max": 0, "p95": 0, "p99": 0}
            latencies_sorted = sorted(latencies)
            n = len(latencies_sorted)
            return {
                "avg": round(sum(latencies) / n, 2),
                "min": round(min(latencies), 2),
                "max": round(max(latencies), 2),
                "p95": round(latencies_sorted[int(n * 0.95)], 2) if n > 1 else latencies_sorted[0],
                "p99": round(latencies_sorted[int(n * 0.99)], 2) if n > 1 else latencies_sorted[0]
            }
        
        result = {
            "source_name": data_source.name,
            "timestamp": datetime.now().isoformat(),
            "symbol": symbol,
            "test_runs": test_runs,
            "ohlcv": {
                "latencies_ms": calc_stats(ohlcv_latencies),
                "success_rate": round((test_runs - ohlcv_errors) / test_runs * 100, 2),
                "errors": ohlcv_errors
            },
            "realtime": {
                "latencies_ms": calc_stats(realtime_latencies),
                "success_rate": round((test_runs - realtime_errors) / test_runs * 100, 2),
                "errors": realtime_errors
            },
            "overall_stats": data_source.get_stats()
        }
        
        self.results.append(result)
        return result
    
    def save_results(self, filepath: str):
        """Save benchmark results to JSON"""
        with open(filepath, "w") as f:
            json.dump(self.results, f, indent=2)
    
    def print_summary(self):
        """Print benchmark summary"""
        print("\n" + "=" * 60)
        print("DATA SOURCE BENCHMARK SUMMARY")
        print("=" * 60)
        
        for result in self.results:
            print(f"\n{result['source_name']}:")
            print(f"  OHLCV Avg Latency: {result['ohlcv']['latencies_ms']['avg']} ms")
            print(f"  OHLCV Success Rate: {result['ohlcv']['success_rate']}%")
            print(f"  Realtime Avg Latency: {result['realtime']['latencies_ms']['avg']} ms")
            print(f"  Realtime Success Rate: {result['realtime']['success_rate']}%")


async def run_full_benchmark():
    """Run full benchmark comparing all data sources"""
    from app.services.yahoo_finance import YahooFinanceSource
    from app.services.alpha_vantage import AlphaVantageSource
    
    benchmark = DataSourceBenchmark()
    
    # Benchmark Yahoo Finance
    yahoo = YahooFinanceSource()
    yahoo_results = await benchmark.benchmark_data_source(yahoo, test_runs=5)
    
    # Benchmark Alpha Vantage (limited to 5 calls for free tier)
    alpha = AlphaVantageSource()
    alpha_results = await benchmark.benchmark_data_source(alpha, test_runs=3)
    
    benchmark.print_summary()
    
    return {
        "yahoo_finance": yahoo_results,
        "alpha_vantage": alpha_results
    }


if __name__ == "__main__":
    results = asyncio.run(run_full_benchmark())
    print("\nBenchmark complete!")
