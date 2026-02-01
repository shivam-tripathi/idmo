"""Child profile API routes."""

from typing import List
from fastapi import APIRouter, HTTPException, Query
from pydantic import BaseModel, Field
from datetime import datetime

from app.schemas import ChildProfile, SkillLedgerEntry
from app.logger import get_logger

logger = get_logger(__name__)

router = APIRouter(prefix="/api/v1/profile", tags=["profile"])


# Request/Response Models
class CreateProfileRequest(BaseModel):
    """Request to create child profile."""
    child_id: str
    age: int = Field(..., ge=6, le=10)
    interests: List[str] = Field(default_factory=list)


class UpdateInterestsRequest(BaseModel):
    """Update child interests."""
    child_id: str
    interests: List[str]


class SkillLedgerResponse(BaseModel):
    """Skill ledger response."""
    child_id: str
    skill_ledger: dict
    total_skills: int
    average_level: float


@router.post("/create", response_model=ChildProfile)
async def create_profile(request: CreateProfileRequest) -> ChildProfile:
    """Create a new child profile."""
    logger.info(f"Creating new profile for child_id: {request.child_id}")
    # TODO: Check if profile already exists
    # TODO: Store in database
    
    profile = ChildProfile(
        child_id=request.child_id,
        age=request.age,
        interests=request.interests,
        skill_ledger={},
        relationships={},
        active_skills=[],
        energy_history=[],
    )
    
    return profile


@router.get("/{child_id}", response_model=ChildProfile)
async def get_profile(child_id: str) -> ChildProfile:
    """Get child profile by ID."""
    logger.debug(f"Getting profile for child_id: {child_id}")
    # TODO: Load from database
    raise HTTPException(status_code=404, detail="Profile not found")


@router.put("/{child_id}/interests")
async def update_interests(child_id: str, request: UpdateInterestsRequest) -> dict:
    """Update child's interests."""
    logger.info(f"Updating interests for child_id: {child_id}")
    # TODO: Load profile, update, save
    return {
        "success": True,
        "child_id": child_id,
        "interests": request.interests
    }


@router.get("/{child_id}/skills", response_model=SkillLedgerResponse)
async def get_skill_ledger(child_id: str) -> SkillLedgerResponse:
    """Get child's skill ledger."""
    # TODO: Load from database
    return SkillLedgerResponse(
        child_id=child_id,
        skill_ledger={},
        total_skills=0,
        average_level=0.0
    )


@router.post("/{child_id}/skills/{skill_id}")
async def update_skill(
    child_id: str,
    skill_id: str,
    level: int = Query(..., ge=1, le=10),
    evidence: str = Query(default="")
) -> dict:
    """Manually update a skill level (for testing/admin)."""
    # TODO: Load profile, update skill ledger, save
    return {
        "success": True,
        "child_id": child_id,
        "skill_id": skill_id,
        "new_level": level
    }


@router.delete("/{child_id}")
async def delete_profile(child_id: str) -> dict:
    """Delete child profile and all associated data."""
    # TODO: Implement with proper data deletion (COPPA compliance)
    return {
        "success": True,
        "message": f"Profile {child_id} deleted"
    }
