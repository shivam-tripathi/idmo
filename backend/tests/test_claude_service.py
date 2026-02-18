"""Unit tests for ClaudeService."""
import pytest
import json
from unittest.mock import AsyncMock, MagicMock, patch
from app.services.claude_service import ClaudeService
from app.schemas import ChildProfile, AgentResponse, SafetyFlags


@pytest.fixture
def mock_settings():
    """Create mock settings for testing."""
    settings = MagicMock()
    settings.client_api_key = "test_key"
    settings.use_ollama = False
    settings.ollama_base_url = "http://localhost:11434"
    settings.ollama_model = "llama2"
    settings.model_name = "claude-3-sonnet-20240229"
    settings.assessment_model_name = "claude-3-haiku-20240307"
    settings.max_tokens = 1000
    settings.temperature = 0.7
    return settings


@pytest.fixture
def mock_safety_service():
    """Create mock safety service."""
    service = MagicMock()
    service.pre_message_check = AsyncMock(return_value={"block": False})
    service.post_message_check = AsyncMock(return_value={})
    return service


@pytest.fixture
def mock_character_service():
    """Create mock character service."""
    service = MagicMock()
    service.get_by_id = AsyncMock(return_value=None)
    return service


@pytest.fixture
def claude_service(mock_settings, mock_safety_service, mock_character_service):
    """Create ClaudeService instance with mocks."""
    return ClaudeService(
        settings=mock_settings,
        safety_service=mock_safety_service,
        char_service=mock_character_service
    )


@pytest.fixture
def sample_child_profile():
    """Create sample child profile."""
    return ChildProfile(
        child_id="child123",
        age=8,
        interests=["soccer", "drawing"],
        active_skills=["skill1", "skill2"]
    )


class TestClaudeServiceInitialization:
    """Test ClaudeService initialization."""

    def test_init_with_anthropic(self, mock_settings, mock_safety_service, mock_character_service):
        """Test initialization with Anthropic API."""
        mock_settings.use_ollama = False

        service = ClaudeService(
            settings=mock_settings,
            safety_service=mock_safety_service,
            char_service=mock_character_service
        )

        assert service.settings == mock_settings
        assert service.safety_service == mock_safety_service
        assert service.character_service == mock_character_service
        assert service.max_tokens == 1000
        assert service.temperature == 0.7

    def test_init_with_ollama(self, mock_settings, mock_safety_service, mock_character_service):
        """Test initialization with Ollama."""
        mock_settings.use_ollama = True

        service = ClaudeService(
            settings=mock_settings,
            safety_service=mock_safety_service,
            char_service=mock_character_service
        )

        assert service.settings == mock_settings


class TestSystemPromptBuilding:
    """Test system prompt building."""

    @pytest.mark.asyncio
    async def test_build_system_prompt_no_character(self, claude_service):
        """Test building system prompt without character."""
        prompt = await claude_service.build_system_prompt(None, None)

        assert "YOUR PERSONA" in prompt
        assert "You are a friendly and curious AI companion for children" in prompt
        assert "ENGINE RULES" in prompt
        assert "CHILD CONTEXT" in prompt

    @pytest.mark.asyncio
    async def test_build_system_prompt_with_character(self, claude_service, mock_character_service):
        """Test building system prompt with character."""
        # Mock character service to return a character
        mock_character = MagicMock()
        mock_character.persona_prompt = "You are a pirate AI!"
        mock_character_service.get_by_id = AsyncMock(return_value=mock_character)

        prompt = await claude_service.build_system_prompt(None, "char123")

        assert "You are a pirate AI!" in prompt
        mock_character_service.get_by_id.assert_called_once_with("char123")

    @pytest.mark.asyncio
    async def test_build_system_prompt_with_child_profile(self, claude_service, sample_child_profile):
        """Test building system prompt with child profile."""
        prompt = await claude_service.build_system_prompt(sample_child_profile, None)

        assert "Age: 8" in prompt
        assert "soccer, drawing" in prompt
        assert "skill1, skill2" in prompt


class TestStructuredOutputParsing:
    """Test structured response parsing."""

    def test_parse_structured_response_valid_json(self, claude_service, sample_child_profile):
        """Test parsing valid JSON response."""
        response_text = '''
        Some text before
        {
            "response_text": "Hello there!",
            "skill_attempted": {
                "skill_id": "test_skill",
                "skill_name": "Test Skill",
                "context": "Testing context",
                "confidence": 0.8
            },
            "energy_level": 7,
            "should_assess": false,
            "mode": "free_conversation",
            "confidence": 0.9,
            "active_skills": ["skill1"]
        }
        Some text after
        '''

        result = claude_service._parse_structured_response(response_text, sample_child_profile)

        assert isinstance(result, AgentResponse)
        assert result.response_text == "Hello there!"
        assert result.energy_level == 7
        assert result.skill_attempted.skill_id == "test_skill"

    def test_parse_structured_response_invalid_json(self, claude_service, sample_child_profile):
        """Test parsing invalid JSON falls back to basic response."""
        response_text = "This is not JSON at all"

        result = claude_service._parse_structured_response(response_text, sample_child_profile)

        assert isinstance(result, AgentResponse)
        assert result.response_text == "This is not JSON at all"
        assert result.energy_level == 5
        assert result.confidence == 0.5
        assert result.active_skills == ["skill1", "skill2"]  # From sample profile


class TestConversationResponse:
    """Test conversation response methods."""

    @pytest.mark.asyncio
    async def test_get_conversation_response_success(self, claude_service):
        """Test successful conversation response."""
        # Mock the streaming method to yield a complete response
        async def mock_stream(*args, **kwargs):
            yield json.dumps({
                "type": "complete",
                "response": {
                    "response_text": "Test response",
                    "energy_level": 5,
                    "should_assess": False,
                    "mode": "free_conversation",
                    "confidence": 0.8,
                    "active_skills": []
                }
            })

        with patch.object(claude_service, 'stream_conversation', side_effect=mock_stream):
            result = await claude_service.get_conversation_response(
                child_id="child123",
                user_message="Hello",
                conversation_history=[]
            )

            assert result["response_text"] == "Test response"
            assert result["energy_level"] == 5

    @pytest.mark.asyncio
    async def test_get_conversation_response_error(self, claude_service):
        """Test conversation response with error."""
        async def mock_stream(*args, **kwargs):
            yield json.dumps({
                "type": "error",
                "message": "Test error"
            })

        with patch.object(claude_service, 'stream_conversation', side_effect=mock_stream):
            with pytest.raises(RuntimeError, match="Test error"):
                await claude_service.get_conversation_response(
                    child_id="child123",
                    user_message="Hello",
                    conversation_history=[]
                )


class TestAssessmentAndRouting:
    """Test assessment and routing methods."""

    @pytest.mark.asyncio
    async def test_run_assessment_uncertain(self, claude_service):
        """Test running assessment with empty context (returns uncertain)."""
        result = await claude_service.run_assessment(
            child_id="child123",
            skill_id="skill1",
            skill_name="Test Skill",
            conversation_context=[]
        )

        assert result["skill_id"] == "skill1"
        assert result["assessment_category"] == "uncertain"
        assert result["score"] == 0.0

    @pytest.mark.asyncio
    async def test_route_to_module(self, claude_service, sample_child_profile):
        """Test routing to module (currently returns None)."""
        result = await claude_service.route_to_module(
            child_profile=sample_child_profile,
            energy_level=7,
            recent_topics=["topic1"]
        )

        assert result is None

    @pytest.mark.asyncio
    async def test_inject_skill(self, claude_service, sample_child_profile):
        """Test skill injection (currently returns original message)."""
        result = await claude_service.inject_skill(
            current_message="Hello world",
            skill_id="skill1",
            child_profile=sample_child_profile,
            conversation_history=[]
        )

        assert result == "Hello world"
