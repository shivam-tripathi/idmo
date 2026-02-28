"""Unit tests for GeminiAudioService."""
from types import SimpleNamespace

import pytest
from unittest.mock import MagicMock, patch

from app.services.gemini_audio_service import GeminiAudioService


@pytest.fixture
def gemini_audio_service():
    """Create a GeminiAudioService with mocked client."""
    with patch("app.services.gemini_audio_service.genai") as mock_genai:
        mock_client = MagicMock()
        mock_model = mock_client.models
        mock_genai.Client.return_value = mock_client
        settings = SimpleNamespace(
            gemini_api_key="test-key",
            gemini_audio_model="test-audio-model",
            gemini_tts_model="test-tts-model",
            gemini_tts_voice="test-voice",
            gemini_tts_sample_rate=24000,
        )
        service = GeminiAudioService(settings=settings)
        return service


class TestGeminiAudioService:
    """Test GeminiAudioService methods."""

    def test_transcribe_success(self, gemini_audio_service):
        """transcribe() should return transcription on success."""
        response = MagicMock(text="Hello world")
        gemini_audio_service.client.models.generate_content.return_value = response

        result = gemini_audio_service.transcribe(b"audio_data", mime_type="audio/wav")

        assert result == "Hello world"
        gemini_audio_service.client.models.generate_content.assert_called_once()

    def test_transcribe_empty_audio(self, gemini_audio_service):
        """transcribe() should handle empty audio."""
        response = MagicMock(text="")
        gemini_audio_service.client.models.generate_content.return_value = response

        result = gemini_audio_service.transcribe(b"", mime_type="audio/wav")

        assert result == ""
        gemini_audio_service.client.models.generate_content.assert_called_once()

    def test_transcribe_propagates_errors(self, gemini_audio_service):
        """transcribe() should propagate client failures."""
        gemini_audio_service.client.models.generate_content.side_effect = Exception("API Error")

        with pytest.raises(Exception, match="API Error"):
            gemini_audio_service.transcribe(b"audio_data", mime_type="audio/wav")

    def test_synthesize_success(self, gemini_audio_service):
        """synthesize() should return audio bytes and sample rate on success."""
        inline_data = MagicMock()
        inline_data.data = b"audio_bytes"
        inline_data.mime_type = "audio/wav"
        part = MagicMock(inline_data=inline_data)
        content = MagicMock(parts=[part])
        candidate = MagicMock(content=content)
        mock_response = MagicMock(candidates=[candidate])
        gemini_audio_service.client.models.generate_content.return_value = mock_response

        audio_data, sample_rate = gemini_audio_service.synthesize("Hello world")

        assert audio_data == b"audio_bytes"
        assert sample_rate == 24000
        gemini_audio_service.client.models.generate_content.assert_called_once()

    def test_synthesize_propagates_errors(self, gemini_audio_service):
        """synthesize() should propagate failures."""
        gemini_audio_service.client.models.generate_content.side_effect = Exception("API Error")

        with pytest.raises(Exception, match="API Error"):
            gemini_audio_service.synthesize("Hello world")

    def test_init_vertex_ai_mode(self):
        """GeminiAudioService should support Vertex AI client init."""
        with patch("app.services.gemini_audio_service.genai") as mock_genai:
            mock_client = MagicMock()
            mock_genai.Client.return_value = mock_client
            settings = SimpleNamespace(
                google_api_provider="vertex_ai",
                google_vertex_project="demo-project",
                google_vertex_location="us-central1",
                gemini_api_key=None,
                gemini_audio_model="test-audio-model",
                gemini_tts_model="test-tts-model",
                gemini_tts_voice="test-voice",
                gemini_tts_sample_rate=24000,
            )
            service = GeminiAudioService(settings=settings)
            assert service.client is mock_client
            mock_genai.Client.assert_called_once_with(
                vertexai=True,
                project="demo-project",
                location="us-central1",
            )
