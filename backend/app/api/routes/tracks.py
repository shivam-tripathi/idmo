"""Parent routes for browsing and managing track assignments."""
from typing import List, Optional
from fastapi import APIRouter, HTTPException, Depends, Query

from app.schemas import (
    LearningTrack,
    TrackAssignment,
    TrackAssignRequest,
    TrackAssignmentStatusUpdate,
    AssignmentWithProgress,
    MessageResponse,
)
from app.services.learning_track_service import learning_track_service
from app.api.deps import get_current_parent, verify_child_ownership
from app.logger import get_logger

logger = get_logger(__name__)
router = APIRouter(prefix="/api/v1", tags=["tracks"])


# ── Track Browsing ──────────────────────────────────────────────────


@router.get("/tracks", response_model=List[LearningTrack])
async def browse_tracks(
    subject: Optional[str] = Query(None, description="Filter by subject"),
    board: Optional[str] = Query(None, description="Filter by board (CBSE, ICSE, etc.)"),
    age: Optional[int] = Query(None, description="Filter by child age"),
    parent: dict = Depends(get_current_parent),
):
    """Browse active learning tracks (parent)."""
    filters = {}
    if subject:
        filters["subject"] = subject
    if board:
        filters["board"] = board
    if age:
        filters["age"] = age

    tracks = await learning_track_service.get_all_tracks(filters=filters)
    return tracks


@router.get("/tracks/{track_id}", response_model=LearningTrack)
async def get_track_detail(
    track_id: str,
    parent: dict = Depends(get_current_parent),
):
    """Get track details with full objectives list (parent)."""
    track = await learning_track_service.get_track(track_id)
    if not track:
        raise HTTPException(status_code=404, detail="Track not found")
    return track


# ── Track Assignment Management ────────────────────────────────────


@router.post("/children/{child_id}/tracks", response_model=TrackAssignment)
async def assign_track_to_child(
    child_id: str,
    request: TrackAssignRequest,
    parent: dict = Depends(get_current_parent),
):
    """Assign a track to a child (parent)."""
    verify_child_ownership(parent, child_id)

    logger.info(f"Parent {parent['parent_id']} assigning track {request.track_id} to child {child_id}")

    try:
        assignment = await learning_track_service.assign_track(
            child_id=child_id,
            track_id=request.track_id,
            parent_id=parent["parent_id"],
        )
        return assignment
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))


@router.get("/children/{child_id}/tracks", response_model=List[AssignmentWithProgress])
async def list_child_track_assignments(
    child_id: str,
    status: Optional[str] = Query(None, description="Filter by status: active, paused, completed, abandoned"),
    parent: dict = Depends(get_current_parent),
):
    """List track assignments for a child with progress summary (parent)."""
    verify_child_ownership(parent, child_id)

    assignments = await learning_track_service.get_assignments(child_id, status=status)

    # Enrich with track details and progress summary
    results = []
    for assignment in assignments:
        track = await learning_track_service.get_track(assignment.track_id)
        if not track:
            continue

        # Calculate progress summary
        total_objectives = len(assignment.objective_progress)
        completed = sum(1 for p in assignment.objective_progress if p.status in ["practiced", "mastered"])
        mastered = sum(1 for p in assignment.objective_progress if p.status == "mastered")
        completion_pct = (completed / total_objectives * 100) if total_objectives > 0 else 0

        progress_summary = {
            "objectives_total": total_objectives,
            "objectives_completed": completed,
            "objectives_mastered": mastered,
            "completion_percentage": round(completion_pct, 1),
        }

        results.append(
            AssignmentWithProgress(
                assignment=assignment,
                track=track,
                progress_summary=progress_summary,
            )
        )

    return results


@router.get("/children/{child_id}/tracks/{assignment_id}", response_model=AssignmentWithProgress)
async def get_assignment_progress(
    child_id: str,
    assignment_id: str,
    parent: dict = Depends(get_current_parent),
):
    """Get detailed progress for a specific assignment (parent)."""
    verify_child_ownership(parent, child_id)

    assignment = await learning_track_service.get_assignment(assignment_id)
    if not assignment:
        raise HTTPException(status_code=404, detail="Assignment not found")

    if assignment.child_id != child_id:
        raise HTTPException(status_code=403, detail="Assignment does not belong to this child")

    track = await learning_track_service.get_track(assignment.track_id)
    if not track:
        raise HTTPException(status_code=404, detail="Track not found")

    # Calculate progress summary
    total_objectives = len(assignment.objective_progress)
    completed = sum(1 for p in assignment.objective_progress if p.status in ["practiced", "mastered"])
    mastered = sum(1 for p in assignment.objective_progress if p.status == "mastered")
    completion_pct = (completed / total_objectives * 100) if total_objectives > 0 else 0

    progress_summary = {
        "objectives_total": total_objectives,
        "objectives_completed": completed,
        "objectives_mastered": mastered,
        "completion_percentage": round(completion_pct, 1),
    }

    return AssignmentWithProgress(
        assignment=assignment,
        track=track,
        progress_summary=progress_summary,
    )


@router.patch("/children/{child_id}/tracks/{assignment_id}", response_model=TrackAssignment)
async def update_assignment_status(
    child_id: str,
    assignment_id: str,
    request: TrackAssignmentStatusUpdate,
    parent: dict = Depends(get_current_parent),
):
    """Pause/resume/abandon a track assignment (parent)."""
    verify_child_ownership(parent, child_id)

    assignment = await learning_track_service.get_assignment(assignment_id)
    if not assignment:
        raise HTTPException(status_code=404, detail="Assignment not found")

    if assignment.child_id != child_id:
        raise HTTPException(status_code=403, detail="Assignment does not belong to this child")

    logger.info(
        f"Parent {parent['parent_id']} updating assignment {assignment_id} status to {request.status}"
    )

    try:
        updated = await learning_track_service.update_assignment_status(
            assignment_id=assignment_id,
            status=request.status,
        )
        return updated
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))


@router.delete("/children/{child_id}/tracks/{assignment_id}", response_model=MessageResponse)
async def abandon_assignment(
    child_id: str,
    assignment_id: str,
    parent: dict = Depends(get_current_parent),
):
    """Abandon a track assignment (parent)."""
    verify_child_ownership(parent, child_id)

    assignment = await learning_track_service.get_assignment(assignment_id)
    if not assignment:
        raise HTTPException(status_code=404, detail="Assignment not found")

    if assignment.child_id != child_id:
        raise HTTPException(status_code=403, detail="Assignment does not belong to this child")

    logger.info(f"Parent {parent['parent_id']} abandoning assignment {assignment_id}")

    success = await learning_track_service.abandon_assignment(assignment_id)
    if not success:
        raise HTTPException(status_code=500, detail="Failed to abandon assignment")

    return MessageResponse(message="Track assignment abandoned")
