"""Unit tests for AudioFactory service."""
import pytest
from unittest.mock import MagicMock, patch
from app.services.audio_factory import (
    get_stt_service,
    get_tts_service,
    _build_stt_service,
    _build_tts_service,
    GeminiSpeechToTextAdapter,
    GeminiTextToSpeechAdapter,
    OpenAISpeechToTextAdapter,
)


class TestSpeechToTextAdapters:
    """Test STT adapter classes."""

    def test_gemini_adapter_transcribe(self):
        """Test Gemini STT adapter transcribes correctly."""
        mock_service = MagicMock()
        mock_service.transcribe.return_value = "Hello world"

        adapter = GeminiSpeechToTextAdapter(mock_service)
        result = adapter.transcribe(b"audio_data", "audio/wav", "test.wav")

        assert result == "Hello world"
        mock_service.transcribe.assert_called_once_with(
            b"audio_data", mime_type="audio/wav"
        )

    def test_openai_adapter_transcribe(self):
        """Test OpenAI STT adapter transcribes correctly."""
        mock_service = MagicMock()
        mock_service.transcribe.return_value = "Hello world"

        adapter = OpenAISpeechToTextAdapter(mock_service)
        result = adapter.transcribe(b"audio_data", "audio/wav", "test.wav")

        assert result == "Hello world"
        mock_service.transcribe.assert_called_once_with(
            b"audio_data", mime_type="audio/wav", filename="test.wav"
        )

    def test_openai_adapter_transcribe_no_filename(self):
        """Test OpenAI STT adapter with default filename."""
        mock_service = MagicMock()
        mock_service.transcribe.return_value = "Hello world"

        adapter = OpenAISpeechToTextAdapter(mock_service)
        result = adapter.transcribe(b"audio_data", "audio/wav")

        assert result == "Hello world"
        mock_service.transcribe.assert_called_once_with(
            b"audio_data", mime_type="audio/wav", filename="audio"
        )


class TestSTTServiceBuilding:
    """Test STT service factory functions."""

    @patch('app.services.audio_factory.get_settings')
    def test_build_stt_gemini_provider(self, mock_get_settings):
        """Test building Gemini STT service."""
        mock_settings = MagicMock()
        mock_get_settings.return_value = mock_settings

        with patch('app.services.audio_factory.GeminiAudioService') as mock_gemini:
            service = _build_stt_service("gemini")

            assert isinstance(service, GeminiSpeechToTextAdapter)
            mock_gemini.assert_called_once_with(mock_settings)

    @patch('app.services.audio_factory.get_settings')
    def test_build_stt_openai_provider(self, mock_get_settings):
        """Test building OpenAI STT service."""
        mock_settings = MagicMock()
        mock_get_settings.return_value = mock_settings

        with patch('app.services.audio_factory.OpenAISpeechToTextService') as mock_openai:
            service = _build_stt_service("openai")

            assert isinstance(service, OpenAISpeechToTextAdapter)
            mock_openai.assert_called_once_with(mock_settings)

    def test_build_stt_unsupported_provider(self):
        """Test building STT service with unsupported provider raises error."""
        with pytest.raises(RuntimeError, match="Unsupported STT provider: unsupported"):
            _build_stt_service("unsupported")

    @patch('app.services.audio_factory.get_settings')
    def test_build_stt_caching(self, mock_get_settings):
        """Test that STT service building is cached."""
        mock_settings = MagicMock()
        mock_get_settings.return_value = mock_settings

        with patch('app.services.audio_factory.GeminiAudioService') as mock_gemini:
            # Clear cache first
            from app.services.audio_factory import _build_stt_service
            _build_stt_service.cache_clear()

            # First call
            service1 = _build_stt_service("gemini")
            # Second call should use cache
            service2 = _build_stt_service("gemini")

            # Should be same instance (cached)
            assert service1 is service2
            # Should only be called once due to caching
            mock_gemini.assert_called_once_with(mock_settings)


class TestTTSServiceBuilding:
    """Test TTS service factory functions."""

    @patch('app.services.audio_factory.get_settings')
    def test_build_tts_gemini_provider(self, mock_get_settings):
        """Test building Gemini TTS service."""
        mock_settings = MagicMock()
        mock_get_settings.return_value = mock_settings

        with patch('app.services.audio_factory.GeminiAudioService') as mock_gemini:
            service = _build_tts_service("gemini")

            assert isinstance(service, GeminiTextToSpeechAdapter)
            mock_gemini.assert_called_once_with(mock_settings)

    @patch('app.services.audio_factory.get_settings')
    def test_build_tts_kokoro_provider(self, mock_get_settings):
        """Test building Kokoro TTS service."""
        mock_settings = MagicMock()
        mock_get_settings.return_value = mock_settings

        with patch('app.services.audio_factory.KokoroTTSService') as mock_kokoro:
            service = _build_tts_service("kokoro")

            assert service == mock_kokoro.return_value
            mock_kokoro.assert_called_once_with(mock_settings)

    @patch('app.services.audio_factory.get_settings')
    def test_build_tts_openai_provider(self, mock_get_settings):
        """Test building OpenAI TTS service."""
        mock_settings = MagicMock()
        mock_get_settings.return_value = mock_settings

        with patch('app.services.audio_factory.OpenAITextToSpeechService') as mock_openai:
            service = _build_tts_service("openai")

            assert service == mock_openai.return_value
            mock_openai.assert_called_once_with(mock_settings)

    def test_build_tts_unsupported_provider(self):
        """Test building TTS service with unsupported provider raises error."""
        with pytest.raises(RuntimeError, match="Unsupported TTS provider: unsupported"):
            _build_tts_service("unsupported")

    @patch('app.services.audio_factory.get_settings')
    def test_build_tts_caching(self, mock_get_settings):
        """Test that TTS service building is cached."""
        mock_settings = MagicMock()
        mock_get_settings.return_value = mock_settings

        with patch('app.services.audio_factory.KokoroTTSService') as mock_kokoro:
            # Clear cache first
            from app.services.audio_factory import _build_tts_service
            _build_tts_service.cache_clear()

            # First call
            service1 = _build_tts_service("kokoro")
            # Second call should use cache
            service2 = _build_tts_service("kokoro")

            # Should be same instance (cached)
            assert service1 is service2
            # Should only be called once due to caching
            mock_kokoro.assert_called_once_with(mock_settings)


class TestServiceGetters:
    """Test the main service getter functions."""

    @patch('app.services.audio_factory.get_settings')
    def test_get_stt_service(self, mock_get_settings):
        """Test getting STT service uses correct provider from settings."""
        mock_settings = MagicMock()
        mock_settings.stt_provider = "gemini"
        mock_get_settings.return_value = mock_settings

        with patch('app.services.audio_factory._build_stt_service') as mock_build:
            service = get_stt_service()

            assert service == mock_build.return_value
            mock_build.assert_called_once_with("gemini")

    @patch('app.services.audio_factory.get_settings')
    def test_get_tts_service(self, mock_get_settings):
        """Test getting TTS service uses correct provider from settings."""
        mock_settings = MagicMock()
        mock_settings.tts_provider = "gemini"
        mock_get_settings.return_value = mock_settings

        with patch('app.services.audio_factory._build_tts_service') as mock_build:
            service = get_tts_service()

            assert service == mock_build.return_value
            mock_build.assert_called_once_with("gemini")
