"""Unit tests for SkillInjectorService."""
import pytest
import json
from unittest.mock import AsyncMock, MagicMock, patch
from app.services.skill_injector_service import SkillInjectorService
from app.schemas.structured_outputs import ChildProfile


@pytest.fixture
def mock_settings():
    settings = MagicMock()
    settings.model_name = "claude-3-sonnet"
    return settings


@pytest.fixture
def mock_claude_service():
    service = MagicMock()
    service.client = MagicMock()
    service.client.messages = MagicMock()
    service.client.messages.create = AsyncMock()
    return service


@pytest.fixture
def skill_injector(mock_settings, mock_claude_service):
    with patch("builtins.open", MagicMock()):
        return SkillInjectorService(mock_settings, mock_claude_service)


@pytest.fixture
def sample_child_profile():
    return ChildProfile(
        child_id="child123",
        age=8,
        interests=["space"],
        active_skills=["causal_reasoning"]
    )


class TestSkillInjectorService:
    """Test skill injection logic."""

    def test_should_inject_gates(self, skill_injector):
        """Should respect energy and spacing gates."""
        # Success case
        assert skill_injector._should_inject(7, 5, [{"role": "user", "content": "I built a huge tower"}]) is True
        
        # Low energy
        assert skill_injector._should_inject(3, 5, []) is False
        
        # Too soon
        assert skill_injector._should_inject(7, 1, []) is False
        
        # Fatigue
        assert skill_injector._should_inject(7, 5, [{"role": "user", "content": "idk"}]) is False

    @pytest.mark.asyncio
    async def test_inject_skill_success(self, skill_injector, sample_child_profile, mock_claude_service):
        """Should call Claude and return injection result."""
        mock_response = MagicMock()
        mock_response.content = [MagicMock(text='{"inject": true, "modified_response": "Wow! Why?", "skill_element": {"naturalness_score": 0.9}}')]
        mock_claude_service.client.messages.create.return_value = mock_response

        result = await skill_injector.inject_skill(
            current_response="Wow!",
            skill_id="causal_reasoning",
            skill_name="Causal Reasoning",
            skill_description="Cause and effect",
            child_profile=sample_child_profile,
            conversation_history=[{"role": "user", "content": "My plant died"}],
            energy_level=7,
            turns_since_last_injection=5
        )

        assert result is not None
        assert result["inject"] is True
        assert result["modified_response"] == "Wow! Why?"
        mock_claude_service.client.messages.create.assert_called_once()
