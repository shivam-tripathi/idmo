"""ElevenLabs Speech-to-Text service implementation."""
from io import BytesIO
from typing import Optional
from elevenlabs.client import ElevenLabs
from app.config import Settings
from app.logger import get_logger

logger = get_logger(__name__)


class ElevenLabsSpeechToTextService:
    """ElevenLabs Speech-to-Text transcription service.

    Uses ElevenLabs' official Python SDK for high-quality speech recognition.
    Supports multiple languages, speaker diarization, and audio event tagging.
    """

    def __init__(self, settings: Settings):
        self.settings = settings
        self.api_key = settings.elevenlabs_api_key
        self.model = settings.elevenlabs_stt_model
        self.language_code = settings.elevenlabs_language_code
        self.tag_audio_events = settings.elevenlabs_tag_audio_events
        self.diarize = settings.elevenlabs_diarize

        if not self.api_key:
            raise ValueError("ElevenLabs API key not configured (ELEVENLABS_API_KEY)")

        # Initialize ElevenLabs client
        self.client = ElevenLabs(api_key=self.api_key)

        logger.info(
            f"ElevenLabs STT initialized: model={self.model}, "
            f"language={self.language_code}, diarize={self.diarize}, "
            f"tag_events={self.tag_audio_events}"
        )

    def transcribe(
        self,
        audio_bytes: bytes,
        mime_type: str,
        filename: Optional[str] = None,
        language_code: Optional[str] = None,
    ) -> str:
        """Transcribe audio using ElevenLabs Speech-to-Text API.

        Args:
            audio_bytes: Raw audio data
            mime_type: Audio MIME type (e.g., 'audio/mpeg', 'audio/wav')
            filename: Optional filename for the audio
            language_code: Optional language code (overrides default, e.g. 'eng', 'spa')

        Returns:
            Transcribed text

        Raises:
            RuntimeError: If transcription fails
        """
        try:
            # Convert bytes to BytesIO file-like object
            audio_file = BytesIO(audio_bytes)

            # Use specified language or default
            lang = language_code or self.language_code

            logger.debug(
                f"ElevenLabs STT request: model={self.model}, "
                f"language={lang}, size={len(audio_bytes)} bytes, "
                f"diarize={self.diarize}, tag_events={self.tag_audio_events}"
            )

            # Call ElevenLabs API using official SDK
            transcription = self.client.speech_to_text.convert(
                file=audio_file,
                model_id=self.model,
                language_code=lang if lang != "auto" else None,  # None = auto-detect
                tag_audio_events=self.tag_audio_events,
                diarize=self.diarize,
            )

            # Extract text from response
            # The SDK returns a transcription object with .text attribute
            if hasattr(transcription, "text"):
                transcript = transcription.text
            elif isinstance(transcription, str):
                transcript = transcription
            else:
                # Handle dict-like response
                transcript = str(transcription)

            if not transcript or not transcript.strip():
                logger.warning("ElevenLabs returned empty transcription")
                return ""

            logger.info(
                f"ElevenLabs transcription successful: {len(transcript)} chars"
            )
            return transcript

        except Exception as e:
            logger.error(f"ElevenLabs transcription error: {str(e)}")
            raise RuntimeError(f"ElevenLabs transcription failed: {str(e)}") from e
