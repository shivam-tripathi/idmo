"""Unit tests for NotificationService."""
import pytest
from unittest.mock import AsyncMock, MagicMock
from app.services.notification_service import NotificationService


@pytest.fixture
def notification_service_no_db():
    """Create a NotificationService without database."""
    return NotificationService(db=None)


@pytest.fixture
def notification_service_with_mock_db():
    """Create a NotificationService with mocked database."""
    mock_db = MagicMock()
    service = NotificationService(db=mock_db)
    return service


class TestNotificationServiceWithoutDB:
    """Test NotificationService behavior when DB is None."""

    @pytest.mark.asyncio
    async def test_get_all_returns_empty_list(self, notification_service_no_db):
        """get_all() should return empty list when DB is None."""
        notifications = await notification_service_no_db.get_all()
        assert len(notifications) == 0

    @pytest.mark.asyncio
    async def test_get_by_id_returns_none(self, notification_service_no_db):
        """get_by_id() should return None when DB is None."""
        notification = await notification_service_no_db.get_by_id("nonexistent_id")
        assert notification is None

    @pytest.mark.asyncio
    async def test_create_returns_none(self, notification_service_no_db):
        """create() should return None when DB is None."""
        data = {
            "parent_id": "parent123",
            "title": "Test Notification",
            "message": "Test message",
            "type": "info"
        }
        notification = await notification_service_no_db.create(data)
        assert notification is None

    @pytest.mark.asyncio
    async def test_update_returns_none(self, notification_service_no_db):
        """update() should return None when DB is None."""
        notification = await notification_service_no_db.update("nonexistent", {"title": "Updated"})
        assert notification is None

    @pytest.mark.asyncio
    async def test_delete_returns_false(self, notification_service_no_db):
        """delete() should return False when DB is None."""
        result = await notification_service_no_db.delete("nonexistent")
        assert result is False

    @pytest.mark.asyncio
    async def test_mark_as_read_returns_none(self, notification_service_no_db):
        """mark_as_read() should return None when DB is None."""
        notification = await notification_service_no_db.mark_as_read("nonexistent")
        assert notification is None

    @pytest.mark.asyncio
    async def test_send_notification_returns_none(self, notification_service_no_db):
        """send_notification() should return None when DB is None."""
        result = await notification_service_no_db.send_notification(
            parent_id="parent123",
            title="Test",
            message="Test message",
            notification_type="info"
        )
        assert result is None


class TestNotificationServiceWithMockDB:
    """Test NotificationService database operations."""

    @pytest.mark.asyncio
    async def test_get_all_queries_database(self, notification_service_with_mock_db):
        """get_all() should query database when available."""
        mock_db = notification_service_with_mock_db.db
        mock_db.notifications.find.return_value.sort.return_value.to_list = AsyncMock(
            return_value=[
                {
                    "id": "notif_001",
                    "parent_id": "parent123",
                    "title": "Test Notification",
                    "message": "Test message",
                    "type": "info",
                    "is_read": False,
                    "created_at": "2024-01-01T00:00:00Z"
                }
            ]
        )

        notifications = await notification_service_with_mock_db.get_all()
        assert len(notifications) == 1
        assert notifications[0].id == "notif_001"
        mock_db.notifications.find.assert_called_once()

    @pytest.mark.asyncio
    async def test_get_by_id_queries_database(self, notification_service_with_mock_db):
        """get_by_id() should query database when available."""
        mock_db = notification_service_with_mock_db.db
        mock_db.notifications.find_one = AsyncMock(
            return_value={
                "id": "notif_001",
                "parent_id": "parent123",
                "title": "Test Notification",
                "message": "Test message",
                "type": "info",
                "is_read": False,
                "created_at": "2024-01-01T00:00:00Z"
            }
        )

        notification = await notification_service_with_mock_db.get_by_id("notif_001")
        assert notification is not None
        assert notification.id == "notif_001"
        mock_db.notifications.find_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_create_inserts_into_database(self, notification_service_with_mock_db):
        """create() should insert into database."""
        mock_db = notification_service_with_mock_db.db
        mock_db.notifications.insert_one = AsyncMock()

        data = {
            "parent_id": "parent123",
            "title": "New Notification",
            "message": "New message",
            "type": "info"
        }

        notification = await notification_service_with_mock_db.create(data)
        assert notification is not None
        assert notification.title == "New Notification"
        mock_db.notifications.insert_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_update_updates_database(self, notification_service_with_mock_db):
        """update() should update database record."""
        mock_db = notification_service_with_mock_db.db
        mock_db.notifications.find_one_and_update = AsyncMock(
            return_value={
                "id": "notif_001",
                "parent_id": "parent123",
                "title": "Updated Notification",
                "message": "Test message",
                "type": "info",
                "is_read": False,
                "created_at": "2024-01-01T00:00:00Z"
            }
        )

        notification = await notification_service_with_mock_db.update("notif_001", {"title": "Updated"})
        assert notification is not None
        assert notification.title == "Updated Notification"
        mock_db.notifications.find_one_and_update.assert_called_once()

    @pytest.mark.asyncio
    async def test_delete_soft_deletes_in_database(self, notification_service_with_mock_db):
        """delete() should soft delete in database."""
        mock_db = notification_service_with_mock_db.db
        mock_db.notifications.find_one_and_update = AsyncMock(return_value={"id": "notif_001"})

        result = await notification_service_with_mock_db.delete("notif_001")
        assert result is True
        call_args = mock_db.notifications.find_one_and_update.call_args
        assert call_args[0][1]["$set"]["is_active"] is False

    @pytest.mark.asyncio
    async def test_mark_as_read_updates_database(self, notification_service_with_mock_db):
        """mark_as_read() should update notification to read."""
        mock_db = notification_service_with_mock_db.db
        mock_db.notifications.find_one_and_update = AsyncMock(
            return_value={
                "id": "notif_001",
                "parent_id": "parent123",
                "title": "Test Notification",
                "message": "Test message",
                "type": "info",
                "is_read": True,
                "created_at": "2024-01-01T00:00:00Z"
            }
        )

        notification = await notification_service_with_mock_db.mark_as_read("notif_001")
        assert notification is not None
        assert notification.is_read is True
        mock_db.notifications.find_one_and_update.assert_called_once()

    @pytest.mark.asyncio
    async def test_send_notification_inserts_into_database(self, notification_service_with_mock_db):
        """send_notification() should insert into database."""
        mock_db = notification_service_with_mock_db.db
        mock_db.notifications.insert_one = AsyncMock()

        result = await notification_service_with_mock_db.send_notification(
            parent_id="parent123",
            title="Test",
            message="Test message",
            notification_type="info"
        )

        assert result is not None
        mock_db.notifications.insert_one.assert_called_once()
