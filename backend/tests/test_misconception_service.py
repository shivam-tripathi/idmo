"""Unit tests for MisconceptionService."""
import pytest
from unittest.mock import AsyncMock, MagicMock
from app.services.misconception_service import MisconceptionService


@pytest.fixture
def misconception_service_no_db():
    """Create a MisconceptionService without database."""
    return MisconceptionService(db=None)


@pytest.fixture
def misconception_service_with_mock_db():
    """Create a MisconceptionService with mocked database."""
    mock_db = MagicMock()
    service = MisconceptionService(db=mock_db)
    return service


class TestMisconceptionServiceWithoutDB:
    """Test MisconceptionService behavior when DB is None."""

    @pytest.mark.asyncio
    async def test_get_misconception_returns_none(self, misconception_service_no_db):
        """get_misconception() should return None when DB is None."""
        misconception = await misconception_service_no_db.get_misconception("misconception123")
        assert misconception is None

    @pytest.mark.asyncio
    async def test_create_misconception_returns_none(self, misconception_service_no_db):
        """create_misconception() should return None when DB is None."""
        data = {"session_id": "session123", "topic": "math"}
        misconception = await misconception_service_no_db.create_misconception(data)
        assert misconception is None

    @pytest.mark.asyncio
    async def test_update_misconception_returns_none(self, misconception_service_no_db):
        """update_misconception() should return None when DB is None."""
        misconception = await misconception_service_no_db.update_misconception("misconception123", {"resolved": True})
        assert misconception is None

    @pytest.mark.asyncio
    async def test_resolve_misconception_returns_none(self, misconception_service_no_db):
        """resolve_misconception() should return None when DB is None."""
        result = await misconception_service_no_db.resolve_misconception("misconception123")
        assert result is None

    @pytest.mark.asyncio
    async def test_get_child_misconceptions_returns_empty_list(self, misconception_service_no_db):
        """get_child_misconceptions() should return empty list when DB is None."""
        misconceptions = await misconception_service_no_db.get_child_misconceptions("child123")
        assert len(misconceptions) == 0


class TestMisconceptionServiceWithMockDB:
    """Test MisconceptionService database operations."""

    @pytest.mark.asyncio
    async def test_get_misconception_queries_database(self, misconception_service_with_mock_db):
        """get_misconception() should query database when available."""
        mock_db = misconception_service_with_mock_db.db
        mock_db.misconceptions.find_one = AsyncMock(
            return_value={
                "id": "misconception_001",
                "session_id": "session123",
                "topic": "math",
                "content": "Common misconception",
                "is_resolved": False,
                "created_at": "2024-01-01T00:00:00Z"
            }
        )

        misconception = await misconception_service_with_mock_db.get_misconception("misconception_001")
        assert misconception is not None
        assert misconception.topic == "math"
        assert misconception.is_resolved is False
        mock_db.misconceptions.find_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_create_misconception_inserts_into_database(self, misconception_service_with_mock_db):
        """create_misconception() should insert into database."""
        mock_db = misconception_service_with_mock_db.db
        mock_db.misconceptions.insert_one = AsyncMock()

        data = {"session_id": "session123", "topic": "math", "content": "New misconception"}

        misconception = await misconception_service_with_mock_db.create_misconception(data)
        assert misconception is not None
        assert misconception.topic == "math"
        mock_db.misconceptions.insert_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_update_misconception_updates_database(self, misconception_service_with_mock_db):
        """update_misconception() should update database record."""
        mock_db = misconception_service_with_mock_db.db
        mock_db.misconceptions.find_one_and_update = AsyncMock(
            return_value={
                "id": "misconception_001",
                "session_id": "session123",
                "topic": "math",
                "content": "Common misconception",
                "is_resolved": True,
                "created_at": "2024-01-01T00:00:00Z"
            }
        )

        misconception = await misconception_service_with_mock_db.update_misconception("misconception_001", {"is_resolved": True})
        assert misconception is not None
        assert misconception.is_resolved is True
        mock_db.misconceptions.find_one_and_update.assert_called_once()

    @pytest.mark.asyncio
    async def test_resolve_misconception_updates_database(self, misconception_service_with_mock_db):
        """resolve_misconception() should update database record."""
        mock_db = misconception_service_with_mock_db.db
        mock_db.misconceptions.find_one_and_update = AsyncMock(
            return_value={
                "id": "misconception_001",
                "session_id": "session123",
                "topic": "math",
                "content": "Common misconception",
                "is_resolved": True,
                "created_at": "2024-01-01T00:00:00Z"
            }
        )

        result = await misconception_service_with_mock_db.resolve_misconception("misconception_001")
        assert result is not None
        assert result.is_resolved is True
        mock_db.misconceptions.find_one_and_update.assert_called_once()

    @pytest.mark.asyncio
    async def test_get_child_misconceptions_queries_database(self, misconception_service_with_mock_db):
        """get_child_misconceptions() should query database for child misconceptions."""
        mock_db = misconception_service_with_mock_db.db
        mock_db.misconceptions.find.return_value.sort.return_value.to_list = AsyncMock(
            return_value=[
                {
                    "id": "misconception_001",
                    "child_id": "child123",
                    "topic": "math",
                    "content": "Common misconception",
                    "is_resolved": False,
                    "created_at": "2024-01-01T00:00:00Z"
                }
            ]
        )

        misconceptions = await misconception_service_with_mock_db.get_child_misconceptions("child123")
        assert len(misconceptions) == 1
        assert misconceptions[0].topic == "math"
        mock_db.misconceptions.find.assert_called_once()
