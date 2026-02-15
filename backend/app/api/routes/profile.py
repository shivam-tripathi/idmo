"""Child profile API routes."""

from typing import List
from fastapi import APIRouter, HTTPException, Query, Depends
from pydantic import BaseModel, Field
from datetime import datetime

from app.schemas import ChildProfile, SkillLedgerEntry, ChildDocument, MessageResponse
from app.services.persistence_service import PersistenceService
from app.api.deps import get_current_parent, verify_child_ownership
from app.services.dependencies import get_persistence_service
from app.utils.mongo_docs import clean_mongo_doc
from app.logger import get_logger

logger = get_logger(__name__)

router = APIRouter(prefix="/api/v1/profile", tags=["profile"])


# Request/Response Models
class CreateProfileRequest(BaseModel):
    """Request to create child profile."""
    child_id: str
    name: str = "Explorer"
    age: int = Field(..., ge=4, le=14)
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


class UpdateInterestsResponse(MessageResponse):
    child_id: str
    interests: List[str]


class UpdateSkillResponse(MessageResponse):
    child_id: str
    skill_id: str
    new_level: int


class MemoryPolicyRequest(BaseModel):
    """Update memory policy for a child."""
    memory_opt_in: bool | None = None
    retention_days: int | None = Field(default=None, ge=1, le=365)
    pii_redaction_version: int | None = Field(default=None, ge=1)


class MemoryPolicyResponse(BaseModel):
    child_id: str
    memory_opt_in: bool
    retention_days: int
    pii_redaction_version: int


@router.post("/create", response_model=ChildProfile)
async def create_profile(
    request: CreateProfileRequest,
    parent: dict = Depends(get_current_parent),
    persistence: PersistenceService = Depends(get_persistence_service),
) -> ChildProfile:
    """Create a new child profile."""
    logger.info(f"Creating new profile for child_id: {request.child_id}")

    existing = await persistence.get_child(request.child_id)
    if existing:
        raise HTTPException(status_code=409, detail="Profile already exists")

    # Atomic check and update using $addToSet on parent first.
    # If this fails (e.g. parent inactive), we never create the child.
    # If it succeeds, we have a 'reservation' for this child_id.
    parent_update = await persistence.db.parents.update_one(
        {"parent_id": parent["parent_id"], "is_active": True},
        {"$addToSet": {"child_ids": request.child_id}, "$set": {"updated_at": datetime.utcnow()}}
    )
    
    if parent_update.matched_count == 0:
        raise HTTPException(status_code=404, detail="Parent account not found or inactive")

    try:
        # Now create/update the child profile idempotently
        await persistence.ensure_child(request.child_id)
        await persistence.update_child(request.child_id, {
            "parent_id": parent["parent_id"],
            "name": request.name,
            "age": request.age,
            "interest_graph": {
                "core_obsessions": request.interests,
                "current_hooks": [],
                "entry_points": [],
            }
        })
    except Exception:
        # Rollback: Remove the ID from parent's list and delete partial child doc
        logger.exception(f"Failed to create child profile for {request.child_id}, rolling back.")
        await persistence.db.parents.update_one(
            {"parent_id": parent["parent_id"]},
            {"$pull": {"child_ids": request.child_id}}
        )
        # Attempt to delete the partially created child document (safety: only if it belongs to this parent)
        await persistence.db.children.delete_one({
            "child_id": request.child_id, 
            "parent_id": parent["parent_id"]
        })
        raise HTTPException(status_code=500, detail="Internal server error")

    profile = ChildProfile(
        child_id=request.child_id,
        name=request.name,
        age=request.age,
        interests=request.interests,
        skill_ledger={},
        relationships={},
        active_skills=[],
        energy_history=[],
    )

    return profile


@router.get("/{child_id}", response_model=ChildDocument)
async def get_profile(
    child_id: str,
    parent: dict = Depends(get_current_parent),
    persistence: PersistenceService = Depends(get_persistence_service),
) -> ChildDocument:
    """Get child profile by ID."""
    verify_child_ownership(parent, child_id)

    logger.debug(f"Getting profile for child_id: {child_id}")
    doc = await persistence.get_child(child_id)
    if not doc:
        raise HTTPException(status_code=404, detail="Profile not found")
    return ChildDocument(**clean_mongo_doc(doc))


@router.put("/{child_id}/interests", response_model=UpdateInterestsResponse)
async def update_interests(
    child_id: str,
    request: UpdateInterestsRequest,
    parent: dict = Depends(get_current_parent),
    persistence: PersistenceService = Depends(get_persistence_service),
) -> UpdateInterestsResponse:
    """Update child's interests."""
    verify_child_ownership(parent, child_id)

    logger.info(f"Updating interests for child_id: {child_id}")
    updated = await persistence.update_child(child_id, {
        "interest_graph.core_obsessions": request.interests
    })
    if not updated:
        raise HTTPException(status_code=404, detail="Profile not found")
    return UpdateInterestsResponse(
        message=f"Interests updated for {child_id}",
        child_id=child_id,
        interests=request.interests,
    )


@router.get("/{child_id}/skills", response_model=SkillLedgerResponse)
async def get_skill_ledger(
    child_id: str,
    parent: dict = Depends(get_current_parent),
    persistence: PersistenceService = Depends(get_persistence_service),
) -> SkillLedgerResponse:
    """Get child's skill ledger."""
    verify_child_ownership(parent, child_id)

    doc = await persistence.get_child(child_id)
    if not doc:
        raise HTTPException(status_code=404, detail="Profile not found")
    skill_ledger = doc.get("skill_ledger", {})
    return SkillLedgerResponse(
        child_id=child_id,
        skill_ledger=skill_ledger,
        total_skills=len(skill_ledger.get("active_skills", [])),
        average_level=0.0
    )


@router.post("/{child_id}/skills/{skill_id}", response_model=UpdateSkillResponse)
async def update_skill(
    child_id: str,
    skill_id: str,
    level: int = Query(..., ge=1, le=10),
    evidence: str = Query(default=""),
    parent: dict = Depends(get_current_parent),
    persistence: PersistenceService = Depends(get_persistence_service),
) -> UpdateSkillResponse:
    """Manually update a skill level (for testing/admin)."""
    verify_child_ownership(parent, child_id)
    confidence = max(0.0, min(1.0, level / 10.0))
    await persistence.record_skill_attempt(
        child_id=child_id,
        skill_id=skill_id,
        confidence=confidence,
        evidence=evidence,
    )
    return UpdateSkillResponse(
        message=f"Updated {skill_id} for {child_id} to level {level}",
        child_id=child_id,
        skill_id=skill_id,
        new_level=level,
    )


@router.get("/{child_id}/memory", response_model=MemoryPolicyResponse)
async def get_memory_policy(
    child_id: str,
    parent: dict = Depends(get_current_parent),
    persistence: PersistenceService = Depends(get_persistence_service),
) -> MemoryPolicyResponse:
    """Get memory policy for a child."""
    verify_child_ownership(parent, child_id)

    doc = await persistence.get_child(child_id)
    if not doc:
        raise HTTPException(status_code=404, detail="Profile not found")
    return MemoryPolicyResponse(
        child_id=child_id,
        memory_opt_in=bool(doc.get("memory_opt_in", False)),
        retention_days=int(doc.get("retention_days", 7)),
        pii_redaction_version=int(doc.get("pii_redaction_version", 1)),
    )


@router.put("/{child_id}/memory", response_model=MemoryPolicyResponse)
async def update_memory_policy(
    child_id: str,
    request: MemoryPolicyRequest,
    parent: dict = Depends(get_current_parent),
    persistence: PersistenceService = Depends(get_persistence_service),
) -> MemoryPolicyResponse:
    """Update memory policy for a child."""
    verify_child_ownership(parent, child_id)

    updated = await persistence.update_memory_policy(
        child_id=child_id,
        memory_opt_in=request.memory_opt_in,
        retention_days=request.retention_days,
        pii_redaction_version=request.pii_redaction_version,
    )
    if not updated:
        raise HTTPException(status_code=404, detail="Profile not found")
    return MemoryPolicyResponse(
        child_id=child_id,
        memory_opt_in=bool(updated.get("memory_opt_in", False)),
        retention_days=int(updated.get("retention_days", 7)),
        pii_redaction_version=int(updated.get("pii_redaction_version", 1)),
    )


@router.delete("/{child_id}")
async def delete_profile(
    child_id: str,
    parent: dict = Depends(get_current_parent),
    persistence: PersistenceService = Depends(get_persistence_service),
) -> MessageResponse:
    """Delete child profile and all associated data."""
    verify_child_ownership(parent, child_id)

    child_id_str = str(child_id)
    db = persistence.db
    await db.children.delete_one({"child_id": child_id_str})
    await db.sessions.delete_many({"child_id": child_id_str})
    await db.turns.delete_many({"child_id": child_id_str})

    # Remove child_id from parent's child_ids
    await db.parents.update_one(
        {"parent_id": parent["parent_id"]},
        {"$pull": {"child_ids": child_id_str}},
    )

    return MessageResponse(message=f"Profile {child_id} deleted")
