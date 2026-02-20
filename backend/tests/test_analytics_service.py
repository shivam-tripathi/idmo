"""Unit tests for AnalyticsService."""
import pytest
from unittest.mock import AsyncMock, MagicMock
from app.services.analytics_service import AnalyticsService


@pytest.fixture
def analytics_service_no_db():
    """Create an AnalyticsService without database."""
    return AnalyticsService(db=None)


@pytest.fixture
def analytics_service_with_mock_db():
    """Create an AnalyticsService with mocked database."""
    mock_db = MagicMock()
    service = AnalyticsService(db=mock_db)
    return service


class TestAnalyticsServiceWithoutDB:
    """Test AnalyticsService behavior when DB is None."""

    @pytest.mark.asyncio
    async def test_record_event_returns_none(self, analytics_service_no_db):
        """record_event() should return None when DB is None."""
        result = await analytics_service_no_db.record_event("test_event", {})
        assert result is None

    @pytest.mark.asyncio
    async def test_get_stats_returns_none(self, analytics_service_no_db):
        """get_stats() should return None when DB is None."""
        stats = await analytics_service_no_db.get_stats("parent123")
        assert stats is None

    @pytest.mark.asyncio
    async def test_get_daily_stats_returns_none(self, analytics_service_no_db):
        """get_daily_stats() should return None when DB is None."""
        stats = await analytics_service_no_db.get_daily_stats("parent123", "2024-01-01")
        assert stats is None

    @pytest.mark.asyncio
    async def test_get_weekly_stats_returns_none(self, analytics_service_no_db):
        """get_weekly_stats() should return None when DB is None."""
        stats = await analytics_service_no_db.get_weekly_stats("parent123", "2024-W01")
        assert stats is None

    @pytest.mark.asyncio
    async def test_get_monthly_stats_returns_none(self, analytics_service_no_db):
        """get_monthly_stats() should return None when DB is None."""
        stats = await analytics_service_no_db.get_monthly_stats("parent123", "2024-01")
        assert stats is None


class TestAnalyticsServiceWithMockDB:
    """Test AnalyticsService database operations."""

    @pytest.mark.asyncio
    async def test_record_event_inserts_into_database(self, analytics_service_with_mock_db):
        """record_event() should insert into database."""
        mock_db = analytics_service_with_mock_db.db
        mock_db.analytics.insert_one = AsyncMock()

        result = await analytics_service_with_mock_db.record_event("test_event", {"data": "value"})

        assert result is not None
        mock_db.analytics.insert_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_get_stats_queries_database(self, analytics_service_with_mock_db):
        """get_stats() should query database when available."""
        mock_db = analytics_service_with_mock_db.db
        mock_db.analytics.aggregate = AsyncMock(
            return_value=[
                {"total_events": 10, "unique_events": 5}
            ]
        )

        stats = await analytics_service_with_mock_db.get_stats("parent123")
        assert stats is not None
        assert stats["total_events"] == 10
        mock_db.analytics.aggregate.assert_called_once()

    @pytest.mark.asyncio
    async def test_get_daily_stats_queries_database(self, analytics_service_with_mock_db):
        """get_daily_stats() should query database for daily stats."""
        mock_db = analytics_service_with_mock_db.db
        mock_db.analytics.aggregate = AsyncMock(
            return_value=[
                {"date": "2024-01-01", "event_count": 5}
            ]
        )

        stats = await analytics_service_with_mock_db.get_daily_stats("parent123", "2024-01-01")
        assert stats is not None
        mock_db.analytics.aggregate.assert_called_once()

    @pytest.mark.asyncio
    async def test_get_weekly_stats_queries_database(self, analytics_service_with_mock_db):
        """get_weekly_stats() should query database for weekly stats."""
        mock_db = analytics_service_with_mock_db.db
        mock_db.analytics.aggregate = AsyncMock(
            return_value=[
                {"week": "2024-W01", "event_count": 10}
            ]
        )

        stats = await analytics_service_with_mock_db.get_weekly_stats("parent123", "2024-W01")
        assert stats is not None
        mock_db.analytics.aggregate.assert_called_once()

    @pytest.mark.asyncio
    async def test_get_monthly_stats_queries_database(self, analytics_service_with_mock_db):
        """get_monthly_stats() should query database for monthly stats."""
        mock_db = analytics_service_with_mock_db.db
        mock_db.analytics.aggregate = AsyncMock(
            return_value=[
                {"month": "2024-01", "event_count": 15}
            ]
        )

        stats = await analytics_service_with_mock_db.get_monthly_stats("parent123", "2024-01")
        assert stats is not None
        mock_db.analytics.aggregate.assert_called_once()
