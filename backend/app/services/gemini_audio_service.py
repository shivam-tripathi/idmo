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
        self.settings = settings
        provider = getattr(settings, "google_api_provider", "ai_studio")
        if provider == "vertex_ai":
            if not settings.google_vertex_project:
                raise RuntimeError("Google Vertex project not configured")
            self.client = genai.Client(
                vertexai=True,
                project=settings.google_vertex_project,
                location=settings.google_vertex_location,
            )
        else:
            if not settings.gemini_api_key:
                raise RuntimeError("Gemini API key not configured")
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

        audio_chunks: list[bytes] = []
        audio_mime_type: str | None = None
        for candidate in getattr(response, "candidates", []) or []:
            content = getattr(candidate, "content", None)
            for part in getattr(content, "parts", []) or []:
                inline_data = getattr(part, "inline_data", None)
                data = getattr(inline_data, "data", None)
                if not data:
                    continue
                if audio_mime_type is None:
                    audio_mime_type = getattr(inline_data, "mime_type", None)
                if isinstance(data, str):
                    data = base64.b64decode(data)
                elif isinstance(data, (bytes, bytearray, memoryview)):
                    if isinstance(data, memoryview):
                        data = data.tobytes()
                    else:
                        data = bytes(data)
                    
                    # Check if data is actually base64 encoded bytes (common in some client versions)
                    # Heuristic: valid ASCII and no high bits
                    try:
                        text = data.decode('ascii')
                        # Simple check for base64 char set
                        if len(text) > 0 and all(c.isalnum() or c in "+/=\n\r" for c in text):
                            decoded = base64.b64decode(text)
                            # If decode successful and looks like audio (or just valid), use it
                            if len(decoded) > 0:
                                data = decoded
                                logger.info("Decoded base64 bytes in Gemini response")
                    except Exception:
                        pass # Not base64
                if not isinstance(data, bytes):
                    raise RuntimeError("Gemini audio payload has unsupported type")
                audio_chunks.append(data)

        if not audio_chunks:
            raise RuntimeError("Gemini produced no audio")

        audio_data = b"".join(audio_chunks)
        mime = (audio_mime_type or "").lower()
        logger.info(
            "Gemini TTS bytes=%s chunks=%s mime=%s starts_with_RIFF=%s",
            len(audio_data),
            len(audio_chunks),
            mime or "unknown",
            audio_data.startswith(b"RIFF") if audio_data else False,
        )

        # Gemini TTS returns raw PCM; wrap it as WAV for client playback.
        # Only wrap if it's NOT already a WAV file (doesn't start with RIFF header)
        # AND mime type indicates it's raw PCM or unknown
        # Explicitly skip wrapping for MP3/OGG to avoid distortion
        needs_wav_wrapping = (
            not audio_data.startswith(b"RIFF")
            and mime not in {"audio/wav", "audio/x-wav", "audio/wave"}
            and "mpeg" not in mime
            and "mp3" not in mime
            and "ogg" not in mime
        )

        logger.info(f"Gemini TTS needs_wav_wrapping={needs_wav_wrapping} (mime={mime})")

        if needs_wav_wrapping:
            # Calculate expected bytes per sample based on audio data size
            # Gemini 2.5 Flash TTS returns Linear16 PCM at 24kHz mono
            # Expected: (data_length / sample_rate) = duration in seconds
            # For 16-bit: bytes_per_sample = 2
            # For 24-bit: bytes_per_sample = 3

            expected_16bit_samples = len(audio_data) // 2
            expected_24bit_samples = len(audio_data) // 3

            logger.info(
                f"PCM analysis: {len(audio_data)} bytes total. "
                f"If 16-bit: {expected_16bit_samples} samples (~{expected_16bit_samples/sample_rate:.2f}s). "
                f"If 24-bit: {expected_24bit_samples} samples (~{expected_24bit_samples/sample_rate:.2f}s)"
            )

            # Try to auto-detect bit depth
            # Gemini typically returns 16-bit, but let's verify
            sampwidth = 2  # Default to 16-bit

            # Check if data length is divisible by 3 but not by 2 (indicates 24-bit)
            if len(audio_data) % 3 == 0 and len(audio_data) % 2 != 0:
                sampwidth = 3
                logger.warning(f"Detected 24-bit PCM (not divisible by 2)")

            logger.info(f"Wrapping as {sampwidth*8}-bit PCM: {len(audio_data)} bytes at {sample_rate}Hz")

            buffer = io.BytesIO()
            with wave.open(buffer, "wb") as wav_file:
                wav_file.setnchannels(1)  # Mono
                wav_file.setsampwidth(sampwidth)
                wav_file.setframerate(sample_rate)
                wav_file.writeframes(audio_data)
            audio_data = buffer.getvalue()
            logger.info(f"Wrapped WAV size: {len(audio_data)} bytes, duration: ~{expected_16bit_samples/sample_rate:.2f}s")

        return audio_data, sample_rate
