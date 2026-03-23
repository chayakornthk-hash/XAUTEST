"""AI Model for Gold Price Prediction (PoC)"""
import numpy as np
import pandas as pd
from typing import Dict, Any, List, Tuple, Optional
from sklearn.ensemble import RandomForestRegressor, RandomForestClassifier
from sklearn.preprocessing import StandardScaler
from sklearn.model_selection import train_test_split
from sklearn.metrics import mean_squared_error, accuracy_score, classification_report
import xgboost as xgb
from datetime import datetime, timedelta
import joblib
import os


class GoldPricePredictor:
    """Gold price prediction using ML models"""
    
    def __init__(self, model_type: str = "xgboost"):
        """
        Initialize predictor
        
        Args:
            model_type: "xgboost", "random_forest", or "ensemble"
        """
        self.model_type = model_type
        self.model = None
        self.scaler = StandardScaler()
        self.feature_columns = []
        self.metrics = {}
        self.is_trained = False
    
    def _engineer_features(self, df: pd.DataFrame) -> pd.DataFrame:
        """Create technical indicators as features"""
        df = df.copy()
        
        # Price-based features
        df["returns"] = df["close"].pct_change()
        df["log_returns"] = np.log(df["close"] / df["close"].shift(1))
        
        # Moving averages
        for period in [5, 10, 20, 50]:
            df[f"ma_{period}"] = df["close"].rolling(window=period).mean()
            df[f"ma_ratio_{period}"] = df["close"] / df[f"ma_{period}"]
        
        # Volatility
        df["volatility_20"] = df["returns"].rolling(window=20).std()
        
        # RSI (Relative Strength Index)
        delta = df["close"].diff()
        gain = (delta.where(delta > 0, 0)).rolling(window=14).mean()
        loss = (-delta.where(delta < 0, 0)).rolling(window=14).mean()
        rs = gain / loss
        df["rsi_14"] = 100 - (100 / (1 + rs))
        
        # MACD
        ema_12 = df["close"].ewm(span=12).mean()
        ema_26 = df["close"].ewm(span=26).mean()
        df["macd"] = ema_12 - ema_26
        df["macd_signal"] = df["macd"].ewm(span=9).mean()
        df["macd_histogram"] = df["macd"] - df["macd_signal"]
        
        # Bollinger Bands
        df["bb_middle"] = df["close"].rolling(window=20).mean()
        bb_std = df["close"].rolling(window=20).std()
        df["bb_upper"] = df["bb_middle"] + (bb_std * 2)
        df["bb_lower"] = df["bb_middle"] - (bb_std * 2)
        df["bb_position"] = (df["close"] - df["bb_lower"]) / (df["bb_upper"] - df["bb_lower"])
        
        # Price position
        df["high_low_range"] = df["high"] - df["low"]
        df["body_size"] = abs(df["close"] - df["open"])
        df["upper_shadow"] = df["high"] - df[["close", "open"]].max(axis=1)
        df["lower_shadow"] = df[["close", "open"]].min(axis=1) - df["low"]
        
        return df.dropna()
    
    def prepare_data(
        self, 
        df: pd.DataFrame, 
        prediction_horizon: int = 1,
        target_type: str = "regression"  # "regression" or "classification"
    ) -> Tuple[np.ndarray, np.ndarray, List[str]]:
        """
        Prepare data for training/prediction
        
        Args:
            df: OHLCV dataframe
            prediction_horizon: Number of periods ahead to predict
            target_type: Type of prediction task
        """
        df = self._engineer_features(df)
        
        # Define feature columns (exclude non-feature columns)
        exclude_cols = ["open", "high", "low", "close", "volume", "symbol", "interval", "source"]
        self.feature_columns = [col for col in df.columns if col not in exclude_cols]
        
        X = df[self.feature_columns].values
        
        if target_type == "regression":
            # Predict future price
            y = df["close"].shift(-prediction_horizon).values
        else:
            # Predict direction (up/down)
            future_returns = df["close"].shift(-prediction_horizon).pct_change().values
            y = (future_returns > 0).astype(int)
        
        # Remove NaN values
        valid_idx = ~(np.isnan(X).any(axis=1) | np.isnan(y))
        X = X[valid_idx]
        y = y[valid_idx]
        
        return X, y, self.feature_columns
    
    def train(
        self, 
        df: pd.DataFrame, 
        prediction_horizon: int = 1,
        target_type: str = "regression",
        test_size: float = 0.2
    ) -> Dict[str, Any]:
        """
        Train the model
        
        Returns:
            Dictionary with training metrics
        """
        X, y, features = self.prepare_data(df, prediction_horizon, target_type)
        
        # Split data
        X_train, X_test, y_train, y_test = train_test_split(
            X, y, test_size=test_size, shuffle=False
        )
        
        # Scale features
        X_train_scaled = self.scaler.fit_transform(X_train)
        X_test_scaled = self.scaler.transform(X_test)
        
        # Initialize and train model
        if self.model_type == "xgboost":
            if target_type == "regression":
                self.model = xgb.XGBRegressor(
                    n_estimators=100,
                    max_depth=6,
                    learning_rate=0.1,
                    random_state=42
                )
            else:
                self.model = xgb.XGBClassifier(
                    n_estimators=100,
                    max_depth=6,
                    learning_rate=0.1,
                    random_state=42
                )
        elif self.model_type == "random_forest":
            if target_type == "regression":
                self.model = RandomForestRegressor(
                    n_estimators=100,
                    max_depth=10,
                    random_state=42
                )
            else:
                self.model = RandomForestClassifier(
                    n_estimators=100,
                    max_depth=10,
                    random_state=42
                )
        
        # Train
        self.model.fit(X_train_scaled, y_train)
        
        # Evaluate
        y_pred = self.model.predict(X_test_scaled)
        
        if target_type == "regression":
            mse = mean_squared_error(y_test, y_pred)
            rmse = np.sqrt(mse)
            mape = np.mean(np.abs((y_test - y_pred) / y_test)) * 100
            
            self.metrics = {
                "mse": mse,
                "rmse": rmse,
                "mape": mape,
                "test_samples": len(y_test)
            }
        else:
            accuracy = accuracy_score(y_test, y_pred)
            self.metrics = {
                "accuracy": accuracy,
                "classification_report": classification_report(y_test, y_pred, output_dict=True),
                "test_samples": len(y_test)
            }
        
        self.is_trained = True
        
        # Feature importance
        if hasattr(self.model, "feature_importances_"):
            self.metrics["feature_importance"] = dict(zip(
                features, 
                self.model.feature_importances_.tolist()
            ))
        
        return self.metrics
    
    def predict(self, df: pd.DataFrame) -> Dict[str, Any]:
        """Make prediction on new data"""
        if not self.is_trained:
            raise ValueError("Model must be trained before prediction")
        
        df = self._engineer_features(df)
        
        # Get latest data point
        latest = df[self.feature_columns].iloc[-1:].values
        latest_scaled = self.scaler.transform(latest)
        
        prediction = self.model.predict(latest_scaled)[0]
        
        # Get prediction probability if available
        if hasattr(self.model, "predict_proba"):
            probabilities = self.model.predict_proba(latest_scaled)[0]
            confidence = max(probabilities)
        else:
            confidence = None
        
        return {
            "prediction": prediction,
            "confidence": confidence,
            "timestamp": datetime.now().isoformat(),
            "last_price": df["close"].iloc[-1],
            "model_type": self.model_type
        }
    
    def save(self, path: str):
        """Save model to disk"""
        if not self.is_trained:
            raise ValueError("Cannot save untrained model")
        
        model_data = {
            "model": self.model,
            "scaler": self.scaler,
            "feature_columns": self.feature_columns,
            "metrics": self.metrics,
            "model_type": self.model_type
        }
        joblib.dump(model_data, path)
    
    def load(self, path: str):
        """Load model from disk"""
        model_data = joblib.load(path)
        self.model = model_data["model"]
        self.scaler = model_data["scaler"]
        self.feature_columns = model_data["feature_columns"]
        self.metrics = model_data["metrics"]
        self.model_type = model_data["model_type"]
        self.is_trained = True


class ModelBenchmark:
    """Benchmark multiple models"""
    
    @staticmethod
    def compare_models(df: pd.DataFrame, prediction_horizon: int = 1) -> Dict[str, Any]:
        """Compare XGBoost vs Random Forest"""
        results = {}
        
        for model_type in ["xgboost", "random_forest"]:
            predictor = GoldPricePredictor(model_type=model_type)
            metrics = predictor.train(df, prediction_horizon=prediction_horizon)
            
            results[model_type] = {
                "metrics": metrics,
                "model": predictor
            }
        
        return results
