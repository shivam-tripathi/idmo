"""Unit tests for ModuleRouterService."""
import pytest
import json
from unittest.mock import AsyncMock, MagicMock, patch
from app.services.module_router_service import ModuleRouterService
from app.schemas.structured_outputs import ChildProfile


@pytest.fixture
def mock_settings():
    settings = MagicMock()
    settings.model_name = "claude-3-sonnet"
    settings.ollama_base_url = "http://localhost:11434"
    return settings


@pytest.fixture
def mock_claude_service():
    service = MagicMock()
    service.client = MagicMock()
    service.client.messages = MagicMock()
    service.client.messages.create = AsyncMock()
    return service


@pytest.fixture
def module_router(mock_settings, mock_claude_service):
    # Mock open to avoid missing SKILL.md issue
    with patch("builtins.open", MagicMock()):
        return ModuleRouterService(mock_settings, mock_claude_service)


@pytest.fixture
def sample_child_profile():
    return ChildProfile(
        child_id="child123",
        age=8,
        interests=["space", "robots"],
        active_skills=["skill1"]
    )


class TestModuleRouterService:
    """Test module routing decisions."""

    @pytest.mark.asyncio
    async def test_route_to_module_high_energy_skip(self, module_router, sample_child_profile):
        """Should skip routing if energy is high and turn is substantive."""
        result = await module_router.route_to_module(
            child_profile=sample_child_profile,
            energy_level=8,
            conversation_history=[{"role": "user", "content": "I want to talk about space and stars and galaxies and robots!"}]
        )
        assert result is None

    @pytest.mark.asyncio
    async def test_route_to_module_low_energy_trigger(self, module_router, sample_child_profile, mock_claude_service):
        """Should call Claude for routing if energy is low."""
        # Mock Claude response
        mock_response = MagicMock()
        mock_response.content = [MagicMock(text='{"selected_module": {"module_id": "alien_lab_01"}, "bridge_text": "Look!"}')]
        mock_claude_service.client.messages.create.return_value = mock_response

        result = await module_router.route_to_module(
            child_profile=sample_child_profile,
            energy_level=3,
            conversation_history=[{"role": "user", "content": "ok"}]
        )

        assert result is not None
        assert result["selected_module"]["module_id"] == "alien_lab_01"
        assert result["bridge_text"] == "Look!"
        mock_claude_service.client.messages.create.assert_called_once()

    def test_extract_recent_topics(self, module_router):
        """Should extract keywords from history."""
        history = [
            {"role": "user", "content": "I like dinosaurs"},
            {"role": "assistant", "content": "Dinosaurs are cool"},
            {"role": "user", "content": "T-Rex is my favorite building"}
        ]
        topics = module_router._extract_recent_topics(history)
        assert "dinosaurs" in topics or "favorite" in topics or "building" in topics
        assert len(topics) > 0
