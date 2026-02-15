"""Admin routes for managing learning tracks."""
from typing import List
from fastapi import APIRouter, HTTPException, Depends

from app.schemas import (
    TrackCreateRequest,
    TrackUpdateRequest,
    LearningTrack,
    MessageResponse,
)
from app.services.learning_track_service import learning_track_service
from app.api.deps import require_admin
from app.logger import get_logger

logger = get_logger(__name__)
router = APIRouter(prefix="/api/v1/admin/tracks", tags=["admin-tracks"])


@router.post("", response_model=LearningTrack)
async def create_track(
    request: TrackCreateRequest,
    admin: dict = Depends(require_admin),
):
    """Create a new learning track (admin only)."""
    logger.info(f"Admin {admin['parent_id']} creating track: {request.slug}")

    try:
        track_data = {
            **request.model_dump(),
            "created_by": admin["parent_id"],
        }
        track = await learning_track_service.create_track(track_data)
        return track
    except Exception as e:
        logger.error(f"Error creating track: {str(e)}")
        raise HTTPException(status_code=400, detail=str(e))


@router.get("", response_model=List[LearningTrack])
async def list_all_tracks(
    include_inactive: bool = False,
    admin: dict = Depends(require_admin),
):
    """List all tracks including inactive (admin only)."""
    tracks = await learning_track_service.get_all_tracks(include_inactive=include_inactive)
    return tracks


@router.get("/{track_id}", response_model=LearningTrack)
async def get_track_detail(
    track_id: str,
    admin: dict = Depends(require_admin),
):
    """Get track details by ID (admin only)."""
    track = await learning_track_service.get_track(track_id, include_inactive=True)
    if not track:
        raise HTTPException(status_code=404, detail="Track not found")
    return track


@router.put("/{track_id}", response_model=LearningTrack)
async def update_track(
    track_id: str,
    request: TrackUpdateRequest,
    admin: dict = Depends(require_admin),
):
    """Update an existing track (admin only)."""
    logger.info(f"Admin {admin['parent_id']} updating track: {track_id}")

    update_data = request.model_dump(exclude_unset=True)
    track = await learning_track_service.update_track(track_id, update_data, include_inactive=True)

    if not track:
        raise HTTPException(status_code=404, detail="Track not found")

    return track


@router.delete("/{track_id}", response_model=MessageResponse)
async def delete_track(
    track_id: str,
    admin: dict = Depends(require_admin),
):
    """Soft delete a track (admin only)."""
    logger.info(f"Admin {admin['parent_id']} deleting track: {track_id}")

    success = await learning_track_service.delete_track(track_id)
    if not success:
        raise HTTPException(status_code=404, detail="Track not found")

    return MessageResponse(message="Track deleted successfully")
