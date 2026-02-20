"""Unit tests for LearningTrackService."""
import pytest
from unittest.mock import AsyncMock, MagicMock
from app.services.learning_track_service import LearningTrackService


@pytest.fixture
def learning_track_service_no_db():
    """Create a LearningTrackService without database."""
    return LearningTrackService(db=None)


@pytest.fixture
def learning_track_service_with_mock_db():
    """Create a LearningTrackService with mocked database."""
    mock_db = MagicMock()
    service = LearningTrackService(db=mock_db)
    return service


class TestLearningTrackServiceWithoutDB:
    """Test LearningTrackService behavior when DB is None."""

    @pytest.mark.asyncio
    async def test_get_all_returns_empty_list(self, learning_track_service_no_db):
        """get_all() should return empty list when DB is None."""
        tracks = await learning_track_service_no_db.get_all()
        assert len(tracks) == 0

    @pytest.mark.asyncio
    async def test_get_by_id_returns_none(self, learning_track_service_no_db):
        """get_by_id() should return None when DB is None."""
        track = await learning_track_service_no_db.get_by_id("track123")
        assert track is None

    @pytest.mark.asyncio
    async def test_create_returns_none(self, learning_track_service_no_db):
        """create() should return None when DB is None."""
        data = {"name": "Test Track", "description": "Test"}
        track = await learning_track_service_no_db.create(data)
        assert track is None

    @pytest.mark.asyncio
    async def test_update_returns_none(self, learning_track_service_no_db):
        """update() should return None when DB is None."""
        track = await learning_track_service_no_db.update("track123", {"name": "Updated"})
        assert track is None

    @pytest.mark.asyncio
    async def test_delete_returns_false(self, learning_track_service_no_db):
        """delete() should return False when DB is None."""
        result = await learning_track_service_no_db.delete("track123")
        assert result is False

    @pytest.mark.asyncio
    async def test_assign_track_returns_none(self, learning_track_service_no_db):
        """assign_track() should return None when DB is None."""
        result = await learning_track_service_no_db.assign_track("track123", "child123")
        assert result is None

    @pytest.mark.asyncio
    async def test_get_child_tracks_returns_empty_list(self, learning_track_service_no_db):
        """get_child_tracks() should return empty list when DB is None."""
        tracks = await learning_track_service_no_db.get_child_tracks("child123")
        assert len(tracks) == 0


class TestLearningTrackServiceWithMockDB:
    """Test LearningTrackService database operations."""

    @pytest.mark.asyncio
    async def test_get_all_queries_database(self, learning_track_service_with_mock_db):
        """get_all() should query database when available."""
        mock_db = learning_track_service_with_mock_db.db
        mock_db.tracks.find.return_value.sort.return_value.to_list = AsyncMock(
            return_value=[
                {
                    "id": "track_001",
                    "name": "Test Track",
                    "description": "Test",
                    "is_active": True,
                    "created_at": "2024-01-01T00:00:00Z"
                }
            ]
        )

        tracks = await learning_track_service_with_mock_db.get_all()
        assert len(tracks) == 1
        assert tracks[0].id == "track_001"
        mock_db.tracks.find.assert_called_once()

    @pytest.mark.asyncio
    async def test_get_by_id_queries_database(self, learning_track_service_with_mock_db):
        """get_by_id() should query database when available."""
        mock_db = learning_track_service_with_mock_db.db
        mock_db.tracks.find_one = AsyncMock(
            return_value={
                "id": "track_001",
                "name": "Test Track",
                "description": "Test",
                "is_active": True,
                "created_at": "2024-01-01T00:00:00Z"
            }
        )

        track = await learning_track_service_with_mock_db.get_by_id("track_001")
        assert track is not None
        assert track.id == "track_001"
        mock_db.tracks.find_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_create_inserts_into_database(self, learning_track_service_with_mock_db):
        """create() should insert into database."""
        mock_db = learning_track_service_with_mock_db.db
        mock_db.tracks.insert_one = AsyncMock()

        data = {"name": "New Track", "description": "New"}

        track = await learning_track_service_with_mock_db.create(data)
        assert track is not None
        assert track.name == "New Track"
        mock_db.tracks.insert_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_update_updates_database(self, learning_track_service_with_mock_db):
        """update() should update database record."""
        mock_db = learning_track_service_with_mock_db.db
        mock_db.tracks.find_one_and_update = AsyncMock(
            return_value={
                "id": "track_001",
                "name": "Updated Track",
                "description": "Test",
                "is_active": True,
                "created_at": "2024-01-01T00:00:00Z"
            }
        )

        track = await learning_track_service_with_mock_db.update("track_001", {"name": "Updated"})
        assert track is not None
        assert track.name == "Updated Track"
        mock_db.tracks.find_one_and_update.assert_called_once()

    @pytest.mark.asyncio
    async def test_delete_soft_deletes_in_database(self, learning_track_service_with_mock_db):
        """delete() should soft delete in database."""
        mock_db = learning_track_service_with_mock_db.db
        mock_db.tracks.find_one_and_update = AsyncMock(return_value={"id": "track_001"})

        result = await learning_track_service_with_mock_db.delete("track_001")
        assert result is True
        call_args = mock_db.tracks.find_one_and_update.call_args
        assert call_args[0][1]["$set"]["is_active"] is False

    @pytest.mark.asyncio
    async def test_assign_track_inserts_into_database(self, learning_track_service_with_mock_db):
        """assign_track() should insert into database."""
        mock_db = learning_track_service_with_mock_db.db
        mock_db.track_assignments.insert_one = AsyncMock()

        result = await learning_track_service_with_mock_db.assign_track("track_001", "child_001")
        assert result is not None
        mock_db.track_assignments.insert_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_get_child_tracks_queries_database(self, learning_track_service_with_mock_db):
        """get_child_tracks() should query database for child tracks."""
        mock_db = learning_track_service_with_mock_db.db
        mock_db.track_assignments.find.return_value.to_list = AsyncMock(
            return_value=[
                {
                    "id": "assignment_001",
                    "track_id": "track_001",
                    "child_id": "child_001",
                    "status": "active"
                }
            ]
        )
        mock_db.tracks.find.return_value.to_list = AsyncMock(
            return_value=[
                {
                    "id": "track_001",
                    "name": "Test Track",
                    "description": "Test",
                    "is_active": True
                }
            ]
        )

        tracks = await learning_track_service_with_mock_db.get_child_tracks("child_001")
        assert len(tracks) == 1
        mock_db.track_assignments.find.assert_called_once()
