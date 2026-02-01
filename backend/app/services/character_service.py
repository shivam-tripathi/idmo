from typing import List, Optional
from app.schemas.character import Character
import uuid

class CharacterService:
    def __init__(self):
        # Initial mock data
        self._characters: List[Character] = [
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
                preferred_skills=["causal_reasoning"]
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
                preferred_skills=["prediction"]
            )
        ]

    def get_all(self) -> List[Character]:
        return self._characters

    def get_by_id(self, char_id: str) -> Optional[Character]:
        for char in self._characters:
            if char.id == char_id:
                return char
        return None

    def create(self, character_data: dict) -> Character:
        new_char = Character(id=str(uuid.uuid4()), **character_data)
        self._characters.append(new_char)
        return new_char

    def update(self, char_id: str, update_data: dict) -> Optional[Character]:
        for i, char in enumerate(self._characters):
            if char.id == char_id:
                updated_dict = char.model_dump()
                updated_dict.update(update_data)
                self._characters[i] = Character(**updated_dict)
                return self._characters[i]
        return None

    def delete(self, char_id: str) -> bool:
        initial_len = len(self._characters)
        self._characters = [c for c in self._characters if c.id != char_id]
        return len(self._characters) < initial_len

# Singleton instance
character_service = CharacterService()
