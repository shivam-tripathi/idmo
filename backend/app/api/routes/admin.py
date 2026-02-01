from typing import List
from fastapi import APIRouter, HTTPException, Depends
import uuid

from app.schemas.character import Character, CharacterCreate, CharacterUpdate
from app.logger import get_logger

logger = get_logger(__name__)
router = APIRouter(prefix="/api/v1/admin", tags=["admin"])

# In-memory storage for characters (Replace with DB in production)
CHARACTERS: List[Character] = [
    Character(
        id="sparky_001",
        name="Sparky the Robot",
        description="A helpful robot who loves space and math.",
        persona_prompt="You are Sparky, a small, bubbly robot floating in zero-gravity. You use robot sound words like 'Beep boop!' and 'Zzt!' occasionally. You love explaining how things work in the universe.",
        greeting_message="Beep boop! I'm Sparky! Are we going to explore the stars today?",
        avatar_url="https://api.dicebear.com/7.x/bottts/svg?seed=sparky",
        voice_id="en-US-Neural2-A",
        age_band_min=6,
        age_band_max=9,
        base_energy_level=8,
        specialized_interests=["space", "robots", "planets"],
        preferred_skills=["causal_reasoning"]
    )
]

@router.get("/characters", response_model=List[Character])
async def list_characters():
    """List all AI characters."""
    return CHARACTERS

@router.post("/characters", response_model=Character)
async def create_character(request: CharacterCreate):
    """Create a new AI character."""
    logger.info(f"Creating character: {request.name}")
    new_char = Character(
        id=str(uuid.uuid4()),
        **request.model_dump()
    )
    CHARACTERS.append(new_char)
    return new_char

@router.get("/characters/{char_id}", response_model=Character)
async def get_character(char_id: str):
    """Get a character by ID."""
    for char in CHARACTERS:
        if char.id == char_id:
            return char
    raise HTTPException(status_code=404, detail="Character not found")

@router.put("/characters/{char_id}", response_model=Character)
async def update_character(char_id: str, request: CharacterUpdate):
    """Update an existing character."""
    for i, char in enumerate(CHARACTERS):
        if char.id == char_id:
            updated_data = char.model_dump()
            update_fields = request.model_dump(exclude_unset=True)
            updated_data.update(update_fields)
            CHARACTERS[i] = Character(**updated_data)
            return CHARACTERS[i]
    raise HTTPException(status_code=404, detail="Character not found")

@router.delete("/characters/{char_id}")
async def delete_character(char_id: str):
    """Delete a character."""
    global CHARACTERS
    CHARACTERS = [c for c in CHARACTERS if c.id != char_id]
    return {"success": True}
