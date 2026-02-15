"""Analytics and insights API routes for parent dashboard."""
from datetime import date, datetime
from typing import Optional
from fastapi import APIRouter, HTTPException, Depends, Query

from app.schemas import (
    DailySummaryResponse,
    SessionSummaryResponse,
    HighlightsResponse,
    CognitiveSkillsOverview,
    SkillDetail,
    LatestSession,
    MisconceptionsResponse,
    Misconception,
)
from app.services.analytics_service import analytics_service
from app.services.misconception_service import misconception_service
from app.api.deps import get_current_parent, verify_child_ownership, require_admin
from app.logger import get_logger

logger = get_logger(__name__)
router = APIRouter(prefix="/api/v1", tags=["analytics"])


# ── Daily Summaries ────────────────────────────────────────────────

@router.get("/children/{child_id}/daily-summary", response_model=DailySummaryResponse)
async def get_daily_summary(
    child_id: str,
    target_date: Optional[date] = Query(None, description="Date for summary (default: today)"),
    parent: dict = Depends(get_current_parent),
):
    """Get daily summary for parent dashboard."""
    verify_child_ownership(parent, child_id)

    if target_date is None:
        target_date = date.today()

    logger.info(f"Parent {parent['parent_id']} requesting daily summary for {child_id} on {target_date}")

    summary = await analytics_service.get_daily_summary(child_id, target_date)

    return DailySummaryResponse(summary=summary)


@router.get("/children/{child_id}/sessions/{session_id}/summary", response_model=SessionSummaryResponse)
async def get_session_summary(
    child_id: str,
    session_id: str,
    parent: dict = Depends(get_current_parent),
):
    """Get detailed session summary with AI-generated description."""
    verify_child_ownership(parent, child_id)

    summary = await analytics_service._get_or_generate_session_summary(session_id)

    if not summary or summary.child_id != child_id:
        raise HTTPException(status_code=404, detail="Session not found")

    return SessionSummaryResponse(summary=summary)


@router.get("/children/{child_id}/highlights", response_model=HighlightsResponse)
async def get_recent_highlights(
    child_id: str,
    days: int = Query(7, ge=1, le=30, description="Number of days to look back"),
    parent: dict = Depends(get_current_parent),
):
    """Get recent highlights for the child."""
    verify_child_ownership(parent, child_id)

    highlights = await analytics_service.get_recent_highlights(child_id, days)

    return HighlightsResponse(
        highlights=highlights,
        total=len(highlights)
    )


# ── Cognitive Skills ───────────────────────────────────────────────

@router.get("/children/{child_id}/cognitive-skills/overview", response_model=CognitiveSkillsOverview)
async def get_cognitive_skills_overview(
    child_id: str,
    parent: dict = Depends(get_current_parent),
):
    """Get cognitive skills overview for radar chart."""
    verify_child_ownership(parent, child_id)

    overview = await analytics_service.get_cognitive_skills_overview(child_id)

    return overview


@router.get("/children/{child_id}/cognitive-skills/{skill_id}/detail", response_model=SkillDetail)
async def get_skill_detail(
    child_id: str,
    skill_id: str,
    parent: dict = Depends(get_current_parent),
):
    """Get detailed view of a specific cognitive skill."""
    verify_child_ownership(parent, child_id)

    detail = await analytics_service.get_skill_detail(child_id, skill_id)

    if not detail:
        raise HTTPException(status_code=404, detail="Skill not found or no data available")

    return detail


# ── Session Continuity ─────────────────────────────────────────────

@router.get("/children/{child_id}/latest-session", response_model=LatestSession)
async def get_latest_session(
    child_id: str,
    character_id: Optional[str] = Query(None, description="Filter by character"),
    parent: dict = Depends(get_current_parent),
):
    """Get latest session for continuation check."""
    verify_child_ownership(parent, child_id)

    latest = await analytics_service.get_latest_session(child_id, character_id)

    if not latest:
        raise HTTPException(status_code=404, detail="No recent sessions found")

    return latest


# ── Misconceptions ─────────────────────────────────────────────────

@router.get("/children/{child_id}/misconceptions", response_model=MisconceptionsResponse)
async def list_misconceptions(
    child_id: str,
    status: Optional[str] = Query(None, description="Filter by status: unreviewed, reviewed, resolved"),
    track_id: Optional[str] = Query(None, description="Filter by track"),
    limit: int = Query(50, ge=1, le=100),
    parent: dict = Depends(get_current_parent),
):
    """List misconceptions for a child."""
    verify_child_ownership(parent, child_id)

    misconceptions = await misconception_service.get_misconceptions(
        child_id=child_id,
        status=status,
        track_id=track_id,
        limit=limit
    )

    unreviewed_count = await misconception_service.get_unreviewed_count(child_id)

    return MisconceptionsResponse(
        misconceptions=misconceptions,
        total=len(misconceptions),
        unreviewed_count=unreviewed_count
    )


@router.get("/children/{child_id}/misconceptions/{misconception_id}", response_model=Misconception)
async def get_misconception_detail(
    child_id: str,
    misconception_id: str,
    parent: dict = Depends(get_current_parent),
):
    """Get detailed view of a misconception."""
    verify_child_ownership(parent, child_id)

    misconception = await misconception_service.get_misconception(misconception_id)

    if not misconception or misconception.child_id != child_id:
        raise HTTPException(status_code=404, detail="Misconception not found")

    return misconception


@router.patch("/children/{child_id}/misconceptions/{misconception_id}", response_model=Misconception)
async def mark_misconception_reviewed(
    child_id: str,
    misconception_id: str,
    parent_notes: Optional[str] = None,
    parent: dict = Depends(get_current_parent),
):
    """Mark a misconception as reviewed by parent."""
    verify_child_ownership(parent, child_id)

    # Verify ownership
    misconception = await misconception_service.get_misconception(misconception_id)
    if not misconception or misconception.child_id != child_id:
        raise HTTPException(status_code=404, detail="Misconception not found")

    updated = await misconception_service.mark_reviewed(misconception_id, parent_notes)

    if not updated:
        raise HTTPException(status_code=500, detail="Failed to update misconception")

    return updated


@router.get("/tracks/{track_id}/common-misconceptions")
async def get_common_misconceptions(
    track_id: str,
    limit: int = Query(10, ge=1, le=20),
    admin: dict = Depends(require_admin),
):
    """Get common misconceptions for a track (admin only - aggregated across all children)."""
    common = await misconception_service.get_common_misconceptions(track_id, limit)

    return {"track_id": track_id, "common_misconceptions": common}
