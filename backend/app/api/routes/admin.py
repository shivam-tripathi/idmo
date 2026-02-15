from typing import List
from fastapi import APIRouter, HTTPException, Depends

from app.schemas.character import Character, CharacterCreate, CharacterUpdate
from app.schemas import SuccessResponse
from app.services.character_service import character_service
from app.api.deps import require_admin, get_current_parent
from app.logger import get_logger

logger = get_logger(__name__)
router = APIRouter(prefix="/api/v1/admin", tags=["admin"])

@router.get("/characters", response_model=List[Character])
async def list_characters(parent: dict = Depends(get_current_parent)):
    """List all AI characters (authenticated parents only)."""
    return await character_service.get_all()

@router.post("/characters", response_model=Character)
async def create_character(
    request: CharacterCreate,
    admin: dict = Depends(require_admin),
):
    """Create a new AI character (admin only)."""
    logger.info(f"Creating character: {request.name}")
    return await character_service.create(request.model_dump())

@router.get("/characters/{char_id}", response_model=Character)
async def get_character(char_id: str, parent: dict = Depends(get_current_parent)):
    """Get a character by ID (authenticated parents only)."""
    char = await character_service.get_by_id(char_id)
    if char:
        return char
    raise HTTPException(status_code=404, detail="Character not found")

@router.put("/characters/{char_id}", response_model=Character)
async def update_character(
    char_id: str,
    request: CharacterUpdate,
    admin: dict = Depends(require_admin),
):
    """Update an existing character (admin only)."""
    char = await character_service.update(char_id, request.model_dump(exclude_unset=True))
    if char:
        return char
    raise HTTPException(status_code=404, detail="Character not found")

@router.delete("/characters/{char_id}", response_model=SuccessResponse)
async def delete_character(
    char_id: str,
    admin: dict = Depends(require_admin),
) -> SuccessResponse:
    """Delete a character (admin only)."""
    if await character_service.delete(char_id):
        return SuccessResponse()
    raise HTTPException(status_code=404, detail="Character not found")
