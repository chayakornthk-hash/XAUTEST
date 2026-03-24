"""
AI Model Backtesting Runner
Execute backtests and generate reports for XAU AI Model

Usage:
    pytest tests/qaqc/ai_model/test_backtest_runner.py -v
"""

import pytest
import pandas as pd
import numpy as np
from datetime import datetime, timedelta
from typing import Dict, List, Tuple
from dataclasses import dataclass
from enum import Enum


class Direction(Enum):
    UP = "UP"
    DOWN = "DOWN"
    NEUTRAL = "NEUTRAL"


@dataclass
class Prediction:
    direction: Direction
    confidence: float
    target_price: float
    timeframe_hours: int
    timestamp: datetime


@dataclass
class Actual:
    direction: Direction
    actual_price: float
    timestamp: datetime


class AIBacktestRunner:
    """Runner for AI model backtesting"""
    
    # Thresholds from AI_MODEL_TEST_PLAN.md
    ACCURACY_THRESHOLD = 0.60  # 60%
    F1_THRESHOLD = 0.52
    MAPE_THRESHOLD_4H = 0.02   # 2%
    MAPE_THRESHOLD_24H = 0.03  # 3%
    PRECISION_THRESHOLD = 0.55
    RECALL_THRESHOLD = 0.50
    
    def __init__(self, model_endpoint: str = "http://localhost:3000/api/ai", 
                 test_data_path: str = "tests/fixtures/gold_historical.csv"):
        self.model_endpoint = model_endpoint
        self.test_data_path = test_data_path
        self.results = []
    
    def _load_historical_data(self, period_days: int) -> pd.DataFrame:
        """Load historical gold price data"""
        # In real implementation, load from CSV or database
        # For testing, generate mock data
        np.random.seed(42)
        dates = pd.date_range(
            end=datetime.now(),
            periods=period_days * 6,  # 4H intervals
            freq='4H'
        )
        
        base_price = 2000.0
        prices = []
        current_price = base_price
        
        for _ in dates:
            change = np.random.normal(0, 5)
            current_price += change
            prices.append({
                'timestamp': _,
                'open': current_price - abs(np.random.normal(0, 1)),
                'high': current_price + abs(np.random.normal(0, 2)),
                'low': current_price - abs(np.random.normal(0, 2)),
                'close': current_price,
                'volume': np.random.randint(10000, 100000)
            })
        
        return pd.DataFrame(prices)
    
    def _extract_features(self, data: pd.DataFrame) -> Dict:
        """Extract features from historical data for prediction"""
        if len(data) < 20:
            return {}
        
        closes = data['close'].values
        
        # Calculate basic indicators
        sma_20 = np.mean(closes[-20:])
        ema_12 = self._calculate_ema(closes, 12)
        rsi = self._calculate_rsi(closes, 14)
        
        return {
            'current_price': closes[-1],
            'sma_20': sma_20,
            'ema_12': ema_12,
            'rsi': rsi,
            'price_change_24h': (closes[-1] - closes[-6]) / closes[-6] if len(closes) >= 6 else 0,
            'volatility': np.std(closes[-20:])
        }
    
    def _calculate_ema(self, prices: np.ndarray, period: int) -> float:
        """Calculate Exponential Moving Average"""
        if len(prices) < period:
            return prices[-1] if len(prices) > 0 else 0
        
        multiplier = 2 / (period + 1)
        ema = prices[0]
        for price in prices[1:]:
            ema = (price - ema) * multiplier + ema
        return ema
    
    def _calculate_rsi(self, prices: np.ndarray, period: int = 14) -> float:
        """Calculate Relative Strength Index"""
        if len(prices) < period + 1:
            return 50.0
        
        deltas = np.diff(prices)
        gains = np.where(deltas > 0, deltas, 0)
        losses = np.where(deltas < 0, -deltas, 0)
        
        avg_gain = np.mean(gains[-period:])
        avg_loss = np.mean(losses[-period:])
        
        if avg_loss == 0:
            return 100.0
        
        rs = avg_gain / avg_loss
        rsi = 100 - (100 / (1 + rs))
        return rsi
    
    def _get_prediction(self, features: Dict, target_type: str = 'direction') -> Dict:
        """Get prediction from AI model (mock implementation)"""
        if not features:
            return {
                'direction': Direction.NEUTRAL,
                'confidence': 0.5,
                'target_price': 2000.0
            }
        
        # Simple mock prediction logic based on indicators
        price = features['current_price']
        rsi = features['rsi']
        
        if rsi > 60:
            direction = Direction.UP
            confidence = min(0.5 + (rsi - 60) / 100, 0.95)
            target = price * 1.005
        elif rsi < 40:
            direction = Direction.DOWN
            confidence = min(0.5 + (40 - rsi) / 100, 0.95)
            target = price * 0.995
        else:
            direction = Direction.NEUTRAL
            confidence = 0.5
            target = price
        
        return {
            'direction': direction,
            'confidence': confidence,
            'target_price': target
        }
    
    def _get_actual_direction(self, current: pd.Series, future: pd.Series) -> Direction:
        """Determine actual direction based on price change"""
        change_pct = (future['close'] - current['close']) / current['close']
        
        if change_pct > 0.002:  # > 0.2%
            return Direction.UP
        elif change_pct < -0.002:  # < -0.2%
            return Direction.DOWN
        else:
            return Direction.NEUTRAL
    
    def _calculate_classification_metrics(self, 
                                         predictions: List[Direction], 
                                         actuals: List[Direction]) -> Dict:
        """Calculate classification metrics"""
        n = len(predictions)
        if n == 0:
            return {'accuracy': 0, 'precision': 0, 'recall': 0, 'f1': 0}
        
        # Overall accuracy
        correct = sum(1 for p, a in zip(predictions, actuals) if p == a)
        accuracy = correct / n
        
        # Calculate per-class metrics
        classes = [Direction.UP, Direction.DOWN, Direction.NEUTRAL]
        precisions = []
        recalls = []
        
        for cls in classes:
            tp = sum(1 for p, a in zip(predictions, actuals) if p == cls and a == cls)
            fp = sum(1 for p, a in zip(predictions, actuals) if p == cls and a != cls)
            fn = sum(1 for p, a in zip(predictions, actuals) if p != cls and a == cls)
            
            precision = tp / (tp + fp) if (tp + fp) > 0 else 0
            recall = tp / (tp + fn) if (tp + fn) > 0 else 0
            
            precisions.append(precision)
            recalls.append(recall)
        
        # Macro average
        avg_precision = np.mean(precisions)
        avg_recall = np.mean(recalls)
        f1 = 2 * (avg_precision * avg_recall) / (avg_precision + avg_recall) if (avg_precision + avg_recall) > 0 else 0
        
        return {
            'accuracy': accuracy,
            'precision': avg_precision,
            'recall': avg_recall,
            'f1': f1,
            'correct': correct,
            'total': n
        }
    
    def _calculate_mape(self, predictions: List[float], actuals: List[float]) -> float:
        """Calculate Mean Absolute Percentage Error"""
        if len(predictions) == 0:
            return float('inf')
        
        errors = []
        for p, a in zip(predictions, actuals):
            if a != 0:
                errors.append(abs((a - p) / a))
        
        return np.mean(errors) if errors else float('inf')
    
    def _calculate_rmse(self, predictions: List[float], actuals: List[float]) -> float:
        """Calculate Root Mean Square Error"""
        if len(predictions) == 0:
            return float('inf')
        
        squared_errors = [(p - a) ** 2 for p, a in zip(predictions, actuals)]
        return np.sqrt(np.mean(squared_errors))
    
    def run_trend_backtest(self, period_days: int = 90) -> Dict:
        """Run trend prediction backtest"""
        data = self._load_historical_data(period_days)
        
        predictions = []
        actuals = []
        
        step = 1  # Every 4 hours
        for i in range(20, len(data) - step, step):
            features = self._extract_features(data.iloc[:i+1])
            
            pred = self._get_prediction(features)
            predictions.append(pred['direction'])
            
            actual = self._get_actual_direction(data.iloc[i], data.iloc[i + step])
            actuals.append(actual)
        
        metrics = self._calculate_classification_metrics(predictions, actuals)
        
        return {
            'period_days': period_days,
            'total_predictions': len(predictions),
            'accuracy': metrics['accuracy'],
            'precision': metrics['precision'],
            'recall': metrics['recall'],
            'f1_score': metrics['f1'],
            'correct': metrics['correct'],
            'passed': metrics['accuracy'] >= self.ACCURACY_THRESHOLD and metrics['f1'] >= self.F1_THRESHOLD
        }
    
    def run_price_target_backtest(self, timeframe_hours: int = 4) -> Dict:
        """Run price target prediction backtest"""
        data = self._load_historical_data(180)
        
        predictions = []
        actuals = []
        
        step = max(1, timeframe_hours // 4)
        
        for i in range(20, len(data) - step, step):
            features = self._extract_features(data.iloc[:i+1])
            
            pred = self._get_prediction(features, target_type='price')
            predictions.append(pred['target_price'])
            
            actual = data.iloc[i + step]['close']
            actuals.append(actual)
        
        mape = self._calculate_mape(predictions, actuals)
        rmse = self._calculate_rmse(predictions, actuals)
        
        threshold = self.MAPE_THRESHOLD_4H if timeframe_hours == 4 else self.MAPE_THRESHOLD_24H
        
        return {
            'timeframe_hours': timeframe_hours,
            'total_predictions': len(predictions),
            'mape': mape,
            'rmse': rmse,
            'passed': mape <= threshold
        }
    
    def run_full_backtest_suite(self) -> Dict:
        """Run complete backtest suite"""
        results = {
            'timestamp': datetime.now().isoformat(),
            'trend_backtest': self.run_trend_backtest(90),
            'price_4h_backtest': self.run_price_target_backtest(4),
            'price_24h_backtest': self.run_price_target_backtest(24),
        }
        
        results['overall_passed'] = all([
            results['trend_backtest']['passed'],
            results['price_4h_backtest']['passed'],
            results['price_24h_backtest']['passed']
        ])
        
        return results


# ============================================================================
# Test Cases
# ============================================================================

class TestAIBacktestThresholds:
    """Test cases for AI model accuracy thresholds (TC-AIM-001 to TC-AIM-003)"""
    
    @pytest.fixture
    def runner(self):
        return AIBacktestRunner(
            model_endpoint="http://localhost:3000/api/ai",
            test_data_path="tests/fixtures/gold_historical.csv"
        )
    
    def test_trend_prediction_accuracy(self, runner):
        """TC-AIM-001: Trend direction accuracy must be ≥ 60% and F1 ≥ 0.52"""
        result = runner.run_trend_backtest(period_days=90)
        
        print(f"\nTrend Backtest Results:")
        print(f"  Accuracy: {result['accuracy']:.2%} (threshold: 60%)")
        print(f"  F1-Score: {result['f1_score']:.3f} (threshold: 0.52)")
        print(f"  Total Predictions: {result['total_predictions']}")
        
        assert result['accuracy'] >= 0.60, \
            f"Accuracy {result['accuracy']:.2%} below threshold 60%"
        assert result['f1_score'] >= 0.52, \
            f"F1-Score {result['f1_score']:.3f} below threshold 0.52"
    
    def test_price_target_4h_mape(self, runner):
        """TC-AIM-002: 4H price target MAPE must be ≤ 2%"""
        result = runner.run_price_target_backtest(timeframe_hours=4)
        
        print(f"\n4H Price Target Backtest Results:")
        print(f"  MAPE: {result['mape']:.2%} (threshold: 2%)")
        print(f"  RMSE: ${result['rmse']:.2f}")
        print(f"  Total Predictions: {result['total_predictions']}")
        
        assert result['mape'] <= 0.02, \
            f"MAPE {result['mape']:.2%} exceeds threshold 2%"
    
    def test_price_target_24h_mape(self, runner):
        """TC-AIM-003: 24H price target MAPE must be ≤ 3%"""
        result = runner.run_price_target_backtest(timeframe_hours=24)
        
        print(f"\n24H Price Target Backtest Results:")
        print(f"  MAPE: {result['mape']:.2%} (threshold: 3%)")
        print(f"  RMSE: ${result['rmse']:.2f}")
        print(f"  Total Predictions: {result['total_predictions']}")
        
        assert result['mape'] <= 0.03, \
            f"MAPE {result['mape']:.2%} exceeds threshold 3%"
    
    def test_full_backtest_suite(self, runner):
        """Run complete backtest suite and verify all thresholds"""
        results = runner.run_full_backtest_suite()
        
        print(f"\n{'='*60}")
        print("Full Backtest Suite Results")
        print(f"{'='*60}")
        
        trend = results['trend_backtest']
        price_4h = results['price_4h_backtest']
        price_24h = results['price_24h_backtest']
        
        print(f"\nTrend Prediction:")
        print(f"  Accuracy: {trend['accuracy']:.2%} {'✅' if trend['accuracy'] >= 0.60 else '❌'}")
        print(f"  F1-Score: {trend['f1_score']:.3f} {'✅' if trend['f1_score'] >= 0.52 else '❌'}")
        
        print(f"\n4H Price Target:")
        print(f"  MAPE: {price_4h['mape']:.2%} {'✅' if price_4h['mape'] <= 0.02 else '❌'}")
        
        print(f"\n24H Price Target:")
        print(f"  MAPE: {price_24h['mape']:.2%} {'✅' if price_24h['mape'] <= 0.03 else '❌'}")
        
        print(f"\nOverall: {'✅ PASSED' if results['overall_passed'] else '❌ FAILED'}")
        print(f"{'='*60}")
        
        assert results['overall_passed'], "One or more backtests failed threshold requirements"


if __name__ == "__main__":
    pytest.main([__file__, "-v", "-s"])
