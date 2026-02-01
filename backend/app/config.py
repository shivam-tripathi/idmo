"""
IDMO Backend Configuration
"""
from pydantic_settings import BaseSettings, SettingsConfigDict
from typing import Optional


class Settings(BaseSettings):
    # Mode Selection
    use_ollama: bool = True  # Set to False to use Anthropic API

    # Ollama Configuration (for local models)
    ollama_base_url: str = "http://localhost:11434"
    ollama_model: str = "gemma3:latest"

    # Anthropic API Configuration (for cloud models)
    anthropic_api_key: Optional[str] = None
    anthropic_model: str = "claude-3-5-sonnet-20241022"

    # API Configuration
    api_host: str = "0.0.0.0"
    api_port: int = 8000

    # MongoDB Configuration
    mongo_enabled: bool = False
    mongo_uri: str = "mongodb://localhost:27017"
    mongo_db: str = "idmo"

    # Model Parameters
    max_tokens: int = 4096
    temperature: float = 0.7

    # Logging
    log_level: str = "INFO"

    model_config = SettingsConfigDict(env_file=".env")

    @property
    def client_base_url(self) -> Optional[str]:
        """Get base URL for Anthropic client"""
        return self.ollama_base_url if self.use_ollama else None

    @property
    def client_api_key(self) -> str:
        """Get API key for Anthropic client"""
        return "ollama" if self.use_ollama else (self.anthropic_api_key or "")

    @property
    def model_name(self) -> str:
        """Get active model name"""
        return self.ollama_model if self.use_ollama else self.anthropic_model


settings = Settings()


def get_settings() -> Settings:
    """Get settings instance"""
    return settings
