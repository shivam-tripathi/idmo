from typing import List
from fastapi import APIRouter, HTTPException, Depends

from app.schemas.character import Character, CharacterCreate, CharacterUpdate
from app.services.character_service import character_service
from app.logger import get_logger

logger = get_logger(__name__)
router = APIRouter(prefix="/api/v1/admin", tags=["admin"])

@router.get("/characters", response_model=List[Character])
async def list_characters():
    """List all AI characters."""
    return await character_service.get_all()

@router.post("/characters", response_model=Character)
async def create_character(request: CharacterCreate):
    """Create a new AI character."""
    logger.info(f"Creating character: {request.name}")
    return await character_service.create(request.model_dump())

@router.get("/characters/{char_id}", response_model=Character)
async def get_character(char_id: str):
    """Get a character by ID."""
    char = await character_service.get_by_id(char_id)
    if char:
        return char
    raise HTTPException(status_code=404, detail="Character not found")

@router.put("/characters/{char_id}", response_model=Character)
async def update_character(char_id: str, request: CharacterUpdate):
    """Update an existing character."""
    char = await character_service.update(char_id, request.model_dump(exclude_unset=True))
    if char:
        return char
    raise HTTPException(status_code=404, detail="Character not found")

@router.delete("/characters/{char_id}")
async def delete_character(char_id: str):
    """Delete a character."""
    if await character_service.delete(char_id):
        return {"success": True}
    raise HTTPException(status_code=404, detail="Character not found")