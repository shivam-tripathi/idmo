"""Unit tests for CharacterService."""
import pytest
from datetime import datetime
from unittest.mock import AsyncMock, MagicMock
from app.services.character_service import CharacterService
from app.schemas.character import Character


@pytest.fixture
def character_service_no_db():
    """Create a CharacterService without database."""
    return CharacterService(db=None)


@pytest.fixture
def character_service_with_mock_db():
    """Create a CharacterService with mocked database."""
    mock_db = MagicMock()
    service = CharacterService(db=mock_db)
    return service


class TestCharacterServiceWithoutDB:
    """Test CharacterService behavior when DB is None."""

    @pytest.mark.asyncio
    async def test_get_all_returns_empty_list(self, character_service_no_db):
        """get_all() should return empty list when DB is None."""
        characters = await character_service_no_db.get_all()
        assert len(characters) == 0

    @pytest.mark.asyncio
    async def test_get_by_id_returns_none_for_nonexistent(self, character_service_no_db):
        """get_by_id() should return None when DB is None."""
        char = await character_service_no_db.get_by_id("nonexistent_id")
        assert char is None

    @pytest.mark.asyncio
    async def test_create_returns_new_character(self, character_service_no_db):
        """create() should return new character with UUID."""
        data = {
            "name": "TestBot",
            "description": "A test character",
            "persona_prompt": "You are a test bot",
            "greeting_message": "Hello!",
        }
        char = await character_service_no_db.create(data)
        assert char is not None
        assert char.name == "TestBot"
        assert char.is_active is True
        # Should have generated an ID
        assert char.id is not None and len(char.id) > 0
        # Should have timestamps
        assert char.created_at is not None
        assert char.updated_at is not None

    @pytest.mark.asyncio
    async def test_update_returns_none_for_nonexistent(self, character_service_no_db):
        """update() should return None when DB is None."""
        char = await character_service_no_db.update("nonexistent", {"name": "Test"})
        assert char is None

    @pytest.mark.asyncio
    async def test_delete_returns_false_for_nonexistent(self, character_service_no_db):
        """delete() should return False when DB is None."""
        result = await character_service_no_db.delete("nonexistent")
        assert result is False

    @pytest.mark.asyncio
    async def test_ensure_seed_data_does_nothing_without_db(self, character_service_no_db):
        """ensure_seed_data() should be a no-op when DB is None."""
        # Should not raise an error
        await character_service_no_db.ensure_seed_data()


class TestCharacterServiceWithMockDB:
    """Test CharacterService database operations."""

    @pytest.mark.asyncio
    async def test_get_all_queries_database(self, character_service_with_mock_db):
        """get_all() should query database when available."""
        mock_db = character_service_with_mock_db.db
        # Setup mock to return characters
        mock_db.characters.find.return_value.sort.return_value.to_list = AsyncMock(
            return_value=[
                {
                    "id": "test_001",
                    "name": "TestChar",
                    "description": "Test",
                    "persona_prompt": "Test prompt",
                    "greeting_message": "Hello",
                    "is_active": True,
                    "tags": [],
                    "specialized_interests": [],
                    "preferred_skills": [],
                }
            ]
        )

        characters = await character_service_with_mock_db.get_all()
        assert len(characters) == 1
        assert characters[0].id == "test_001"
        # Verify find was called with is_active filter
        mock_db.characters.find.assert_called_once_with({"is_active": True})

    @pytest.mark.asyncio
    async def test_get_all_returns_empty_on_error(self, character_service_with_mock_db):
        """get_all() should return empty list if database raises error."""
        mock_db = character_service_with_mock_db.db
        mock_db.characters.find.side_effect = Exception("Database error")

        characters = await character_service_with_mock_db.get_all()
        assert len(characters) == 0

    @pytest.mark.asyncio
    async def test_get_by_id_queries_database(self, character_service_with_mock_db):
        """get_by_id() should query database when available."""
        mock_db = character_service_with_mock_db.db
        mock_db.characters.find_one = AsyncMock(
            return_value={
                "id": "test_001",
                "name": "TestChar",
                "description": "Test",
                "persona_prompt": "Test prompt",
                "greeting_message": "Hello",
                "is_active": True,
                "tags": [],
                "specialized_interests": [],
                "preferred_skills": [],
            }
        )

        char = await character_service_with_mock_db.get_by_id("test_001")
        assert char is not None
        assert char.name == "TestChar"
        # Verify find_one was called with id and active filter
        mock_db.characters.find_one.assert_called_once_with(
            {"id": "test_001", "is_active": True}
        )

    @pytest.mark.asyncio
    async def test_create_inserts_into_database(self, character_service_with_mock_db):
        """create() should insert into database."""
        mock_db = character_service_with_mock_db.db
        mock_db.characters.insert_one = AsyncMock()

        data = {
            "name": "NewChar",
            "description": "New character",
            "persona_prompt": "New prompt",
            "greeting_message": "Hi",
        }

        char = await character_service_with_mock_db.create(data)
        assert char is not None
        assert char.name == "NewChar"
        # Verify insert was called
        mock_db.characters.insert_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_update_updates_database(self, character_service_with_mock_db):
        """update() should update database record."""
        mock_db = character_service_with_mock_db.db
        mock_db.characters.find_one_and_update = AsyncMock(
            return_value={
                "id": "test_001",
                "name": "UpdatedChar",
                "description": "Test",
                "persona_prompt": "Test prompt",
                "greeting_message": "Hello",
                "is_active": True,
                "tags": [],
                "specialized_interests": [],
                "preferred_skills": [],
            }
        )

        char = await character_service_with_mock_db.update("test_001", {"name": "UpdatedChar"})
        assert char is not None
        assert char.name == "UpdatedChar"
        # Verify update was called with is_active filter
        mock_db.characters.find_one_and_update.assert_called_once()

    @pytest.mark.asyncio
    async def test_delete_soft_deletes_in_database(self, character_service_with_mock_db):
        """delete() should soft delete in database (set is_active=False)."""
        mock_db = character_service_with_mock_db.db
        mock_db.characters.find_one_and_update = AsyncMock(return_value={"id": "test_001"})

        result = await character_service_with_mock_db.delete("test_001")
        assert result is True
        # Verify update was called with soft delete logic
        call_args = mock_db.characters.find_one_and_update.call_args
        assert call_args[0][1]["$set"]["is_active"] is False
        assert "deleted_at" in call_args[0][1]["$set"]

    @pytest.mark.asyncio
    async def test_ensure_seed_data_does_nothing_with_db(self, character_service_with_mock_db):
        """ensure_seed_data() should be a no-op."""
        mock_db = character_service_with_mock_db.db
        mock_db.characters.count_documents = AsyncMock()
        mock_db.characters.insert_many = AsyncMock()

        await character_service_with_mock_db.ensure_seed_data()

        mock_db.characters.count_documents.assert_not_called()
        mock_db.characters.insert_many.assert_not_called()
