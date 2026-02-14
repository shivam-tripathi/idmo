from typing import List, Optional
from datetime import datetime
from motor.motor_asyncio import AsyncIOMotorDatabase
from app.schemas.character import Character
from app.logger import get_logger
import uuid

logger = get_logger(__name__)


class CharacterService:
    def __init__(self, db: Optional[AsyncIOMotorDatabase] = None):
        self.db = db
        self._fallback_characters: List[Character] = []

    async def get_all(self) -> List[Character]:
        """Get all active characters."""
        if self.db is None:
            return self._fallback_characters

        try:
            docs = await self.db.characters.find({"is_active": True}).sort("created_at", -1).to_list(None)
            return [Character(**doc) for doc in docs]
        except Exception as e:
            logger.error(f"Error fetching characters from database: {e}")
            return self._fallback_characters

    async def get_by_id(self, char_id: str) -> Optional[Character]:
        """Get a character by ID."""
        if self.db is None:
            return None

        try:
            doc = await self.db.characters.find_one({"id": char_id, "is_active": True})
            if doc:
                return Character(**doc)
            return None
        except Exception as e:
            logger.error(f"Error fetching character {char_id} from database: {e}")
            return None

    async def create(self, character_data: dict) -> Character:
        """Create a new character."""
        new_char_data = {
            **character_data,
            "id": str(uuid.uuid4()),
            "is_active": True,
            "created_at": datetime.utcnow(),
            "updated_at": datetime.utcnow()
        }
        new_char = Character(**new_char_data)

        if self.db is None:
            return new_char

        try:
            await self.db.characters.insert_one(new_char.model_dump(mode='json'))
            return new_char
        except Exception as e:
            logger.error(f"Error creating character in database: {e}")
            return new_char

    async def update(self, char_id: str, update_data: dict) -> Optional[Character]:
        """Update an existing character."""
        if self.db is None:
            return None

        try:
            update_data["updated_at"] = datetime.utcnow()
            result = await self.db.characters.find_one_and_update(
                {"id": char_id, "is_active": True},
                {"$set": update_data},
                return_document=True
            )
            if result:
                return Character(**result)
            return None
        except Exception as e:
            logger.error(f"Error updating character {char_id} in database: {e}")
            return None

    async def delete(self, char_id: str) -> bool:
        """Soft delete a character (mark as inactive)."""
        if self.db is None:
            return False

        try:
            result = await self.db.characters.find_one_and_update(
                {"id": char_id},
                {"$set": {
                    "is_active": False,
                    "deleted_at": datetime.utcnow(),
                    "updated_at": datetime.utcnow()
                }},
                return_document=True
            )
            return result is not None
        except Exception as e:
            logger.error(f"Error deleting character {char_id} from database: {e}")
            return False

    async def ensure_seed_data(self) -> None:
        """No-op. Character data should be managed via DB/admin tooling."""
        logger.info("Automatic character seeding is disabled")


# Singleton instance
character_service = CharacterService()
