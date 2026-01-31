"""
IDMO Backend Configuration
"""
from pydantic_settings import BaseSettings, SettingsConfigDict
from typing import Optional


class Settings(BaseSettings):
    # API Configuration
    anthropic_api_key: Optional[str] = None  # Made optional for testing without API key
    api_host: str = "0.0.0.0"
    api_port: int = 8000
    
    # Claude Configuration
    claude_model: str = "claude-3-5-sonnet-20241022"
    max_tokens: int = 4096
    temperature: float = 0.7
    
    # Logging
    log_level: str = "INFO"
    
    model_config = SettingsConfigDict(env_file=".env")


settings = Settings()
