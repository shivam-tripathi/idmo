"""
IDMO Backend Configuration
"""
from pydantic_settings import BaseSettings, SettingsConfigDict
from typing import Optional, List
from pydantic import model_validator, Field, AliasChoices

SUPPORTED_ELEVENLABS_STREAMING_TTS_OUTPUT_FORMATS = {
    "mp3_22050_32",
    "mp3_44100_32",
    "mp3_44100_64",
    "mp3_44100_96",
    "mp3_44100_128",
    "pcm_16000",
    "pcm_22050",
    "pcm_24000",
    "pcm_44100",
}


class Settings(BaseSettings):
    # Anthropic API Configuration (for cloud models)
    anthropic_api_key: Optional[str] = None
    anthropic_model: str = Field(
        default="claude-3-5-sonnet-20241022",
        validation_alias=AliasChoices("anthropic_model", "claude_model")
    )
    anthropic_assessment_model: Optional[str] = Field(
        default="claude-3-5-haiku-20241022",
        validation_alias=AliasChoices("anthropic_assessment_model", "claude_assessment_model")
    )

    # Google API Configuration (for Gemini models via ADK)
    google_api_provider: str = "ai_studio"  # ai_studio | vertex_ai
    google_api_key: Optional[str] = Field(
        default=None,
        validation_alias=AliasChoices("google_api_key", "gemini_api_key"),
    )
    google_vertex_project: Optional[str] = None
    google_vertex_location: str = "us-central1"
    google_model: str = Field(
        default="gemini-2.5-flash",
        validation_alias=AliasChoices("google_model", "gemini_model")
    )
    google_assessment_model: Optional[str] = Field(
        default="gemini-2.5-flash",
        validation_alias=AliasChoices("google_assessment_model", "gemini_assessment_model")
    )

    # Gemini API Configuration (for audio transcription/synthesis)
    gemini_api_key: Optional[str] = Field(
        default=None,
        validation_alias=AliasChoices("gemini_api_key", "google_api_key"),
    )
    gemini_audio_model: str = "gemini-2.5-flash"
    gemini_tts_model: str = "gemini-2.5-flash-preview-tts"
    gemini_tts_voice: str = "Kore"
    gemini_tts_sample_rate: int = 24000

    # OpenAI API Configuration (for speech)
    openai_api_key: Optional[str] = None
    openai_base_url: str = "https://api.openai.com/v1"
    openai_stt_model: str = "whisper-1"
    openai_tts_model: str = "tts-1"
    openai_tts_voice: str = "alloy"
    openai_tts_format: str = "wav"
    openai_tts_sample_rate: int = 24000

    # ElevenLabs API Configuration
    elevenlabs_api_key: Optional[str] = None

    # Speech-to-Text settings
    elevenlabs_stt_model: str = "scribe_v2"  # ElevenLabs Scribe model
    elevenlabs_language_code: str = "eng"  # Language code (eng, spa, fra, etc.)
    elevenlabs_tag_audio_events: bool = False  # Tag laughter, applause, etc.
    elevenlabs_diarize: bool = False  # Annotate who is speaking

    # Text-to-Speech settings
    elevenlabs_tts_model: str = "eleven_turbo_v2_5"  # Low latency model
    elevenlabs_tts_voice_id: str = "pNInz6obpgDQGcFmaJgB"  # Adam voice
    elevenlabs_tts_output_format: str = "pcm_24000"  # Output format (PCM for WAV wrapping)
    elevenlabs_tts_stability: float = 0.5  # Voice consistency (0.0-1.0)
    elevenlabs_tts_similarity_boost: float = 0.75  # Voice distinctiveness (0.0-1.0)
    elevenlabs_tts_style: float = 0.0  # Speaking style intensity (0.0-1.0)
    elevenlabs_tts_use_speaker_boost: bool = True  # Enhanced voice clarity

    # Streaming STT settings (client-side streaming)
    elevenlabs_enable_streaming_stt: bool = False  # Enable client-side streaming STT
    # Streaming TTS settings (client-side streaming via WebSocket)
    elevenlabs_enable_streaming_tts: bool = True  # Enable client-side streaming TTS
    elevenlabs_streaming_tts_output_format: str = "pcm_24000"  # Raw PCM for lowest-latency progressive playback
    # Enable use of the ElevenLabs Flutter SDK on clients when true
    elevenlabs_client_sdk_enabled: bool = False  # Controlled by backend to toggle client SDK usage

    # API Configuration
    api_host: str = "0.0.0.0"
    api_port: int = 8000

    # MongoDB Configuration
    mongo_enabled: bool = True
    mongo_uri: str = "mongodb://localhost:27017"
    mongo_db: str = "idmo"

    # TTS Configuration
    tts_enabled: bool = True
    kokoro_voice: str = "af_heart"
    kokoro_sample_rate: int = 24000
    stt_provider: str = "elevenlabs"
    tts_provider: str = "elevenlabs"
    voice_processing_mode: str = "transcript_first"  # transcript_first | llm_audio_passthrough
    voice_background_transcription: bool = True

    # JWT / Auth
    jwt_secret: str
    jwt_algorithm: str = "HS256"
    access_token_expire_minutes: int = 30
    refresh_token_expire_days: int = 7
    google_client_id: Optional[str] = None
    allow_origins: List[str] = ["*"]

    # Model Parameters
    max_tokens: int = 4096
    temperature: float = 0.7
    orchestration_backend: str = "anthropic"

    # Logging
    log_level: str = "INFO"

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    @property
    def client_api_key(self) -> str:
        """Get API key for the active orchestration client"""
        if self.orchestration_backend == "google_adk":
            if self.google_api_provider == "vertex_ai":
                return ""
            return self.google_api_key or ""
        return self.anthropic_api_key or ""

    @property
    def model_name(self) -> str:
        """Get active model name for the orchestration backend"""
        if self.orchestration_backend == "google_adk":
            return self.google_model
        return self.anthropic_model

    @property
    def assessment_model_name(self) -> str:
        """Get model name for rubric-based assessment."""
        if self.orchestration_backend == "google_adk":
            return self.google_assessment_model or self.google_model
        return self.anthropic_assessment_model or self.anthropic_model

    @property
    def orchestration_supports_audio_input(self) -> bool:
        """Whether active orchestration backend can accept raw audio input."""
        return self.orchestration_backend == "google_adk"

    @model_validator(mode='after')
    def validate_jwt_secret(self) -> 'Settings':
        if not self.jwt_secret or self.jwt_secret == "change-me-in-production":
            raise ValueError("JWT_SECRET must be set to a strong value in .env")

        # Validate Orchestration Backend Keys
        if self.orchestration_backend == "anthropic" and not self.anthropic_api_key:
            raise ValueError("ANTHROPIC_API_KEY must be set for anthropic backend")
        if self.google_api_provider not in {"ai_studio", "vertex_ai"}:
            raise ValueError("GOOGLE_API_PROVIDER must be 'ai_studio' or 'vertex_ai'")
        if self.orchestration_backend == "google_adk":
            if self.google_api_provider == "vertex_ai":
                if not self.google_vertex_project:
                    raise ValueError(
                        "GOOGLE_VERTEX_PROJECT must be set when ORCHESTRATION_BACKEND=google_adk "
                        "and GOOGLE_API_PROVIDER=vertex_ai"
                    )
            elif not self.google_api_key:
                raise ValueError("GOOGLE_API_KEY must be set for google_adk backend")

        if not self.mongo_enabled:
            raise ValueError("MONGO must be enabled (mongo_enabled=true)")
        if not self.mongo_uri or not self.mongo_db:
            raise ValueError("MONGO_URI and MONGO_DB must be set")

        # Validate audio provider API keys
        if self.stt_provider == "elevenlabs" and not self.elevenlabs_api_key:
            raise ValueError(
                "ELEVENLABS_API_KEY must be set when STT_PROVIDER=elevenlabs. "
                "Either provide the API key or change STT_PROVIDER to 'gemini' or 'openai'."
            )
        if self.tts_provider == "elevenlabs" and not self.elevenlabs_api_key:
            raise ValueError(
                "ELEVENLABS_API_KEY must be set when TTS_PROVIDER=elevenlabs. "
                "Either provide the API key or change TTS_PROVIDER to 'gemini', 'kokoro', or 'openai'."
            )
        if self.stt_provider == "gemini":
            if self.google_api_provider == "vertex_ai":
                if not self.google_vertex_project:
                    raise ValueError(
                        "GOOGLE_VERTEX_PROJECT must be set when STT_PROVIDER=gemini "
                        "and GOOGLE_API_PROVIDER=vertex_ai."
                    )
            elif not self.gemini_api_key:
                raise ValueError(
                    "GEMINI_API_KEY must be set when STT_PROVIDER=gemini. "
                    "Either provide the API key or change STT_PROVIDER to 'elevenlabs' or 'openai'."
                )
        if self.tts_provider == "gemini":
            if self.google_api_provider == "vertex_ai":
                if not self.google_vertex_project:
                    raise ValueError(
                        "GOOGLE_VERTEX_PROJECT must be set when TTS_PROVIDER=gemini "
                        "and GOOGLE_API_PROVIDER=vertex_ai."
                    )
            elif not self.gemini_api_key:
                raise ValueError(
                    "GEMINI_API_KEY must be set when TTS_PROVIDER=gemini. "
                    "Either provide the API key or change TTS_PROVIDER to 'elevenlabs', 'kokoro', or 'openai'."
                )
        if self.stt_provider == "openai" and not self.openai_api_key:
            raise ValueError(
                "OPENAI_API_KEY must be set when STT_PROVIDER=openai. "
                "Either provide the API key or change STT_PROVIDER to 'elevenlabs' or 'gemini'."
            )
        if self.tts_provider == "openai" and not self.openai_api_key:
            raise ValueError(
                "OPENAI_API_KEY must be set when TTS_PROVIDER=openai. "
                "Either provide the API key or change TTS_PROVIDER to 'elevenlabs', 'gemini', or 'kokoro'."
            )
        if (
            self.elevenlabs_enable_streaming_tts
            and self.tts_provider == "elevenlabs"
            and self.elevenlabs_streaming_tts_output_format
            not in SUPPORTED_ELEVENLABS_STREAMING_TTS_OUTPUT_FORMATS
        ):
            raise ValueError(
                "ELEVENLABS_STREAMING_TTS_OUTPUT_FORMAT must be one of "
                f"{sorted(SUPPORTED_ELEVENLABS_STREAMING_TTS_OUTPUT_FORMATS)}, "
                f"got '{self.elevenlabs_streaming_tts_output_format}'."
            )

        if self.voice_processing_mode not in {"transcript_first", "llm_audio_passthrough"}:
            raise ValueError(
                "VOICE_PROCESSING_MODE must be 'transcript_first' or 'llm_audio_passthrough'"
            )

        return self


settings = Settings()


def get_settings() -> Settings:
    """Get settings instance"""
    return settings
