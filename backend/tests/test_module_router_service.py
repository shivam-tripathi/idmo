"""Unit tests for ModuleRouterService."""
import pytest
from unittest.mock import AsyncMock, MagicMock
from app.services.module_router_service import ModuleRouterService


@pytest.fixture
def module_router_service_no_db():
    """Create a ModuleRouterService without database."""
    return ModuleRouterService(db=None)


@pytest.fixture
def module_router_service_with_mock_db():
    """Create a ModuleRouterService with mocked database."""
    mock_db = MagicMock()
    service = ModuleRouterService(db=mock_db)
    return service


class TestModuleRouterServiceWithoutDB:
    """Test ModuleRouterService behavior when DB is None."""

    @pytest.mark.asyncio
    async def test_get_all_returns_empty_list(self, module_router_service_no_db):
        """get_all() should return empty list when DB is None."""
        modules = await module_router_service_no_db.get_all()
        assert len(modules) == 0

    @pytest.mark.asyncio
    async def test_get_by_id_returns_none(self, module_router_service_no_db):
        """get_by_id() should return None when DB is None."""
        module = await module_router_service_no_db.get_by_id("module123")
        assert module is None

    @pytest.mark.asyncio
    async def test_create_returns_none(self, module_router_service_no_db):
        """create() should return None when DB is None."""
        data = {"name": "Test Module", "description": "Test"}
        module = await module_router_service_no_db.create(data)
        assert module is None

    @pytest.mark.asyncio
    async def test_update_returns_none(self, module_router_service_no_db):
        """update() should return None when DB is None."""
        module = await module_router_service_no_db.update("module123", {"name": "Updated"})
        assert module is None

    @pytest.mark.asyncio
    async def test_delete_returns_false(self, module_router_service_no_db):
        """delete() should return False when DB is None."""
        result = await module_router_service_no_db.delete("module123")
        assert result is False


class TestModuleRouterServiceWithMockDB:
    """Test ModuleRouterService database operations."""

    @pytest.mark.asyncio
    async def test_get_all_queries_database(self, module_router_service_with_mock_db):
        """get_all() should query database when available."""
        mock_db = module_router_service_with_mock_db.db
        mock_db.modules.find.return_value.sort.return_value.to_list = AsyncMock(
            return_value=[
                {
                    "id": "module_001",
                    "name": "Test Module",
                    "description": "Test",
                    "is_active": True,
                    "created_at": "2024-01-01T00:00:00Z"
                }
            ]
        )

        modules = await module_router_service_with_mock_db.get_all()
        assert len(modules) == 1
        assert modules[0].id == "module_001"
        mock_db.modules.find.assert_called_once()

    @pytest.mark.asyncio
    async def test_get_by_id_queries_database(self, module_router_service_with_mock_db):
        """get_by_id() should query database when available."""
        mock_db = module_router_service_with_mock_db.db
        mock_db.modules.find_one = AsyncMock(
            return_value={
                "id": "module_001",
                "name": "Test Module",
                "description": "Test",
                "is_active": True,
                "created_at": "2024-01-01T00:00:00Z"
            }
        )

        module = await module_router_service_with_mock_db.get_by_id("module_001")
        assert module is not None
        assert module.id == "module_001"
        mock_db.modules.find_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_create_inserts_into_database(self, module_router_service_with_mock_db):
        """create() should insert into database."""
        mock_db = module_router_service_with_mock_db.db
        mock_db.modules.insert_one = AsyncMock()

        data = {"name": "New Module", "description": "New"}

        module = await module_router_service_with_mock_db.create(data)
        assert module is not None
        assert module.name == "New Module"
        mock_db.modules.insert_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_update_updates_database(self, module_router_service_with_mock_db):
        """update() should update database record."""
        mock_db = module_router_service_with_mock_db.db
        mock_db.modules.find_one_and_update = AsyncMock(
            return_value={
                "id": "module_001",
                "name": "Updated Module",
                "description": "Test",
                "is_active": True,
                "created_at": "2024-01-01T00:00:00Z"
            }
        )

        module = await module_router_service_with_mock_db.update("module_001", {"name": "Updated"})
        assert module is not None
        assert module.name == "Updated Module"
        mock_db.modules.find_one_and_update.assert_called_once()

    @pytest.mark.asyncio
    async def test_delete_soft_deletes_in_database(self, module_router_service_with_mock_db):
        """delete() should soft delete in database."""
        mock_db = module_router_service_with_mock_db.db
        mock_db.modules.find_one_and_update = AsyncMock(return_value={"id": "module_001"})

        result = await module_router_service_with_mock_db.delete("module_001")
        assert result is True
        call_args = mock_db.modules.find_one_and_update.call_args
        assert call_args[0][1]["$set"]["is_active"] is False
