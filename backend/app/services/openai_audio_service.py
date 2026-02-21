"""OpenAI speech services (STT/TTS)."""
from __future__ import annotations

import httpx

from app.config import Settings
from app.logger import get_logger

logger = get_logger(__name__)


class OpenAISpeechToTextService:
    def __init__(self, settings: Settings):
        if not settings.openai_api_key:
            raise RuntimeError("OpenAI API key not configured")
        self.settings = settings

    def transcribe(self, audio_bytes: bytes, mime_type: str, filename: str = "audio") -> str:
        url = f"{self.settings.openai_base_url}/audio/transcriptions"
        headers = {"Authorization": f"Bearer {self.settings.openai_api_key}"}
        data = {"model": self.settings.openai_stt_model}
        files = {"file": (filename, audio_bytes, mime_type)}
        with httpx.Client(timeout=60) as client:
            response = client.post(url, headers=headers, data=data, files=files)
        response.raise_for_status()
        payload = response.json()
        text = (payload.get("text") or "").strip()
        logger.info(f"OpenAI transcription length={len(text)}")
        return text


class OpenAITextToSpeechService:
    def __init__(self, settings: Settings):
        if not settings.openai_api_key:
            raise RuntimeError("OpenAI API key not configured")
        self.settings = settings

    def synthesize(self, text: str, voice: str | None = None) -> tuple[bytes, int, dict | None]:
        url = f"{self.settings.openai_base_url}/audio/speech"
        headers = {"Authorization": f"Bearer {self.settings.openai_api_key}"}
        payload = {
            "model": self.settings.openai_tts_model,
            "voice": voice or self.settings.openai_tts_voice,
            "input": text,
            "format": self.settings.openai_tts_format,
        }
        with httpx.Client(timeout=60) as client:
            response = client.post(url, headers=headers, json=payload)
        response.raise_for_status()
        return response.content, int(self.settings.openai_tts_sample_rate), None
