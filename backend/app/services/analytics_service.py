"""Analytics service for parent dashboard insights."""
from __future__ import annotations

from datetime import datetime, date, timedelta
from typing import List, Optional, Dict, Any

from motor.motor_asyncio import AsyncIOMotorDatabase

from app.schemas.analytics import (
    DailySummary,
    DailyStats,
    SessionSummary,
    Highlight,
    CognitiveSkillsOverview,
    CognitiveSkillSummary,
    RadarDataPoint,
    SkillDetail,
    SkillExample,
    LevelChange,
    AssessmentSummary,
    LatestSession,
)
from app.schemas.learning_track import TrackAssignment
from app.services.learning_track_service import learning_track_service
from app.skills.skill_catalog import SKILL_CATALOG
from app.logger import get_logger

logger = get_logger(__name__)


class AnalyticsService:
    """Generate analytics and insights for parent dashboard."""

    def __init__(self, db: Optional[AsyncIOMotorDatabase] = None):
        self.db = db

    # ── Daily Summaries ────────────────────────────────────────────

    async def get_daily_summary(self, child_id: str, target_date: date) -> DailySummary:
        """Get daily summary for a specific date."""
        if self.db is None:
            return DailySummary(date=target_date, child_id=child_id, stats=DailyStats())

        # Get all sessions for the day
        start_dt = datetime.combine(target_date, datetime.min.time())
        end_dt = datetime.combine(target_date, datetime.max.time())

        sessions_cursor = self.db.sessions.find({
            "child_id": child_id,
            "created_at": {"$gte": start_dt, "$lte": end_dt}
        }).sort("created_at", 1)

        sessions = await sessions_cursor.to_list(None)

        # Get session summaries
        session_summaries = []
        for session in sessions:
            summary = await self._get_or_generate_session_summary(session["session_id"])
            if summary:
                session_summaries.append(summary)

        # Calculate stats
        stats = self._calculate_daily_stats(session_summaries)

        # Extract highlights
        highlights = self._extract_daily_highlights(session_summaries, target_date)

        return DailySummary(
            date=target_date,
            child_id=child_id,
            sessions=session_summaries,
            highlights=highlights,
            stats=stats
        )

    async def _get_or_generate_session_summary(self, session_id: str) -> Optional[SessionSummary]:
        """Get cached summary or generate new one."""
        if self.db is None:
            return None

        # Check cache
        cached = await self.db.session_summaries.find_one({"session_id": session_id})
        if cached:
            cached.pop("_id", None)
            return SessionSummary(**cached)

        # Generate new summary (will be done by background job normally)
        # For now, return basic summary from session data
        session = await self.db.sessions.find_one({"session_id": session_id})
        if not session:
            return None

        turns = await self.db.turns.find({"session_id": session_id}).to_list(None)
        message_count = len(turns)

        duration = 0.0
        if turns:
            first_turn = min(turns, key=lambda t: t["created_at"])
            last_turn = max(turns, key=lambda t: t["created_at"])
            duration = (last_turn["created_at"] - first_turn["created_at"]).total_seconds() / 60.0

        # Basic summary (AI generation would happen in SummaryService)
        summary = SessionSummary(
            session_id=session_id,
            child_id=session["child_id"],
            character_id=session.get("character_id", "unknown"),
            started_at=session["created_at"],
            ended_at=session.get("last_message_at"),
            duration_minutes=duration,
            message_count=message_count,
            conversation_summary=f"Conversation with {message_count} messages",
            key_moments=[],
            skills_practiced=[],
            academic_snapshot=None,
            energy_trend=[]
        )

        return summary

    def _calculate_daily_stats(self, sessions: List[SessionSummary]) -> DailyStats:
        """Calculate statistics from sessions."""
        if not sessions:
            return DailyStats()

        total_minutes = sum(s.duration_minutes for s in sessions)

        # Count unique skills practiced
        skills_practiced = set()
        for session in sessions:
            for skill in session.skills_practiced:
                skills_practiced.add(skill.skill_id)

        # Count objectives mastered
        objectives_mastered = sum(
            1 for s in sessions
            if s.academic_snapshot and s.academic_snapshot.mastered_in_session
        )

        # Average energy
        all_energy = []
        for session in sessions:
            all_energy.extend(session.energy_trend)
        avg_energy = sum(all_energy) / len(all_energy) if all_energy else 0.0

        return DailyStats(
            session_count=len(sessions),
            total_minutes=total_minutes,
            skills_practiced=len(skills_practiced),
            objectives_mastered=objectives_mastered,
            avg_energy_level=avg_energy
        )

    def _extract_daily_highlights(self, sessions: List[SessionSummary], target_date: date) -> List[Highlight]:
        """Extract highlights from sessions."""
        highlights = []

        for session in sessions:
            # Check for objectives mastered
            if session.academic_snapshot and session.academic_snapshot.mastered_in_session:
                highlights.append(Highlight(
                    type="achievement",
                    title="Objective Mastered!",
                    description=f"Mastered: {session.academic_snapshot.objective_title}",
                    icon="🎉",
                    timestamp=session.started_at,
                    related_id=session.session_id
                ))

            # Add key moments as highlights
            for moment in session.key_moments:
                if moment.type in ["achievement", "insight"]:
                    highlights.append(Highlight(
                        type=moment.type,
                        title=moment.description,
                        description=moment.evidence,
                        icon="✨" if moment.type == "insight" else "🌟",
                        timestamp=moment.timestamp,
                        related_id=session.session_id
                    ))

        return highlights

    # ── Cognitive Skills ───────────────────────────────────────────

    async def get_cognitive_skills_overview(self, child_id: str) -> CognitiveSkillsOverview:
        """Get overview of all cognitive skills for radar chart."""
        if self.db is None:
            return CognitiveSkillsOverview(
                child_id=child_id,
                skills=[],
                active_skills=[],
                radar_chart_data=[]
            )

        # Get child document for active skills
        child = await self.db.children.find_one({"child_id": child_id})
        if not child:
            return CognitiveSkillsOverview(
                child_id=child_id,
                skills=[],
                active_skills=[],
                radar_chart_data=[]
            )

        skill_ledger = child.get("skill_ledger", {})
        active_skills = skill_ledger.get("active_skills", [])
        success_rate = skill_ledger.get("success_rate", {})

        # Build summary for each skill in catalog
        skills = []
        radar_data = []

        for skill_id, skill_def in SKILL_CATALOG.items():
            # Get stats from ledger
            skill_stats = success_rate.get(skill_id, {"attempts": 0, "successes": 0})
            attempts = skill_stats.get("attempts", 0)
            successes = skill_stats.get("successes", 0)
            rate = successes / attempts if attempts > 0 else 0.0

            # Calculate level (1-10 based on successes)
            level = min(10, 1 + (successes // 5))  # Level up every 5 successes
            progress = (successes % 5) / 5.0

            # Determine trend (would need historical data for real trend)
            trend = "stable"

            # Last practiced
            last_practiced = None
            recent_attempts = skill_ledger.get("recent_attempts", [])
            for attempt in reversed(recent_attempts):
                if attempt.get("skill_id") == skill_id:
                    last_practiced = attempt.get("timestamp")
                    break

            summary = CognitiveSkillSummary(
                skill_id=skill_id,
                skill_name=skill_def.name,
                description=skill_def.description,
                current_level=level,
                progress=progress,
                trend=trend,
                is_active=(skill_id in active_skills),
                attempts=attempts,
                success_rate=rate,
                last_practiced=last_practiced
            )
            skills.append(summary)

            radar_data.append(RadarDataPoint(
                skill_id=skill_id,
                skill_name=skill_def.name,
                value=float(level)
            ))

        return CognitiveSkillsOverview(
            child_id=child_id,
            skills=skills,
            active_skills=active_skills,
            radar_chart_data=radar_data,
            last_updated=datetime.utcnow()
        )

    async def get_skill_detail(self, child_id: str, skill_id: str) -> Optional[SkillDetail]:
        """Get detailed view of a specific skill."""
        if self.db is None or skill_id not in SKILL_CATALOG:
            return None

        skill_def = SKILL_CATALOG[skill_id]

        # Get child's skill data
        child = await self.db.children.find_one({"child_id": child_id})
        if not child:
            return None

        skill_ledger = child.get("skill_ledger", {})
        success_rate_data = skill_ledger.get("success_rate", {})
        skill_stats = success_rate_data.get(skill_id, {"attempts": 0, "successes": 0})

        attempts = skill_stats.get("attempts", 0)
        successes = skill_stats.get("successes", 0)
        rate = successes / attempts if attempts > 0 else 0.0

        level = min(10, 1 + (successes // 5))

        # Get assessment history
        assessments = await self.db.assessments.find({
            "child_id": child_id,
            "skill_id": skill_id
        }).sort("created_at", -1).limit(20).to_list(20)

        assessment_history = []
        recent_examples = []

        for assessment in assessments:
            assessment.pop("_id", None)

            # Add to assessment history
            assessment_history.append(AssessmentSummary(
                timestamp=assessment["created_at"],
                category=assessment.get("label", "pending"),
                score=assessment.get("confidence", 0.0),
                confidence=assessment.get("confidence", 0.0),
                evidence=assessment.get("context", "")
            ))

            # Get associated turn for context
            turn = await self.db.turns.find_one({"message_id": assessment["message_id"]})

            if turn:
                input_text = turn.get("input", {}).get("text_redacted", "")

                # Add to examples (first 5)
                if len(recent_examples) < 5:
                    recent_examples.append(SkillExample(
                        session_id=assessment["session_id"],
                        timestamp=assessment["created_at"],
                        context=assessment.get("context", ""),
                        child_response=input_text or "Response not available",
                        assessment_category=assessment.get("label", "pending"),
                        score=assessment.get("confidence", 0.0)
                    ))

        # Level progression (would need to track this separately)
        level_progression = []

        # Next milestone
        next_level = level + 1
        next_milestone = f"Reach level {next_level} ({successes % 5}/5 towards next level)"

        return SkillDetail(
            skill_id=skill_id,
            skill_name=skill_def.name,
            description=skill_def.description,
            current_level=level,
            level_progression=level_progression,
            success_rate=rate,
            recent_examples=recent_examples,
            assessment_history=assessment_history,
            next_milestone=next_milestone,
            estimated_time_to_next=None
        )

    # ── Session Continuity ─────────────────────────────────────────

    async def get_latest_session(
        self,
        child_id: str,
        character_id: Optional[str] = None
    ) -> Optional[LatestSession]:
        """Get latest session for continuation check."""
        if self.db is None:
            return None

        query: Dict[str, Any] = {"child_id": child_id}
        if character_id:
            query["character_id"] = character_id

        session = await self.db.sessions.find_one(
            query,
            sort=[("last_message_at", -1)]
        )

        if not session:
            return None

        # Check if within 24 hours
        last_message_at = session.get("last_message_at", session["created_at"])
        can_continue = (datetime.utcnow() - last_message_at) < timedelta(hours=24)

        # Get message count
        message_count = await self.db.turns.count_documents({"session_id": session["session_id"]})

        # Generate context summary (simple version)
        context_summary = session.get("summary", "Previous conversation")
        if session.get("academic_context_snapshot"):
            academic = session["academic_context_snapshot"]
            context_summary = f"Learning about {academic.get('objective_title', 'a topic')}"

        return LatestSession(
            session_id=session["session_id"],
            character_id=session.get("character_id", "unknown"),
            started_at=session["created_at"],
            last_message_at=last_message_at,
            can_continue=can_continue,
            context_summary=context_summary,
            message_count=message_count
        )

    # ── Highlights ─────────────────────────────────────────────────

    async def get_recent_highlights(self, child_id: str, days: int = 7) -> List[Highlight]:
        """Get recent highlights for the child."""
        if self.db is None:
            return []

        since = datetime.utcnow() - timedelta(days=days)
        highlights = []

        # Get recent sessions
        sessions = await self.db.sessions.find({
            "child_id": child_id,
            "created_at": {"$gte": since}
        }).sort("created_at", -1).to_list(None)

        for session in sessions:
            summary = await self._get_or_generate_session_summary(session["session_id"])
            if summary:
                highlights.extend(self._extract_daily_highlights([summary], date.today()))

        return sorted(highlights, key=lambda h: h.timestamp, reverse=True)


# Singleton instance
analytics_service = AnalyticsService()
