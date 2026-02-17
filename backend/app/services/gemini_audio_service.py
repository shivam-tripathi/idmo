"""Gemini audio transcription and TTS service."""
from __future__ import annotations

import base64
import io
import wave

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

    def synthesize(self, text: str, voice: str | None = None) -> tuple[bytes, int]:
        sample_rate = int(self.settings.gemini_tts_sample_rate)
        response = self.client.models.generate_content(
            model=self.settings.gemini_tts_model,
            contents=text,
            config=types.GenerateContentConfig(
                response_modalities=["AUDIO"],
                speech_config=types.SpeechConfig(
                    voice_config=types.VoiceConfig(
                        prebuilt_voice_config=types.PrebuiltVoiceConfig(
                            voice_name=voice or self.settings.gemini_tts_voice,
                        )
                    )
                ),
            ),
        )

        audio_data = b""
        for candidate in getattr(response, "candidates", []) or []:
            content = getattr(candidate, "content", None)
            for part in getattr(content, "parts", []) or []:
                inline_data = getattr(part, "inline_data", None)
                data = getattr(inline_data, "data", None)
                if data:
                    audio_data = data
                    break
            if audio_data:
                break

        if not audio_data:
            raise RuntimeError("Gemini produced no audio")

        if isinstance(audio_data, str):
            audio_data = base64.b64decode(audio_data)
        elif isinstance(audio_data, bytearray):
            audio_data = bytes(audio_data)
        elif isinstance(audio_data, memoryview):
            audio_data = audio_data.tobytes()

        if not isinstance(audio_data, bytes):
            raise RuntimeError("Gemini audio payload has unsupported type")

        # Gemini TTS returns raw PCM; wrap it as WAV for client playback.
        if not audio_data.startswith(b"RIFF"):
            buffer = io.BytesIO()
            with wave.open(buffer, "wb") as wav_file:
                wav_file.setnchannels(1)
                wav_file.setsampwidth(2)
                wav_file.setframerate(sample_rate)
                wav_file.writeframes(audio_data)
            audio_data = buffer.getvalue()

        return audio_data, sample_rate
