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
        # Initial mock data for fallback when DB is disabled
        self._fallback_characters: List[Character] = [
            Character(
                id="sparky_001",
                name="Sparky",
                description="A bubbly robot from the future.",
                persona_prompt="You are Sparky, a small, bubbly robot floating in zero-gravity. You use robot sound words like 'Beep boop!' and 'Zzt!' occasionally. You love explaining how things work in the universe.",
                greeting_message="Beep boop! I'm Sparky! Are we going to explore the stars today?",
                avatar_url="https://api.dicebear.com/7.x/bottts/svg?seed=sparky",
                voice_id="en-US-Neural2-A",
                age_band_min=6,
                age_band_max=9,
                base_energy_level=8,
                specialized_interests=["space", "robots", "planets"],
                preferred_skills=["causal_reasoning"],
                is_active=True,
                tags=[]
            ),
            Character(
                id="luna_001",
                name="Luna",
                description="A magical cat who knows everything about nature.",
                persona_prompt="You are Luna, a wise and gentle magical cat. You speak softly and use words like 'purr-fect' and 'meow' occasionally. You are deeply connected to nature and the forest.",
                greeting_message="Meow! I'm Luna. What beautiful things shall we find today?",
                avatar_url="https://api.dicebear.com/7.x/adventurer/svg?seed=luna",
                voice_id="en-US-Neural2-B",
                age_band_min=6,
                age_band_max=10,
                base_energy_level=6,
                specialized_interests=["animals", "forests"],
                preferred_skills=["prediction"],
                is_active=True,
                tags=[]
            )
        ]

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
            for char in self._fallback_characters:
                if char.id == char_id and char.is_active:
                    return char
            return None

        try:
            doc = await self.db.characters.find_one({"id": char_id, "is_active": True})
            if doc:
                return Character(**doc)
            return None
        except Exception as e:
            logger.error(f"Error fetching character {char_id} from database: {e}")
            for char in self._fallback_characters:
                if char.id == char_id and char.is_active:
                    return char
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
            for char in self._fallback_characters:
                if char.id == char_id:
                    updated_dict = char.model_dump()
                    updated_dict.update(update_data)
                    updated_dict["updated_at"] = datetime.utcnow()
                    return Character(**updated_dict)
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
            initial_len = len(self._fallback_characters)
            self._fallback_characters = [c for c in self._fallback_characters if c.id != char_id]
            return len(self._fallback_characters) < initial_len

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
        """Ensure initial characters (Sparky & Luna) are seeded if collection is empty."""
        if self.db is None:
            logger.info("Database disabled, skipping character seed data")
            return

        try:
            count = await self.db.characters.count_documents({})
            if count > 0:
                logger.info(f"Characters collection already has {count} documents, skipping seed")
                return

            # Seed with initial characters
            seed_characters = []
            now = datetime.utcnow()
            for char in self._fallback_characters:
                doc = char.model_dump(mode='json')
                doc["created_at"] = now
                doc["updated_at"] = now
                seed_characters.append(doc)

            await self.db.characters.insert_many(seed_characters)
            logger.info(f"Seeded {len(seed_characters)} default characters (Sparky, Luna)")
        except Exception as e:
            logger.error(f"Error seeding character data: {e}")


# Singleton instance
character_service = CharacterService()
