"""ElevenLabs Speech-to-Text and Text-to-Speech service implementation."""
from io import BytesIO
from typing import Optional, Tuple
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


class ElevenLabsTextToSpeechService:
    """ElevenLabs Text-to-Speech synthesis service.

    Uses ElevenLabs' official Python SDK for high-quality voice synthesis.
    Supports streaming audio generation with customizable voice settings.
    """

    def __init__(self, settings: Settings):
        self.settings = settings
        self.api_key = settings.elevenlabs_api_key
        self.model = settings.elevenlabs_tts_model
        self.voice_id = settings.elevenlabs_tts_voice_id
        self.output_format = settings.elevenlabs_tts_output_format
        self.stability = settings.elevenlabs_tts_stability
        self.similarity_boost = settings.elevenlabs_tts_similarity_boost
        self.style = settings.elevenlabs_tts_style
        self.use_speaker_boost = settings.elevenlabs_tts_use_speaker_boost

        if not self.api_key:
            raise ValueError("ElevenLabs API key not configured (ELEVENLABS_API_KEY)")

        # Initialize ElevenLabs client
        self.client = ElevenLabs(api_key=self.api_key)

        logger.info(
            f"ElevenLabs TTS initialized: model={self.model}, voice={self.voice_id}, "
            f"format={self.output_format}"
        )

    def synthesize(
        self,
        text: str,
        voice: Optional[str] = None,
    ) -> Tuple[bytes, int]:
        """Synthesize speech from text using ElevenLabs TTS API.

        Args:
            text: Text to convert to speech
            voice: Optional voice ID (overrides default)

        Returns:
            Tuple of (audio_bytes, sample_rate)

        Raises:
            RuntimeError: If synthesis fails
        """
        try:
            # Use specified voice or default
            voice_id = voice or self.voice_id

            logger.debug(
                f"ElevenLabs TTS request: voice={voice_id}, "
                f"text_len={len(text)} chars, model={self.model}"
            )

            # Prepare voice settings
            voice_settings = {
                "stability": self.stability,
                "similarity_boost": self.similarity_boost,
                "style": self.style,
                "use_speaker_boost": self.use_speaker_boost,
            }

            # Stream audio from ElevenLabs
            audio_stream = self.client.text_to_speech.stream(
                voice_id=voice_id,
                text=text,
                model_id=self.model,
                output_format=self.output_format,
                voice_settings=voice_settings,
            )

            # Collect all audio chunks
            audio_chunks = []
            for chunk in audio_stream:
                if chunk:
                    audio_chunks.append(chunk)

            # Concatenate all chunks
            audio_bytes = b"".join(audio_chunks)

            if not audio_bytes:
                logger.warning("ElevenLabs returned empty audio")
                raise RuntimeError("ElevenLabs TTS returned empty audio")

            # Extract sample rate from output format (e.g., "mp3_22050_32")
            # Format: {codec}_{sample_rate}_{bitrate}
            parts = self.output_format.split("_")
            sample_rate = int(parts[1]) if len(parts) >= 2 else 22050

            logger.info(
                f"ElevenLabs TTS successful: {len(audio_bytes)} bytes, "
                f"sample_rate={sample_rate}Hz"
            )

            return audio_bytes, sample_rate

        except Exception as e:
            logger.error(f"ElevenLabs TTS error: {str(e)}")
            raise RuntimeError(f"ElevenLabs TTS failed: {str(e)}") from e
