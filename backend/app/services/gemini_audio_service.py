"""Gemini audio transcription service."""
from __future__ import annotations

from typing import Optional

from app.config import Settings
from app.logger import get_logger

logger = get_logger(__name__)

try:
    from google import genai
    from google.genai import types
except Exception:  # pragma: no cover - optional dependency
    genai = None
    types = None


class GeminiAudioService:
    def __init__(self, settings: Settings):
        if genai is None:
            raise RuntimeError("google-genai is not installed")
        if not settings.gemini_api_key:
            raise RuntimeError("Gemini API key not configured")
        self.settings = settings
        self.client = genai.Client(api_key=settings.gemini_api_key)

    def transcribe(self, audio_bytes: bytes, mime_type: str) -> str:
        prompt = "Transcribe the audio to text. Return only the transcript."
        response = self.client.models.generate_content(
            model=self.settings.gemini_audio_model,
            contents=[
                prompt,
                types.Part.from_bytes(data=audio_bytes, mime_type=mime_type),
            ],
        )
        text = (response.text or "").strip()
        logger.info(f"Gemini transcription length={len(text)}")
        return text
