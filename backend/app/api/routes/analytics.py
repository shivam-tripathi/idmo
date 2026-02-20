"""Analytics and insights API routes for parent dashboard."""
from datetime import date, datetime, timezone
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
    WeeklyReport,
    NotificationPreferences,
    Notification,
    SkillLibraryResponse,
    SkillDefinitionResponse,
)
from app.services.analytics_service import analytics_service
from app.services.misconception_service import misconception_service
from app.services.notification_service import notification_service
from app.api.deps import get_current_parent, verify_child_ownership, require_admin
from app.skills.skill_catalog import SKILL_CATALOG
from app.logger import get_logger

logger = get_logger(__name__)
router = APIRouter(prefix="/api/v1", tags=["analytics"])


# Map legacy numeric skill IDs to proper category names
SKILL_ID_TO_CATEGORY = {
    "skill_001": "causal_reasoning",
    "skill_002": "pattern_recognition",
}


def get_skill_category(skill_id: str) -> str:
    """Get the proper category name for a skill ID."""
    # For legacy numeric IDs, use the mapping
    if skill_id in SKILL_ID_TO_CATEGORY:
        return SKILL_ID_TO_CATEGORY[skill_id]
    # For modern descriptive IDs, the ID itself is the category
    return skill_id


# ── Skills ─────────────────────────────────────────────────────────

@router.get("/skills", response_model=SkillLibraryResponse)
async def get_skill_library(
    parent: dict = Depends(get_current_parent),
):
    """Get the canonical library of all cognitive skills."""
    # De-duplicate by name, preferring descriptive IDs over legacy numeric ones
    seen_names = {}
    
    # Process skills in an order that prioritizes descriptive IDs
    sorted_catalog_items = sorted(
        SKILL_CATALOG.items(),
        key=lambda item: item[0].startswith("skill_")
    )
    
    for skill_id, skill in sorted_catalog_items:
        if skill.name not in seen_names:
            # For legacy numeric IDs, we want to return the descriptive ID in the library
            # so the frontend consistently uses descriptive IDs for lookups.
            norm_id = get_skill_category(skill_id)
            seen_names[skill.name] = (norm_id, skill)
    
    skills = [
        SkillDefinitionResponse(
            id=sid,
            name=skill.name,
            description=skill.description,
            category=get_skill_category(sid),
            difficulty=skill.difficulty_levels,
            prerequisites=[],
            examples=[]
        )
        for sid, skill in seen_names.values()
    ]
    return SkillLibraryResponse(skills=skills, total=len(skills))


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
        target_date = datetime.now(timezone.utc).date()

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


# ── Weekly Reports ─────────────────────────────────────────────────

@router.get("/children/{child_id}/weekly-report", response_model=WeeklyReport)
async def get_weekly_report(
    child_id: str,
    week: str = Query(..., description="ISO week format: 2025-W07"),
    parent: dict = Depends(get_current_parent),
):
    """Get weekly report for a specific week."""
    verify_child_ownership(parent, child_id)

    report = await analytics_service.get_weekly_report(child_id, week)

    if not report:
        raise HTTPException(status_code=404, detail="No data for this week")

    return report


@router.get("/children/{child_id}/weekly-reports")
async def list_weekly_reports(
    child_id: str,
    limit: int = Query(12, ge=1, le=52),
    parent: dict = Depends(get_current_parent),
):
    """List historical weekly reports."""
    verify_child_ownership(parent, child_id)

    # Get cached reports from database
    from app.db.mongo import get_db
    db = get_db()
    if not db:
        return {"reports": []}

    reports = await db.weekly_reports.find({
        "child_id": child_id
    }).sort("week", -1).limit(limit).to_list(limit)

    # Clean and return summary
    summaries = []
    for report in reports:
        summaries.append({
            "report_id": report["report_id"],
            "week": report["week"],
            "week_start": report["week_start"],
            "week_end": report["week_end"],
            "wins_count": len(report.get("wins", [])),
            "sessions": report.get("activity_summary", {}).get("total_sessions", 0),
            "generated_at": report.get("generated_at")
        })

    return {"reports": summaries}


@router.post("/children/{child_id}/weekly-report/{week}/export")
async def export_weekly_report(
    child_id: str,
    week: str,
    parent: dict = Depends(get_current_parent),
):
    """Export weekly report as PDF (placeholder for future PDF service)."""
    verify_child_ownership(parent, child_id)

    # Get the report
    report = await analytics_service.get_weekly_report(child_id, week)
    if not report:
        raise HTTPException(status_code=404, detail="Report not found")

    # TODO: Integrate PDF generation service
    # For now, return placeholder
    return {
        "status": "pending",
        "message": "PDF export will be implemented with PDF service",
        "download_url": None,
        "expires_at": None
    }


# ── Session History ────────────────────────────────────────────────

@router.get("/children/{child_id}/sessions")
async def list_sessions(
    child_id: str,
    character_id: Optional[str] = Query(None, description="Filter by character"),
    start_date: Optional[date] = Query(None, description="Start date filter"),
    end_date: Optional[date] = Query(None, description="End date filter"),
    limit: int = Query(20, ge=1, le=100),
    parent: dict = Depends(get_current_parent),
):
    """List sessions with optional filters."""
    verify_child_ownership(parent, child_id)

    from app.db.mongo import get_db
    db = get_db()
    if not db:
        return {"sessions": []}

    # Build query
    query = {"child_id": child_id}
    if character_id:
        query["character_id"] = character_id

    if start_date or end_date:
        query["created_at"] = {}
        if start_date:
            query["created_at"]["$gte"] = datetime.combine(start_date, datetime.min.time())
        if end_date:
            query["created_at"]["$lte"] = datetime.combine(end_date, datetime.max.time())

    # Fetch sessions
    sessions = await db.sessions.find(query).sort("created_at", -1).limit(limit).to_list(limit)

    # Get summaries
    summaries = []
    for session in sessions:
        summary = await analytics_service._get_or_generate_session_summary(session["session_id"])
        if summary:
            summaries.append(summary)

    return {"sessions": summaries, "total": len(summaries)}


# ── Notifications ──────────────────────────────────────────────────

@router.get("/parents/{parent_id}/notification-preferences", response_model=NotificationPreferences)
async def get_notification_preferences(
    parent_id: str,
    parent: dict = Depends(get_current_parent),
):
    """Get notification preferences."""
    if parent["parent_id"] != parent_id:
        raise HTTPException(status_code=403, detail="Not authorized")

    prefs = await notification_service.get_preferences(parent_id)
    if not prefs:
        # Return defaults
        prefs = NotificationPreferences(parent_id=parent_id)

    return prefs


@router.put("/parents/{parent_id}/notification-preferences", response_model=NotificationPreferences)
async def update_notification_preferences(
    parent_id: str,
    preferences: NotificationPreferences,
    parent: dict = Depends(get_current_parent),
):
    """Update notification preferences."""
    if parent["parent_id"] != parent_id:
        raise HTTPException(status_code=403, detail="Not authorized")

    updated = await notification_service.update_preferences(parent_id, preferences)
    return updated


@router.get("/parents/{parent_id}/notifications")
async def get_notifications(
    parent_id: str,
    limit: int = Query(50, ge=1, le=100),
    unread_only: bool = Query(False),
    child_id: Optional[str] = Query(None),
    parent: dict = Depends(get_current_parent),
):
    """Get notification history."""
    if parent["parent_id"] != parent_id:
        raise HTTPException(status_code=403, detail="Not authorized")
    if child_id is not None:
        verify_child_ownership(parent, child_id)

    notifications = await notification_service.get_notifications(
        parent_id=parent_id,
        child_id=child_id,
        limit=limit,
        unread_only=unread_only
    )

    unread_count = await notification_service.get_unread_count(parent_id, child_id=child_id)

    return {
        "notifications": notifications,
        "total": len(notifications),
        "unread_count": unread_count
    }


@router.patch("/parents/{parent_id}/notifications/{notification_id}/read", response_model=Notification)
async def mark_notification_read(
    parent_id: str,
    notification_id: str,
    parent: dict = Depends(get_current_parent),
):
    """Mark a notification as read."""
    if parent["parent_id"] != parent_id:
        raise HTTPException(status_code=403, detail="Not authorized")

    notification = await notification_service.mark_read(notification_id)

    if not notification or notification.parent_id != parent_id:
        raise HTTPException(status_code=404, detail="Notification not found")

    return notification
