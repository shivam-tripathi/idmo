"""Unit tests for GeminiAudioService."""
import pytest
from unittest.mock import AsyncMock, MagicMock, patch
from app.services.gemini_audio_service import GeminiAudioService


@pytest.fixture
def gemini_audio_service():
    """Create a GeminiAudioService with mocked client."""
    with patch('app.services.gemini_audio_service.genai') as mock_genai:
        service = GeminiAudioService()
        service.model = MagicMock()
        return service


class TestGeminiAudioService:
    """Test GeminiAudioService methods."""

    @pytest.mark.asyncio
    async def test_transcribe_success(self, gemini_audio_service):
        """transcribe() should return transcription on success."""
        gemini_audio_service.model.generate_content = AsyncMock(
            return_value=MagicMock(text="Hello world")
        )

        result = await gemini_audio_service.transcribe(b"audio_data", mime_type="audio/wav")

        assert result == "Hello world"
        gemini_audio_service.model.generate_content.assert_called_once()

    @pytest.mark.asyncio
    async def test_transcribe_empty_audio(self, gemini_audio_service):
        """transcribe() should handle empty audio."""
        gemini_audio_service.model.generate_content = AsyncMock(
            return_value=MagicMock(text="")
        )

        result = await gemini_audio_service.transcribe(b"", mime_type="audio/wav")

        assert result == ""
        gemini_audio_service.model.generate_content.assert_called_once()

    @pytest.mark.asyncio
    async def test_transcribe_error_handling(self, gemini_audio_service):
        """transcribe() should handle errors."""
        gemini_audio_service.model.generate_content = AsyncMock(
            side_effect=Exception("API Error")
        )

        result = await gemini_audio_service.transcribe(b"audio_data", mime_type="audio/wav")

        assert result is None
        gemini_audio_service.model.generate_content.assert_called_once()

    @pytest.mark.asyncio
    async def test_synthesize_success(self, gemini_audio_service):
        """synthesize() should return audio on success."""
        mock_response = MagicMock()
        mock_response.candidates[0].content.parts[0].inline_data.data = b"audio_bytes"
        gemini_audio_service.model.generate_content = AsyncMock(return_value=mock_response)

        result = await gemini_audio_service.synthesize("Hello world")

        assert result == b"audio_bytes"
        gemini_audio_service.model.generate_content.assert_called_once()

    @pytest.mark.asyncio
    async def test_synthesize_error_handling(self, gemini_audio_service):
        """synthesize() should handle errors."""
        gemini_audio_service.model.generate_content = AsyncMock(
            side_effect=Exception("API Error")
        )

        result = await gemini_audio_service.synthesize("Hello world")

        assert result is None
        gemini_audio_service.model.generate_content.assert_called_once()
