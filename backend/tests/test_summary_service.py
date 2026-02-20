"""Unit tests for SummaryService."""
import pytest
from unittest.mock import AsyncMock, MagicMock
from app.services.summary_service import SummaryService


@pytest.fixture
def summary_service_no_db():
    """Create a SummaryService without database."""
    return SummaryService(db=None)


@pytest.fixture
def summary_service_with_mock_db():
    """Create a SummaryService with mocked database."""
    mock_db = MagicMock()
    service = SummaryService(db=mock_db)
    return service


class TestSummaryServiceWithoutDB:
    """Test SummaryService behavior when DB is None."""

    @pytest.mark.asyncio
    async def test_get_summary_returns_none(self, summary_service_no_db):
        """get_summary() should return None when DB is None."""
        summary = await summary_service_no_db.get_summary("session123")
        assert summary is None

    @pytest.mark.asyncio
    async def test_create_summary_returns_none(self, summary_service_no_db):
        """create_summary() should return None when DB is None."""
        data = {
            "session_id": "session123",
            "summary": "Test summary",
            "summary_type": "session"
        }
        summary = await summary_service_no_db.create_summary(data)
        assert summary is None

    @pytest.mark.asyncio
    async def test_update_summary_returns_none(self, summary_service_no_db):
        """update_summary() should return None when DB is None."""
        summary = await summary_service_no_db.update_summary("session123", {"summary": "Updated"})
        assert summary is None

    @pytest.mark.asyncio
    async def test_get_child_summary_returns_none(self, summary_service_no_db):
        """get_child_summary() should return None when DB is None."""
        summary = await summary_service_no_db.get_child_summary("child123", "week")
        assert summary is None

    @pytest.mark.asyncio
    async def test_get_parent_summary_returns_none(self, summary_service_no_db):
        """get_parent_summary() should return None when DB is None."""
        summary = await summary_service_no_db.get_parent_summary("parent123", "month")
        assert summary is None


class TestSummaryServiceWithMockDB:
    """Test SummaryService database operations."""

    @pytest.mark.asyncio
    async def test_get_summary_queries_database(self, summary_service_with_mock_db):
        """get_summary() should query database when available."""
        mock_db = summary_service_with_mock_db.db
        mock_db.summaries.find_one = AsyncMock(
            return_value={
                "id": "summary_001",
                "session_id": "session123",
                "summary": "Test summary",
                "summary_type": "session",
                "created_at": "2024-01-01T00:00:00Z"
            }
        )

        summary = await summary_service_with_mock_db.get_summary("session123")
        assert summary is not None
        assert summary.summary == "Test summary"
        mock_db.summaries.find_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_create_summary_inserts_into_database(self, summary_service_with_mock_db):
        """create_summary() should insert into database."""
        mock_db = summary_service_with_mock_db.db
        mock_db.summaries.insert_one = AsyncMock()

        data = {
            "session_id": "session123",
            "summary": "New summary",
            "summary_type": "session"
        }

        summary = await summary_service_with_mock_db.create_summary(data)
        assert summary is not None
        assert summary.summary == "New summary"
        mock_db.summaries.insert_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_update_summary_updates_database(self, summary_service_with_mock_db):
        """update_summary() should update database record."""
        mock_db = summary_service_with_mock_db.db
        mock_db.summaries.find_one_and_update = AsyncMock(
            return_value={
                "id": "summary_001",
                "session_id": "session123",
                "summary": "Updated summary",
                "summary_type": "session",
                "created_at": "2024-01-01T00:00:00Z"
            }
        )

        summary = await summary_service_with_mock_db.update_summary("session123", {"summary": "Updated"})
        assert summary is not None
        assert summary.summary == "Updated summary"
        mock_db.summaries.find_one_and_update.assert_called_once()

    @pytest.mark.asyncio
    async def test_get_child_summary_queries_database(self, summary_service_with_mock_db):
        """get_child_summary() should query database for child summaries."""
        mock_db = summary_service_with_mock_db.db
        mock_db.summaries.find.return_value.sort.return_value.to_list = AsyncMock(
            return_value=[
                {
                    "id": "summary_001",
                    "child_id": "child123",
                    "summary": "Week 1 summary",
                    "summary_type": "weekly",
                    "created_at": "2024-01-01T00:00:00Z"
                }
            ]
        )

        summaries = await summary_service_with_mock_db.get_child_summary("child123", "week")
        assert len(summaries) == 1
        assert summaries[0].summary == "Week 1 summary"
        mock_db.summaries.find.assert_called_once()

    @pytest.mark.asyncio
    async def test_get_parent_summary_queries_database(self, summary_service_with_mock_db):
        """get_parent_summary() should query database for parent summaries."""
        mock_db = summary_service_with_mock_db.db
        mock_db.summaries.find.return_value.sort.return_value.to_list = AsyncMock(
            return_value=[
                {
                    "id": "summary_001",
                    "parent_id": "parent123",
                    "summary": "Monthly summary",
                    "summary_type": "monthly",
                    "created_at": "2024-01-01T00:00:00Z"
                }
            ]
        )

        summaries = await summary_service_with_mock_db.get_parent_summary("parent123", "month")
        assert len(summaries) == 1
        assert summaries[0].summary == "Monthly summary"
        mock_db.summaries.find.assert_called_once()
