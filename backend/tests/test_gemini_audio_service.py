"""Unit tests for GeminiAudioService."""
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