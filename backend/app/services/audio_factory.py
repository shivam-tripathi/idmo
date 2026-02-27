"""Audio provider abstraction for STT and TTS."""
from __future__ import annotations

from functools import lru_cache
from typing import Protocol

from app.config import get_settings
from app.services.gemini_audio_service import GeminiAudioService
from app.services.openai_audio_service import (
    OpenAISpeechToTextService,
    OpenAITextToSpeechService,
)
from app.services.elevenlabs_audio_service import (
    ElevenLabsSpeechToTextService,
    ElevenLabsTextToSpeechService,
)
from app.services.tts_service import KokoroTTSService


class SpeechToTextService(Protocol):
    def transcribe(self, audio_bytes: bytes, mime_type: str, filename: str | None = None) -> str:
        ...


class TextToSpeechService(Protocol):
    def synthesize(self, text: str, voice: str | None = None) -> tuple[bytes, int, dict | None]:
        ...


class GeminiSpeechToTextAdapter:
    def __init__(self, service: GeminiAudioService):
        self.service = service

    def transcribe(self, audio_bytes: bytes, mime_type: str, filename: str | None = None) -> str:
        return self.service.transcribe(audio_bytes, mime_type=mime_type)


class GeminiTextToSpeechAdapter:
    def __init__(self, service: GeminiAudioService):
        self.service = service

    def synthesize(self, text: str, voice: str | None = None) -> tuple[bytes, int, dict | None]:
        audio, sample_rate = self.service.synthesize(text, voice=voice)
        return audio, sample_rate, None


class OpenAISpeechToTextAdapter:
    def __init__(self, service: OpenAISpeechToTextService):
        self.service = service

    def transcribe(self, audio_bytes: bytes, mime_type: str, filename: str | None = None) -> str:
        return self.service.transcribe(
            audio_bytes,
            mime_type=mime_type,
            filename=filename or "audio",
        )


class ElevenLabsSpeechToTextAdapter:
    def __init__(self, service: ElevenLabsSpeechToTextService):
        self.service = service

    def transcribe(self, audio_bytes: bytes, mime_type: str, filename: str | None = None) -> str:
        return self.service.transcribe(
            audio_bytes,
            mime_type=mime_type,
            filename=filename,
        )


class ElevenLabsTextToSpeechAdapter:
    def __init__(self, service: ElevenLabsTextToSpeechService):
        self.service = service

    def synthesize(self, text: str, voice: str | None = None) -> tuple[bytes, int, dict | None]:
        return self.service.synthesize(text, voice=voice)


@lru_cache(maxsize=1)
def _get_gemini_audio_service() -> GeminiAudioService:
    """Cache GeminiAudioService instance to avoid recreating client on every call."""
    return GeminiAudioService(get_settings())


@lru_cache(maxsize=3)
def _build_stt_service(provider: str) -> SpeechToTextService:
    settings = get_settings()
    if provider == "gemini":
        return GeminiSpeechToTextAdapter(_get_gemini_audio_service())
    if provider == "openai":
        return OpenAISpeechToTextAdapter(OpenAISpeechToTextService(settings))
    if provider == "elevenlabs":
        return ElevenLabsSpeechToTextAdapter(ElevenLabsSpeechToTextService(settings))
    raise RuntimeError(f"Unsupported STT provider: {provider}")


@lru_cache(maxsize=4)
def _build_tts_service(provider: str) -> TextToSpeechService:
    settings = get_settings()
    if provider == "gemini":
        return GeminiTextToSpeechAdapter(_get_gemini_audio_service())
    if provider == "kokoro":
        return KokoroTTSService(settings)
    if provider == "openai":
        return OpenAITextToSpeechService(settings)
    if provider == "elevenlabs":
        return ElevenLabsTextToSpeechAdapter(ElevenLabsTextToSpeechService(settings))
    raise RuntimeError(f"Unsupported TTS provider: {provider}")


def get_stt_service() -> SpeechToTextService:
    settings = get_settings()
    return _build_stt_service(settings.stt_provider)


def get_tts_service() -> TextToSpeechService:
    settings = get_settings()
    return _build_tts_service(settings.tts_provider)
