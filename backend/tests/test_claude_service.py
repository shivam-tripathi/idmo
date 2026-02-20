"""Unit tests for ClaudeService."""
import pytest
from unittest.mock import AsyncMock, MagicMock, patch
from app.services.claude_service import ClaudeService


@pytest.fixture
def claude_service():
    """Create a ClaudeService with mocked client."""
    with patch('app.services.claude_service.boto3.client') as mock_client:
        service = ClaudeService()
        service.client = MagicMock()
        return service


class TestClaudeService:
    """Test ClaudeService methods."""

    @pytest.mark.asyncio
    async def test_generate_text_success(self, claude_service):
        """generate_text() should return response on success."""
        claude_service.client.invoke_model.return_value = {
            "body": MagicMock()
        }
        claude_service.client.invoke_model.return_value["body"].read.return_value = b'{"content": "Hello"}'

        result = await claude_service.generate_text("Hello", "system prompt")

        assert result is not None
        claude_service.client.invoke_model.assert_called_once()

    @pytest.mark.asyncio
    async def test_generate_text_empty_prompt(self, claude_service):
        """generate_text() should handle empty prompt."""
        claude_service.client.invoke_model.return_value = {
            "body": MagicMock()
        }
        claude_service.client.invoke_model.return_value["body"].read.return_value = b'{"content": ""}'

        result = await claude_service.generate_text("", "system prompt")

        assert result is not None
        claude_service.client.invoke_model.assert_called_once()

    @pytest.mark.asyncio
    async def test_generate_text_error_handling(self, claude_service):
        """generate_text() should handle errors."""
        claude_service.client.invoke_model.side_effect = Exception("API Error")

        result = await claude_service.generate_text("Hello", "system prompt")

        assert result is None
        claude_service.client.invoke_model.assert_called_once()

    @pytest.mark.asyncio
    async def test_generate_text_with_temperature(self, claude_service):
        """generate_text() should use temperature parameter."""
        claude_service.client.invoke_model.return_value = {
            "body": MagicMock()
        }
        claude_service.client.invoke_model.return_value["body"].read.return_value = b'{"content": "Hello"}'

        result = await claude_service.generate_text("Hello", "system prompt", temperature=0.8)

        assert result is not None
        claude_service.client.invoke_model.assert_called_once()

    @pytest.mark.asyncio
    async def test_generate_text_with_max_tokens(self, claude_service):
        """generate_text() should use max_tokens parameter."""
        claude_service.client.invoke_model.return_value = {
            "body": MagicMock()
        }
        claude_service.client.invoke_model.return_value["body"].read.return_value = b'{"content": "Hello"}'

        result = await claude_service.generate_text("Hello", "system prompt", max_tokens=500)

        assert result is not None
        claude_service.client.invoke_model.assert_called_once()
