"""Unit tests for GeminiAudioService."""
import base64
import io
import wave
import pytest
from unittest.mock import MagicMock, patch
from app.services.gemini_audio_service import GeminiAudioService


class TestGeminiAudioService:
    """Test GeminiAudioService functionality."""

    def test_init_missing_dependency(self):
        """Test initialization fails when google-genai is not available."""
        with patch('app.services.gemini_audio_service.genai', None):
            settings = MagicMock()
            with pytest.raises(RuntimeError, match="google-genai is not installed"):
                GeminiAudioService(settings)

    def test_init_missing_api_key(self):
        """Test initialization fails when API key is not configured."""
        mock_genai = MagicMock()
        with patch('app.services.gemini_audio_service.genai', mock_genai):
            settings = MagicMock()
            settings.gemini_api_key = None
            with pytest.raises(RuntimeError, match="Gemini API key not configured"):
                GeminiAudioService(settings)

    def test_init_success(self):
        """Test successful initialization."""
        mock_genai = MagicMock()
        mock_client = MagicMock()
        mock_genai.Client.return_value = mock_client

        with patch('app.services.gemini_audio_service.genai', mock_genai):
            settings = MagicMock()
            settings.gemini_api_key = "test_key"
            settings.gemini_audio_model = "gemini-pro"

            service = GeminiAudioService(settings)

            assert service.settings == settings
            assert service.client == mock_client
            mock_genai.Client.assert_called_once_with(api_key="test_key")

    def test_transcribe_success(self):
        """Test successful transcription."""
        # Setup mocks
        mock_genai = MagicMock()
        mock_client = MagicMock()
        mock_response = MagicMock()
        mock_response.text = "Hello world"
        mock_client.models.generate_content.return_value = mock_response
        mock_genai.Client.return_value = mock_client

        with patch('app.services.gemini_audio_service.genai', mock_genai):
            settings = MagicMock()
            settings.gemini_api_key = "test_key"
            settings.gemini_audio_model = "gemini-pro"

            service = GeminiAudioService(settings)

            audio_bytes = b"fake_audio_data"
            mime_type = "audio/wav"

            result = service.transcribe(audio_bytes, mime_type)

            assert result == "Hello world"
            mock_client.models.generate_content.assert_called_once()
            call_args = mock_client.models.generate_content.call_args
            assert call_args[1]["model"] == "gemini-pro"
            assert len(call_args[1]["contents"]) == 2
            assert call_args[1]["contents"][0] == "Transcribe the audio to text. Return only the transcript."

    def test_transcribe_empty_response(self):
        """Test transcription with empty response."""
        mock_genai = MagicMock()
        mock_client = MagicMock()
        mock_response = MagicMock()
        mock_response.text = None
        mock_client.models.generate_content.return_value = mock_response
        mock_genai.Client.return_value = mock_client

        with patch('app.services.gemini_audio_service.genai', mock_genai):
            settings = MagicMock()
            settings.gemini_api_key = "test_key"
            settings.gemini_audio_model = "gemini-pro"

            service = GeminiAudioService(settings)

            result = service.transcribe(b"audio", "audio/wav")

            assert result == ""

    def test_transcribe_with_whitespace(self):
        """Test transcription with whitespace in response."""
        mock_genai = MagicMock()
        mock_client = MagicMock()
        mock_response = MagicMock()
        mock_response.text = "  Hello world  "
        mock_client.models.generate_content.return_value = mock_response
        mock_genai.Client.return_value = mock_client

        with patch('app.services.gemini_audio_service.genai', mock_genai):
            settings = MagicMock()
            settings.gemini_api_key = "test_key"
            settings.gemini_audio_model = "gemini-pro"

            service = GeminiAudioService(settings)

            result = service.transcribe(b"audio", "audio/wav")

            assert result == "Hello world"

    def test_synthesize_wraps_pcm_to_wav(self):
        """Test Gemini TTS PCM output gets wrapped as WAV bytes."""
        mock_genai = MagicMock()
        mock_client = MagicMock()
        pcm_data = b"\x00\x00\x01\x00\x02\x00\x03\x00"
        part = MagicMock()
        part.inline_data.data = pcm_data
        candidate = MagicMock()
        candidate.content.parts = [part]
        mock_response = MagicMock()
        mock_response.candidates = [candidate]
        mock_client.models.generate_content.return_value = mock_response
        mock_genai.Client.return_value = mock_client

        with patch('app.services.gemini_audio_service.genai', mock_genai):
            settings = MagicMock()
            settings.gemini_api_key = "test_key"
            settings.gemini_audio_model = "gemini-pro"
            settings.gemini_tts_model = "gemini-tts"
            settings.gemini_tts_voice = "Kore"
            settings.gemini_tts_sample_rate = 24000

            service = GeminiAudioService(settings)
            audio_bytes, sample_rate = service.synthesize("Hello")

            assert sample_rate == 24000
            assert audio_bytes.startswith(b"RIFF")

    def test_synthesize_decodes_base64_string_audio(self):
        """Test base64-encoded audio payloads are decoded and wrapped."""
        mock_genai = MagicMock()
        mock_client = MagicMock()
        pcm_data = b"\x00\x00\x01\x00\x02\x00\x03\x00"
        part = MagicMock()
        part.inline_data.data = base64.b64encode(pcm_data).decode("ascii")
        candidate = MagicMock()
        candidate.content.parts = [part]
        mock_response = MagicMock()
        mock_response.candidates = [candidate]
        mock_client.models.generate_content.return_value = mock_response
        mock_genai.Client.return_value = mock_client

        with patch('app.services.gemini_audio_service.genai', mock_genai):
            settings = MagicMock()
            settings.gemini_api_key = "test_key"
            settings.gemini_audio_model = "gemini-pro"
            settings.gemini_tts_model = "gemini-tts"
            settings.gemini_tts_voice = "Kore"
            settings.gemini_tts_sample_rate = 24000

            service = GeminiAudioService(settings)
            audio_bytes, _ = service.synthesize("Hello")

            assert audio_bytes.startswith(b"RIFF")

    def test_synthesize_concatenates_multiple_audio_parts(self):
        """Test multipart Gemini audio payloads are concatenated before WAV wrap."""
        mock_genai = MagicMock()
        mock_client = MagicMock()
        part1 = MagicMock()
        part1.inline_data.data = b"\x00\x00\x01\x00"
        part1.inline_data.mime_type = "audio/pcm"
        part2 = MagicMock()
        part2.inline_data.data = b"\x02\x00\x03\x00"
        part2.inline_data.mime_type = "audio/pcm"
        candidate = MagicMock()
        candidate.content.parts = [part1, part2]
        mock_response = MagicMock()
        mock_response.candidates = [candidate]
        mock_client.models.generate_content.return_value = mock_response
        mock_genai.Client.return_value = mock_client

        with patch('app.services.gemini_audio_service.genai', mock_genai):
            settings = MagicMock()
            settings.gemini_api_key = "test_key"
            settings.gemini_audio_model = "gemini-pro"
            settings.gemini_tts_model = "gemini-tts"
            settings.gemini_tts_voice = "Kore"
            settings.gemini_tts_sample_rate = 24000

            service = GeminiAudioService(settings)
            audio_bytes, sample_rate = service.synthesize("Hello")

            with wave.open(io.BytesIO(audio_bytes), "rb") as wav_file:
                raw_pcm = wav_file.readframes(wav_file.getnframes())
                assert wav_file.getframerate() == 24000
            assert sample_rate == 24000
            assert raw_pcm == b"\x00\x00\x01\x00\x02\x00\x03\x00"

    def test_synthesize_skips_wav_wrap_for_mp3(self):
        """Test that MP3 audio is NOT wrapped in WAV headers."""
        mock_genai = MagicMock()
        mock_client = MagicMock()
        mp3_data = b"ID3\x03\x00\x00\x00\x00\x00\x00\x00fake_mp3_frames"
        part = MagicMock()
        part.inline_data.data = mp3_data
        part.inline_data.mime_type = "audio/mpeg"  # MP3 mime type
        candidate = MagicMock()
        candidate.content.parts = [part]
        mock_response = MagicMock()
        mock_response.candidates = [candidate]
        mock_client.models.generate_content.return_value = mock_response
        mock_genai.Client.return_value = mock_client

        with patch('app.services.gemini_audio_service.genai', mock_genai):
            settings = MagicMock()
            settings.gemini_api_key = "test_key"
            settings.gemini_audio_model = "gemini-pro"
            settings.gemini_tts_model = "gemini-tts"
            settings.gemini_tts_voice = "Kore"
            settings.gemini_tts_sample_rate = 24000

            service = GeminiAudioService(settings)
            audio_bytes, _ = service.synthesize("Hello")

            # Should NOT start with RIFF
            assert not audio_bytes.startswith(b"RIFF")
            # Should match original data exactly
            assert audio_bytes == mp3_data
