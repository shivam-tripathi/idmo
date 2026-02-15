"""Shared test fixtures and configuration."""
import os
import pytest
from unittest.mock import AsyncMock, MagicMock

# Set up test environment variables BEFORE importing app modules
os.environ.setdefault("JWT_SECRET", "test_jwt_secret_for_testing_only")
os.environ.setdefault("MONGO_URI", "mongodb://localhost:27017")
os.environ.setdefault("MONGO_DB", "idmo_test")
os.environ.setdefault("MONGO_ENABLED", "true")


@pytest.fixture
def mock_db():
    """Create a mock database for testing."""
    db = MagicMock()
    # Common collections
    db.parents = MagicMock()
    db.children = MagicMock()
    db.conversations = MagicMock()
    db.sessions = MagicMock()
    db.refresh_tokens = MagicMock()
    db.characters = MagicMock()
    return db


@pytest.fixture
def sample_parent():
    """Create sample parent data."""
    return {
        "parent_id": "parent123",
        "email": "parent@example.com",
        "name": "Test Parent",
        "is_active": True,
        "is_admin": False,
        "child_ids": ["child1", "child2"]
    }


@pytest.fixture
def sample_child():
    """Create sample child data."""
    return {
        "child_id": "child123",
        "parent_id": "parent123",
        "name": "Test Child",
        "age": 8,
        "interests": ["soccer", "drawing"],
        "active_skills": ["skill1", "skill2"]
    }


@pytest.fixture
def sample_character():
    """Create sample character data."""
    return {
        "id": "char123",
        "name": "Test Character",
        "description": "A test character",
        "persona_prompt": "You are a test character",
        "greeting_message": "Hello!",
        "is_active": True,
        "tags": ["friendly"],
        "specialized_interests": ["games"],
        "preferred_skills": ["skill1"]
    }


@pytest.fixture
def mock_settings():
    """Create mock settings for testing."""
    settings = MagicMock()
    settings.client_api_key = "test_key"
    settings.use_ollama = False
    settings.ollama_base_url = "http://localhost:11434"
    settings.ollama_model = "llama2"
    settings.model_name = "claude-3-sonnet-20240229"
    settings.max_tokens = 1000
    settings.temperature = 0.7
    settings.access_token_expire_minutes = 30
    settings.refresh_token_expire_days = 7
    settings.jwt_secret = "test_secret"
    settings.jwt_algorithm = "HS256"
    settings.google_client_id = "test_client_id"
    settings.gemini_api_key = "gemini_key"
    settings.gemini_audio_model = "gemini-pro"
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
def test_client():
    """Create a test client for the FastAPI app."""
    return TestClient(app)


@pytest.fixture
def sample_parent():
    """Create sample parent data."""
    return {
        "parent_id": "parent123",
        "email": "parent@example.com",
        "name": "Test Parent",
        "is_active": True,
        "is_admin": False,
        "child_ids": ["child1", "child2"]
    }


@pytest.fixture
def sample_child():
    """Create sample child data."""
    return {
        "child_id": "child123",
        "parent_id": "parent123",
        "name": "Test Child",
        "age": 8,
        "interests": ["soccer", "drawing"],
        "active_skills": ["skill1", "skill2"]
    }


@pytest.fixture
def sample_character():
    """Create sample character data."""
    return {
        "id": "char123",
        "name": "Test Character",
        "description": "A test character",
        "persona_prompt": "You are a test character",
        "greeting_message": "Hello!",
        "is_active": True,
        "tags": ["friendly"],
        "specialized_interests": ["games"],
        "preferred_skills": ["skill1"]
    }


@pytest.fixture
def mock_settings():
    """Create mock settings for testing."""
    settings = MagicMock()
    settings.client_api_key = "test_key"
    settings.use_ollama = False
    settings.ollama_base_url = "http://localhost:11434"
    settings.ollama_model = "llama2"
    settings.model_name = "claude-3-sonnet-20240229"
    settings.max_tokens = 1000
    settings.temperature = 0.7
    settings.access_token_expire_minutes = 30
    settings.refresh_token_expire_days = 7
    settings.jwt_secret = "test_secret"
    settings.jwt_algorithm = "HS256"
    settings.google_client_id = "test_client_id"
    settings.gemini_api_key = "gemini_key"
    settings.gemini_audio_model = "gemini-pro"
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
def test_client():
    """Create a test client for the FastAPI app."""
    return TestClient(app)