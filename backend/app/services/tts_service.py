"""Kokoro TTS service wrapper."""
from __future__ import annotations

import io
from typing import Optional

import numpy as np
import soundfile as sf

from app.config import Settings
from app.logger import get_logger

logger = get_logger(__name__)

try:
    from kokoro import KPipeline
except Exception:  # pragma: no cover - optional dependency
    KPipeline = None


class KokoroTTSService:
    def __init__(self, settings: Settings):
        if KPipeline is None:
            raise RuntimeError("kokoro is not installed")
        self.settings = settings
        self.pipeline = KPipeline(lang_code="a")

    def synthesize(self, text: str, voice: Optional[str] = None) -> tuple[bytes, int, Optional[dict]]:
        voice_name = voice or self.settings.kokoro_voice
        sample_rate = int(self.settings.kokoro_sample_rate)
        audio_parts: list[np.ndarray] = []
        for _, _, audio in self.pipeline(text, voice=voice_name):
            audio_parts.append(audio)
        if not audio_parts:
            raise RuntimeError("Kokoro produced no audio")
        audio = np.concatenate(audio_parts)
        buffer = io.BytesIO()
        sf.write(buffer, audio, sample_rate, format="WAV")
        return buffer.getvalue(), sample_rate, None
