"""Unit tests for OpenAIAudioService."""
import pytest
from unittest.mock import AsyncMock, MagicMock, patch
from app.services.openai_audio_service import OpenAIAudioService


@pytest.fixture
def openai_audio_service():
    """Create an OpenAIAudioService with mocked client."""
    with patch('app.services.openai_audio_service.OpenAI') as mock_openai:
        service = OpenAIAudioService()
        service.client = MagicMock()
        return service


class TestOpenAIAudioService:
    """Test OpenAIAudioService methods."""

    @pytest.mark.asyncio
    async def test_transcribe_success(self, openai_audio_service):
        """transcribe() should return transcription on success."""
        openai_audio_service.client.audio.transcriptions.create = AsyncMock(
            return_value=MagicMock(text="Hello world")
        )

        result = await openai_audio_service.transcribe(b"audio_data", mime_type="audio/wav", filename="test.wav")

        assert result == "Hello world"
        openai_audio_service.client.audio.transcriptions.create.assert_called_once()

    @pytest.mark.asyncio
    async def test_transcribe_empty_audio(self, openai_audio_service):
        """transcribe() should handle empty audio."""
        openai_audio_service.client.audio.transcriptions.create = AsyncMock(
            return_value=MagicMock(text="")
        )

        result = await openai_audio_service.transcribe(b"", mime_type="audio/wav", filename="test.wav")

        assert result == ""
        openai_audio_service.client.audio.transcriptions.create.assert_called_once()

    @pytest.mark.asyncio
    async def test_transcribe_error_handling(self, openai_audio_service):
        """transcribe() should handle errors."""
        openai_audio_service.client.audio.transcriptions.create = AsyncMock(
            side_effect=Exception("API Error")
        )

        result = await openai_audio_service.transcribe(b"audio_data", mime_type="audio/wav", filename="test.wav")

        assert result is None
        openai_audio_service.client.audio.transcriptions.create.assert_called_once()

    @pytest.mark.asyncio
    async def test_synthesize_success(self, openai_audio_service):
        """synthesize() should return audio on success."""
        mock_response = MagicMock()
        mock_response.read.return_value = b"audio_bytes"
        openai_audio_service.client.audio.speech.create = AsyncMock(return_value=mock_response)

        result = await openai_audio_service.synthesize("Hello world")

        assert result == b"audio_bytes"
        openai_audio_service.client.audio.speech.create.assert_called_once()

    @pytest.mark.asyncio
    async def test_synthesize_error_handling(self, openai_audio_service):
        """synthesize() should handle errors."""
        openai_audio_service.client.audio.speech.create = AsyncMock(
            side_effect=Exception("API Error")
        )

        result = await openai_audio_service.synthesize("Hello world")

        assert result is None
        openai_audio_service.client.audio.speech.create.assert_called_once()
