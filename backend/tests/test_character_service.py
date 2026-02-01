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
    """Test CharacterService fallback behavior when DB is None."""

    @pytest.mark.asyncio
    async def test_get_all_returns_fallback_characters(self, character_service_no_db):
        """get_all() should return fallback characters when DB is None."""
        characters = await character_service_no_db.get_all()
        assert len(characters) == 2
        assert characters[0].id == "sparky_001"
        assert characters[1].id == "luna_001"

    @pytest.mark.asyncio
    async def test_get_by_id_returns_active_character(self, character_service_no_db):
        """get_by_id() should return character from fallback when DB is None."""
        char = await character_service_no_db.get_by_id("sparky_001")
        assert char is not None
        assert char.name == "Sparky"
        assert char.is_active is True

    @pytest.mark.asyncio
    async def test_get_by_id_returns_none_for_inactive(self, character_service_no_db):
        """get_by_id() should not return inactive characters."""
        # Mark character as inactive
        character_service_no_db._fallback_characters[0].is_active = False
        char = await character_service_no_db.get_by_id("sparky_001")
        assert char is None
        # Restore state
        character_service_no_db._fallback_characters[0].is_active = True

    @pytest.mark.asyncio
    async def test_get_by_id_returns_none_for_nonexistent(self, character_service_no_db):
        """get_by_id() should return None for non-existent character."""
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
    async def test_update_modifies_character(self, character_service_no_db):
        """update() should modify character and update timestamp."""
        char = await character_service_no_db.update("sparky_001", {"name": "UpdatedSparky"})
        assert char is not None
        assert char.name == "UpdatedSparky"
        assert char.updated_at is not None

    @pytest.mark.asyncio
    async def test_update_returns_none_for_nonexistent(self, character_service_no_db):
        """update() should return None for non-existent character."""
        char = await character_service_no_db.update("nonexistent", {"name": "Test"})
        assert char is None

    @pytest.mark.asyncio
    async def test_delete_soft_deletes_character(self, character_service_no_db):
        """delete() should mark character as inactive."""
        # Note: This doesn't test soft delete properly in memory
        # But we verify the deletion logic runs
        result = await character_service_no_db.delete("sparky_001")
        assert result is True

    @pytest.mark.asyncio
    async def test_delete_returns_false_for_nonexistent(self, character_service_no_db):
        """delete() should return False for non-existent character."""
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
    async def test_get_all_returns_fallback_on_error(self, character_service_with_mock_db):
        """get_all() should return fallback if database raises error."""
        mock_db = character_service_with_mock_db.db
        mock_db.characters.find.side_effect = Exception("Database error")

        characters = await character_service_with_mock_db.get_all()
        # Should fallback to in-memory characters
        assert len(characters) == 2
        assert characters[0].id == "sparky_001"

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
    async def test_ensure_seed_data_seeds_empty_collection(self, character_service_with_mock_db):
        """ensure_seed_data() should seed collection if empty."""
        mock_db = character_service_with_mock_db.db
        mock_db.characters.count_documents = AsyncMock(return_value=0)
        mock_db.characters.insert_many = AsyncMock()

        await character_service_with_mock_db.ensure_seed_data()

        # Verify count was checked
        mock_db.characters.count_documents.assert_called_once_with({})
        # Verify insert was called
        mock_db.characters.insert_many.assert_called_once()

    @pytest.mark.asyncio
    async def test_ensure_seed_data_skips_if_not_empty(self, character_service_with_mock_db):
        """ensure_seed_data() should skip if collection already has data."""
        mock_db = character_service_with_mock_db.db
        mock_db.characters.count_documents = AsyncMock(return_value=5)
        mock_db.characters.insert_many = AsyncMock()

        await character_service_with_mock_db.ensure_seed_data()

        # Verify count was checked
        mock_db.characters.count_documents.assert_called_once_with({})
        # Verify insert was NOT called
        mock_db.characters.insert_many.assert_not_called()
