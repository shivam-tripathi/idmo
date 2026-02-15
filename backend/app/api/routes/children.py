"""Child management API routes."""
from __future__ import annotations

from typing import List
from datetime import datetime

from fastapi import APIRouter, Depends, HTTPException, status

from app.db.mongo import get_db
from app.schemas.auth_models import ChildSummary, CreateChildRequest
from app.api.deps import get_current_parent, verify_child_ownership
from app.services.dependencies import get_persistence_service
from app.logger import get_logger

logger = get_logger(__name__)

router = APIRouter(prefix="/api/v1/children", tags=["children"])


@router.post("/", status_code=status.HTTP_201_CREATED)
async def create_child(
    request: CreateChildRequest,
    parent: dict = Depends(get_current_parent),
) -> dict:
    """Create a child linked to the authenticated parent."""
    db = get_db()
    if db is None:
        raise HTTPException(status_code=503, detail="MongoDB not configured")

    persistence = get_persistence_service()

    # Check if child_id already exists
    existing = await persistence.get_child(request.child_id) if persistence else None
    if existing:
        raise HTTPException(status_code=status.HTTP_409_CONFLICT, detail="child_id already exists")

    # Atomic check and update using $addToSet on parent first.
    # If this succeeds, we have a 'reservation' for this child_id linked to this parent.
    parent_update = await db.parents.update_one(
        {"parent_id": parent["parent_id"], "is_active": True},
        {"$addToSet": {"child_ids": request.child_id}, "$set": {"updated_at": datetime.utcnow()}}
    )
    
    if parent_update.matched_count == 0:
        raise HTTPException(status_code=404, detail="Parent account not found or inactive")

    try:
        # Create child document via persistence service (idempotent)
        if persistence:
            await persistence.ensure_child(request.child_id)
            await persistence.update_child(request.child_id, {
                "parent_id": parent["parent_id"],
                "name": request.name,
                "age": request.age,
                "interest_graph": {
                    "core_obsessions": request.interests,
                    "current_hooks": [],
                    "entry_points": [],
                },
            })
    except Exception:
        # Rollback: Remove the ID from parent's list and delete partial child doc
        logger.exception(f"Failed to create child {request.child_id}, rolling back.")
        await db.parents.update_one(
            {"parent_id": parent["parent_id"]},
            {"$pull": {"child_ids": request.child_id}}
        )
        # Attempt to delete the partially created child document (safety: only if it belongs to this parent)
        await db.children.delete_one({
            "child_id": request.child_id, 
            "parent_id": parent["parent_id"]
        })
        raise HTTPException(status_code=500, detail="Internal server error")

    logger.info(f"Created child {request.child_id} for parent {parent['parent_id']}")
    return {"child_id": request.child_id, "parent_id": parent["parent_id"]}


@router.get("/", response_model=List[ChildSummary])
async def list_children(
    parent: dict = Depends(get_current_parent),
) -> List[ChildSummary]:
    """List all children belonging to the authenticated parent."""
    db = get_db()
    if db is None:
        raise HTTPException(status_code=503, detail="MongoDB not configured")

    child_ids = parent.get("child_ids", [])
    if not child_ids:
        return []

    cursor = db.children.find({"child_id": {"$in": child_ids}})
    docs = await cursor.to_list(length=100)
    results = []
    for doc in docs:
        interests = []
        ig = doc.get("interest_graph")
        if isinstance(ig, dict):
            interests = ig.get("core_obsessions", [])
        results.append(ChildSummary(
            child_id=doc["child_id"],
            name=doc.get("name", doc["child_id"]),
            age=doc.get("age"),
            interests=interests,
            created_at=doc.get("created_at"),
        ))
    return results


@router.get("/{child_id}", response_model=ChildSummary)
async def get_child(
    child_id: str,
    parent: dict = Depends(get_current_parent),
) -> ChildSummary:
    """Get a single child's details (ownership check)."""
    verify_child_ownership(parent, child_id)

    db = get_db()
    if db is None:
        raise HTTPException(status_code=503, detail="MongoDB not configured")

    doc = await db.children.find_one({"child_id": child_id})
    if not doc:
        raise HTTPException(status_code=404, detail="Child not found")

    interests = []
    ig = doc.get("interest_graph")
    if isinstance(ig, dict):
        interests = ig.get("core_obsessions", [])

    return ChildSummary(
        child_id=doc["child_id"],
        name=doc.get("name", doc["child_id"]),
        age=doc.get("age"),
        interests=interests,
        created_at=doc.get("created_at"),
    )
