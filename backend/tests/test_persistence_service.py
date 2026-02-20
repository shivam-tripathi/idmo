"""Unit tests for PersistenceService."""
import pytest
from unittest.mock import AsyncMock, MagicMock
from app.services.persistence_service import PersistenceService


@pytest.fixture
def persistence_service_no_db():
    """Create a PersistenceService without database."""
    return PersistenceService(db=None)


@pytest.fixture
def persistence_service_with_mock_db():
    """Create a PersistenceService with mocked database."""
    mock_db = MagicMock()
    service = PersistenceService(db=mock_db)
    return service


class TestPersistenceServiceWithoutDB:
    """Test PersistenceService behavior when DB is None."""

    @pytest.mark.asyncio
    async def test_get_conversation_returns_none(self, persistence_service_no_db):
        """get_conversation() should return None when DB is None."""
        conversation = await persistence_service_no_db.get_conversation("session123")
        assert conversation is None

    @pytest.mark.asyncio
    async def test_save_conversation_returns_none(self, persistence_service_no_db):
        """save_conversation() should return None when DB is None."""
        result = await persistence_service_no_db.save_conversation("session123", [])
        assert result is None

    @pytest.mark.asyncio
    async def test_get_turn_returns_none(self, persistence_service_no_db):
        """get_turn() should return None when DB is None."""
        turn = await persistence_service_no_db.get_turn("turn123")
        assert turn is None

    @pytest.mark.asyncio
    async def test_save_turn_returns_none(self, persistence_service_no_db):
        """save_turn() should return None when DB is None."""
        result = await persistence_service_no_db.save_turn({})
        assert result is None

    @pytest.mark.asyncio
    async def test_get_assessment_returns_none(self, persistence_service_no_db):
        """get_assessment() should return None when DB is None."""
        assessment = await persistence_service_no_db.get_assessment("assessment123")
        assert assessment is None

    @pytest.mark.asyncio
    async def test_save_assessment_returns_none(self, persistence_service_no_db):
        """save_assessment() should return None when DB is None."""
        result = await persistence_service_no_db.save_assessment({})
        assert result is None


class TestPersistenceServiceWithMockDB:
    """Test PersistenceService database operations."""

    @pytest.mark.asyncio
    async def test_get_conversation_queries_database(self, persistence_service_with_mock_db):
        """get_conversation() should query database when available."""
        mock_db = persistence_service_with_mock_db.db
        mock_db.conversations.find_one = AsyncMock(
            return_value={
                "id": "conv_001",
                "session_id": "session123",
                "turns": [],
                "created_at": "2024-01-01T00:00:00Z"
            }
        )

        conversation = await persistence_service_with_mock_db.get_conversation("session123")
        assert conversation is not None
        assert conversation.id == "conv_001"
        mock_db.conversations.find_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_save_conversation_inserts_into_database(self, persistence_service_with_mock_db):
        """save_conversation() should insert into database."""
        mock_db = persistence_service_with_mock_db.db
        mock_db.conversations.insert_one = AsyncMock()

        result = await persistence_service_with_mock_db.save_conversation("session123", [])

        assert result is not None
        mock_db.conversations.insert_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_get_turn_queries_database(self, persistence_service_with_mock_db):
        """get_turn() should query database when available."""
        mock_db = persistence_service_with_mock_db.db
        mock_db.turns.find_one = AsyncMock(
            return_value={
                "id": "turn_001",
                "session_id": "session123",
                "role": "user",
                "content": "Hello",
                "created_at": "2024-01-01T00:00:00Z"
            }
        )

        turn = await persistence_service_with_mock_db.get_turn("turn_001")
        assert turn is not None
        assert turn.id == "turn_001"
        mock_db.turns.find_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_save_turn_inserts_into_database(self, persistence_service_with_mock_db):
        """save_turn() should insert into database."""
        mock_db = persistence_service_with_mock_db.db
        mock_db.turns.insert_one = AsyncMock()

        turn_data = {
            "session_id": "session123",
            "role": "user",
            "content": "Hello"
        }

        result = await persistence_service_with_mock_db.save_turn(turn_data)
        assert result is not None
        mock_db.turns.insert_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_get_assessment_queries_database(self, persistence_service_with_mock_db):
        """get_assessment() should query database when available."""
        mock_db = persistence_service_with_mock_db.db
        mock_db.assessments.find_one = AsyncMock(
            return_value={
                "id": "assessment_001",
                "session_id": "session123",
                "score": 85,
                "feedback": "Good job!",
                "created_at": "2024-01-01T00:00:00Z"
            }
        )

        assessment = await persistence_service_with_mock_db.get_assessment("assessment_001")
        assert assessment is not None
        assert assessment.id == "assessment_001"
        mock_db.assessments.find_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_save_assessment_inserts_into_database(self, persistence_service_with_mock_db):
        """save_assessment() should insert into database."""
        mock_db = persistence_service_with_mock_db.db
        mock_db.assessments.insert_one = AsyncMock()

        assessment_data = {
            "session_id": "session123",
            "score": 85,
            "feedback": "Good job!"
        }

        result = await persistence_service_with_mock_db.save_assessment(assessment_data)
        assert result is not None
        mock_db.assessments.insert_one.assert_called_once()
