from pydantic_settings import BaseSettings
from typing import Optional


class Settings(BaseSettings):
    """Application configuration"""
    app_env: str = "development"
    log_level: str = "INFO"
    
    # API Keys
    alpha_vantage_api_key: Optional[str] = None
    
    # Redis
    redis_url: str = "redis://localhost:6379/0"
    cache_ttl: int = 300
    
    # Rate Limiting (requests per day)
    yahoo_rate_limit: int = 2000
    alpha_vantage_rate_limit: int = 500
    
    class Config:
        env_file = ".env"
        env_file_encoding = "utf-8"


settings = Settings()
