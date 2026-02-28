"""ElevenLabs Speech-to-Text and Text-to-Speech service implementation."""
import io
import wave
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

            from datetime import datetime
            stt_start_time = datetime.utcnow()

            # Call ElevenLabs API using official SDK
            transcription = self.client.speech_to_text.convert(
                file=audio_file,
                model_id=self.model,
                language_code=lang if lang != "auto" else None,  # None = auto-detect
                tag_audio_events=self.tag_audio_events,
                diarize=self.diarize,
            )

            stt_elapsed_ms = int((datetime.utcnow() - stt_start_time).total_seconds() * 1000)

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

            if self.settings.log_level.upper() == "DEBUG":
                logger.debug(
                    "\n" + "-"*50 +
                    "\nELEVENLABS STT (BACKGROUND)" +
                    f"\nModel: {self.model}" +
                    f"\nElapsed: {stt_elapsed_ms}ms" +
                    f"\nTranscript: \"{transcript}\"" +
                    "\n" + "-"*50
                )

            logger.info(
                f"ElevenLabs transcription successful: {len(transcript)} chars ({stt_elapsed_ms}ms) model={self.model}"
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

        # Validate output format - enforce PCM for client compatibility
        if not self.output_format.startswith("pcm_"):
            raise ValueError(
                f"ElevenLabs TTS output format must be PCM (e.g., pcm_24000, pcm_16000). "
                f"Got: {self.output_format}. MP3 formats are not supported because the "
                f"client expects WAV files. Please set ELEVENLABS_TTS_OUTPUT_FORMAT to a PCM format."
            )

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
    ) -> Tuple[bytes, int, Optional[dict]]:
        """Synthesize speech from text using ElevenLabs TTS API with timestamps.

        Args:
            text: Text to convert to speech
            voice: Optional voice ID (overrides default)

        Returns:
            Tuple of (audio_bytes, sample_rate, alignment_data)

        Raises:
            RuntimeError: If synthesis fails
        """
        try:
            # Use specified voice or default
            voice_id = voice or self.voice_id

            logger.debug(
                f"ElevenLabs TTS request with timestamps: voice={voice_id}, "
                f"text_len={len(text)} chars, model={self.model}"
            )

            # Prepare voice settings
            voice_settings = {
                "stability": self.stability,
                "similarity_boost": self.similarity_boost,
                "style": self.style,
                "use_speaker_boost": self.use_speaker_boost,
            }

            # Try to get alignment data with convert_with_timestamps
            # This may not be supported for all output formats, so we have a fallback
            alignment = None
            audio_bytes = None

            try:
                response = self.client.text_to_speech.convert_with_timestamps(
                    voice_id=voice_id,
                    text=text,
                    model_id=self.model,
                    output_format=self.output_format,
                    voice_settings=voice_settings,
                )

                # Collect all audio chunks from the generator
                audio_chunks = []
                for chunk in response.audio:
                    if chunk:
                        audio_chunks.append(chunk)

                # Concatenate all chunks
                audio_bytes = b"".join(audio_chunks)

                # Extract alignment data
                if hasattr(response, "alignment") and response.alignment:
                    alignment = self._get_word_alignments(response.alignment)
                    logger.debug("Successfully extracted word alignment data")

            except Exception as e:
                # Fallback: use standard convert() without timestamps
                logger.warning(
                    f"convert_with_timestamps failed (format may not support alignment): {e}. "
                    f"Falling back to standard conversion without alignment."
                )

                response = self.client.text_to_speech.convert(
                    voice_id=voice_id,
                    text=text,
                    model_id=self.model,
                    output_format=self.output_format,
                    voice_settings=voice_settings,
                )

                # Collect all audio chunks from the generator
                audio_chunks = []
                for chunk in response:
                    if chunk:
                        audio_chunks.append(chunk)

                # Concatenate all chunks
                audio_bytes = b"".join(audio_chunks)

            if not audio_bytes:
                logger.warning("ElevenLabs returned empty audio")
                raise RuntimeError("ElevenLabs TTS returned empty audio")

            # Extract sample rate from output format
            sample_rate = self._parse_sample_rate(self.output_format)

            # Wrap PCM in WAV format for consistent client playback
            is_pcm = self.output_format.startswith("pcm_")
            if is_pcm:
                logger.info(
                    f"Wrapping PCM audio in WAV format: {len(audio_bytes)} bytes at {sample_rate}Hz"
                )
                audio_bytes = self._wrap_pcm_as_wav(audio_bytes, sample_rate)

            logger.info(
                f"ElevenLabs TTS successful: {len(audio_bytes)} bytes, "
                f"sample_rate={sample_rate}Hz, alignment={'yes' if alignment else 'no'}"
            )

            return audio_bytes, sample_rate, alignment

        except Exception as e:
            logger.error(f"ElevenLabs TTS error: {str(e)}")
            raise RuntimeError(f"ElevenLabs TTS failed: {str(e)}") from e

    def _get_word_alignments(self, alignment_data) -> dict:
        """Convert character-level alignment to word-level alignment.

        Args:
            alignment_data: ElevenLabs alignment object containing characters,
                           start times, and end times.

        Returns:
            Dictionary with 'words', 'start_times_ms', and 'end_times_ms'
        """
        try:
            characters = alignment_data.characters
            start_times = alignment_data.character_start_times_seconds
            end_times = alignment_data.character_end_times_seconds

            words = []
            word_start_times = []
            word_end_times = []

            current_word = ""
            current_start = 0.0

            for i, char in enumerate(characters):
                # If we're starting a new word
                if not current_word:
                    current_start = start_times[i]

                if char.strip():
                    current_word += char
                else:
                    # Space or punctuation encountered, finish current word if it exists
                    if current_word:
                        words.append(current_word)
                        word_start_times.append(int(current_start * 1000))
                        word_end_times.append(int(end_times[i-1] * 1000))
                        current_word = ""

            # Handle last word
            if current_word:
                words.append(current_word)
                word_start_times.append(int(current_start * 1000))
                word_end_times.append(int(end_times[-1] * 1000))

            return {
                "words": words,
                "start_times_ms": word_start_times,
                "end_times_ms": word_end_times,
            }
        except Exception as e:
            logger.error(f"Error processing alignment data: {e}")
            return {}

    def _parse_sample_rate(self, output_format: str) -> int:
        """Parse sample rate from output format string.

        Handles formats like: pcm_24000, mp3_22050_32, pcm_16000, etc.

        Args:
            output_format: Format string from config

        Returns:
            Sample rate in Hz

        Raises:
            ValueError: If format is invalid
        """
        # Common format mapping as fallback
        format_to_rate = {
            "pcm_16000": 16000,
            "pcm_22050": 22050,
            "pcm_24000": 24000,
            "pcm_44100": 44100,
            "mp3_22050_32": 22050,
            "mp3_44100_128": 44100,
        }

        # Try direct mapping first
        if output_format in format_to_rate:
            return format_to_rate[output_format]

        # Try parsing from format string: {codec}_{sample_rate}[_{bitrate}]
        parts = output_format.split("_")
        if len(parts) >= 2:
            try:
                return int(parts[1])
            except (ValueError, IndexError):
                pass

        # Fallback to common default
        logger.warning(
            f"Could not parse sample rate from format '{output_format}', "
            f"defaulting to 24000Hz"
        )
        return 24000

    def _wrap_pcm_as_wav(self, pcm_data: bytes, sample_rate: int) -> bytes:
        """Wrap raw PCM audio in WAV format.

        Similar to Gemini's wrapping logic. ElevenLabs PCM is 16-bit mono.

        Args:
            pcm_data: Raw PCM audio bytes
            sample_rate: Sample rate in Hz

        Returns:
            WAV-formatted audio bytes
        """
        buffer = io.BytesIO()
        with wave.open(buffer, "wb") as wav_file:
            wav_file.setnchannels(1)  # Mono
            wav_file.setsampwidth(2)  # 16-bit
            wav_file.setframerate(sample_rate)
            wav_file.writeframes(pcm_data)

        wav_bytes = buffer.getvalue()
        logger.debug(
            f"Wrapped PCM as WAV: {len(pcm_data)} bytes PCM → "
            f"{len(wav_bytes)} bytes WAV"
        )
        return wav_bytes
