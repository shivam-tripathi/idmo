"""Unit tests for SkillInjectorService."""
import pytest
from unittest.mock import AsyncMock, MagicMock
from app.services.skill_injector_service import SkillInjectorService


@pytest.fixture
def skill_injector_service_no_db():
    """Create a SkillInjectorService without database."""
    return SkillInjectorService(db=None)


@pytest.fixture
def skill_injector_service_with_mock_db():
    """Create a SkillInjectorService with mocked database."""
    mock_db = MagicMock()
    service = SkillInjectorService(db=mock_db)
    return service


class TestSkillInjectorServiceWithoutDB:
    """Test SkillInjectorService behavior when DB is None."""

    @pytest.mark.asyncio
    async def test_get_all_returns_empty_list(self, skill_injector_service_no_db):
        """get_all() should return empty list when DB is None."""
        skills = await skill_injector_service_no_db.get_all()
        assert len(skills) == 0

    @pytest.mark.asyncio
    async def test_get_by_id_returns_none(self, skill_injector_service_no_db):
        """get_by_id() should return None when DB is None."""
        skill = await skill_injector_service_no_db.get_by_id("skill123")
        assert skill is None

    @pytest.mark.asyncio
    async def test_create_returns_none(self, skill_injector_service_no_db):
        """create() should return None when DB is None."""
        data = {"name": "Test Skill", "description": "Test"}
        skill = await skill_injector_service_no_db.create(data)
        assert skill is None

    @pytest.mark.asyncio
    async def test_update_returns_none(self, skill_injector_service_no_db):
        """update() should return None when DB is None."""
        skill = await skill_injector_service_no_db.update("skill123", {"name": "Updated"})
        assert skill is None

    @pytest.mark.asyncio
    async def test_delete_returns_false(self, skill_injector_service_no_db):
        """delete() should return False when DB is None."""
        result = await skill_injector_service_no_db.delete("skill123")
        assert result is False


class TestSkillInjectorServiceWithMockDB:
    """Test SkillInjectorService database operations."""

    @pytest.mark.asyncio
    async def test_get_all_queries_database(self, skill_injector_service_with_mock_db):
        """get_all() should query database when available."""
        mock_db = skill_injector_service_with_mock_db.db
        mock_db.skills.find.return_value.sort.return_value.to_list = AsyncMock(
            return_value=[
                {
                    "id": "skill_001",
                    "name": "Test Skill",
                    "description": "Test",
                    "is_active": True,
                    "created_at": "2024-01-01T00:00:00Z"
                }
            ]
        )

        skills = await skill_injector_service_with_mock_db.get_all()
        assert len(skills) == 1
        assert skills[0].id == "skill_001"
        mock_db.skills.find.assert_called_once()

    @pytest.mark.asyncio
    async def test_get_by_id_queries_database(self, skill_injector_service_with_mock_db):
        """get_by_id() should query database when available."""
        mock_db = skill_injector_service_with_mock_db.db
        mock_db.skills.find_one = AsyncMock(
            return_value={
                "id": "skill_001",
                "name": "Test Skill",
                "description": "Test",
                "is_active": True,
                "created_at": "2024-01-01T00:00:00Z"
            }
        )

        skill = await skill_injector_service_with_mock_db.get_by_id("skill_001")
        assert skill is not None
        assert skill.id == "skill_001"
        mock_db.skills.find_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_create_inserts_into_database(self, skill_injector_service_with_mock_db):
        """create() should insert into database."""
        mock_db = skill_injector_service_with_mock_db.db
        mock_db.skills.insert_one = AsyncMock()

        data = {"name": "New Skill", "description": "New"}

        skill = await skill_injector_service_with_mock_db.create(data)
        assert skill is not None
        assert skill.name == "New Skill"
        mock_db.skills.insert_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_update_updates_database(self, skill_injector_service_with_mock_db):
        """update() should update database record."""
        mock_db = skill_injector_service_with_mock_db.db
        mock_db.skills.find_one_and_update = AsyncMock(
            return_value={
                "id": "skill_001",
                "name": "Updated Skill",
                "description": "Test",
                "is_active": True,
                "created_at": "2024-01-01T00:00:00Z"
            }
        )

        skill = await skill_injector_service_with_mock_db.update("skill_001", {"name": "Updated"})
        assert skill is not None
        assert skill.name == "Updated Skill"
        mock_db.skills.find_one_and_update.assert_called_once()

    @pytest.mark.asyncio
    async def test_delete_soft_deletes_in_database(self, skill_injector_service_with_mock_db):
        """delete() should soft delete in database."""
        mock_db = skill_injector_service_with_mock_db.db
        mock_db.skills.find_one_and_update = AsyncMock(return_value={"id": "skill_001"})

        result = await skill_injector_service_with_mock_db.delete("skill_001")
        assert result is True
        call_args = mock_db.skills.find_one_and_update.call_args
        assert call_args[0][1]["$set"]["is_active"] is False
