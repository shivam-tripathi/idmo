"""Analytics service for parent dashboard insights."""
from __future__ import annotations

from datetime import datetime, date, timedelta, timezone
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
    WeeklyReport,
    WeeklyStats,
    Win,
    UpcomingItem,
    AttentionItem,
    DetailedBreakdown,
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
        self.summary_service = None  # Will be set when db is set

    # ── Daily Summaries ────────────────────────────────────────────

    async def get_daily_summary(self, child_id: str, target_date: date) -> DailySummary:
        """Get daily summary for a specific date.

        Note: Expands the date range by ±12 hours to account for timezone differences.
        This ensures sessions created in different timezones on the target date are included.
        """
        if self.db is None:
            return DailySummary(date=target_date, child_id=child_id, stats=DailyStats())

        # Get all sessions for the day (using UTC timezone-aware datetimes)
        # Expand range by ±12 hours to account for timezone differences
        start_dt = datetime.combine(target_date, datetime.min.time()).replace(tzinfo=timezone.utc) - timedelta(hours=12)
        end_dt = datetime.combine(target_date, datetime.max.time()).replace(tzinfo=timezone.utc) + timedelta(hours=12)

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
        """Get cached summary or generate new one with AI."""
        if self.db is None:
            return None

        # Check cache
        cached = await self.db.session_summaries.find_one({"session_id": session_id})
        if cached:
            cached.pop("_id", None)
            cached.pop("generated_at", None)
            cached.pop("summary_version", None)
            return SessionSummary(**cached)

        # Generate new summary using SummaryService
        if self.summary_service:
            try:
                summary = await self.summary_service.generate_session_summary(session_id)
                if summary:
                    return summary
            except Exception as e:
                logger.error(f"Error generating AI summary, falling back to basic: {str(e)}")

        # Fallback: basic summary without AI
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
        active_skills_raw = skill_ledger.get("active_skills", [])
        success_rate_raw = skill_ledger.get("success_rate", {})

        # Map legacy IDs to descriptive ones
        SKILL_ID_TO_DESCRIPTIVE = {
            "skill_001": "causal_reasoning",
            "skill_002": "pattern_recognition",
        }

        def normalize_skill_id(sid: str) -> str:
            return SKILL_ID_TO_DESCRIPTIVE.get(sid, sid)

        # Normalize active skills and success rate keys
        active_skills = list(set(normalize_skill_id(sid) for sid in active_skills_raw))
        
        success_rate = {}
        for sid, stats in success_rate_raw.items():
            norm_id = normalize_skill_id(sid)
            if norm_id not in success_rate:
                success_rate[norm_id] = stats.copy()
            else:
                # Merge stats if both legacy and descriptive exist
                success_rate[norm_id]["attempts"] += stats.get("attempts", 0)
                success_rate[norm_id]["successes"] += stats.get("successes", 0)

        # Build summary for each skill in catalog, de-duplicating by name
        seen_names = {}
        processed_skills = []

        # Process descriptive IDs first
        sorted_catalog_items = sorted(
            SKILL_CATALOG.items(),
            key=lambda item: item[0].startswith("skill_")
        )

        for skill_id, skill_def in sorted_catalog_items:
            if skill_def.name in seen_names:
                continue
            seen_names[skill_def.name] = True
            processed_skills.append((skill_id, skill_def))

        skills = []
        radar_data = []

        for skill_id, skill_def in processed_skills:
            # Get stats from ledger using descriptive ID if possible
            norm_id = normalize_skill_id(skill_id)
            skill_stats = success_rate.get(norm_id, {"attempts": 0, "successes": 0})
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
                if normalize_skill_id(attempt.get("skill_id", "")) == norm_id:
                    last_practiced = attempt.get("timestamp")
                    break

            summary = CognitiveSkillSummary(
                skill_id=norm_id,
                skill_name=skill_def.name,
                description=skill_def.description,
                current_level=level,
                progress=progress,
                trend=trend,
                is_active=(norm_id in active_skills),
                attempts=attempts,
                success_rate=rate,
                last_practiced=last_practiced
            )
            skills.append(summary)

            radar_data.append(RadarDataPoint(
                skill_id=norm_id,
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

    # ── Weekly Reports ─────────────────────────────────────────────

    async def get_weekly_report(self, child_id: str, week_str: str) -> Optional[WeeklyReport]:
        """Get or generate weekly report for a specific week.

        Args:
            child_id: Child identifier
            week_str: ISO week string like "2025-W07"
        """
        if self.db is None:
            return None

        # Check cache
        cached = await self.db.weekly_reports.find_one({
            "child_id": child_id,
            "week": week_str
        })
        if cached:
            cached.pop("_id", None)
            cached.pop("generated_at", None)
            return WeeklyReport(**cached)

        # Parse week string (e.g., "2025-W07")
        try:
            year, week_num = week_str.split("-W")
            year = int(year)
            week_num = int(week_num)

            # Calculate week start and end
            from datetime import datetime as dt, timedelta as td
            jan_4 = dt(year, 1, 4)
            week_start = jan_4 + td(weeks=week_num-1, days=-jan_4.weekday())
            week_end = week_start + td(days=6)
        except Exception as e:
            logger.error(f"Invalid week string {week_str}: {str(e)}")
            return None

        # Get all sessions for the week
        sessions = await self.db.sessions.find({
            "child_id": child_id,
            "created_at": {
                "$gte": week_start,
                "$lte": week_end
            }
        }).sort("created_at", 1).to_list(None)

        if not sessions:
            return None

        # Generate report components
        wins = await self._generate_weekly_wins(child_id, sessions, week_start, week_end)
        activity_summary = await self._generate_weekly_stats(sessions)
        whats_next = await self._generate_whats_next(child_id)
        needs_attention = await self._generate_attention_items(child_id, week_start, week_end)
        detailed_breakdown = await self._generate_detailed_breakdown(sessions)

        report = WeeklyReport(
            report_id=f"{child_id}-{week_str}",
            child_id=child_id,
            week=week_str,
            week_start=week_start.date(),
            week_end=week_end.date(),
            wins=wins,
            activity_summary=activity_summary,
            whats_next=whats_next,
            needs_attention=needs_attention,
            detailed_breakdown=detailed_breakdown,
            export_url=None
        )

        # Cache the report
        await self._cache_weekly_report(report)

        return report

    async def _generate_weekly_wins(
        self,
        child_id: str,
        sessions: List[dict],
        week_start: datetime,
        week_end: datetime
    ) -> List[Win]:
        """Generate list of wins/achievements for the week."""
        wins = []

        # Check for objectives mastered
        mastered = await self.db.academic_assessments.aggregate([
            {
                "$match": {
                    "child_id": child_id,
                    "created_at": {"$gte": week_start, "$lte": week_end},
                    "is_correct": True
                }
            },
            {
                "$group": {
                    "_id": "$objective_id",
                    "count": {"$sum": 1},
                    "track_id": {"$first": "$track_id"},
                    "last_date": {"$max": "$created_at"}
                }
            },
            {"$match": {"count": {"$gte": 3}}}  # Mastery threshold
        ]).to_list(None)

        for obj in mastered[:3]:  # Top 3
            # Get objective title
            track = await self.db.learning_tracks.find_one({"track_id": obj["track_id"]})
            if track:
                for objective in track.get("objectives", []):
                    if objective["objective_id"] == obj["_id"]:
                        wins.append(Win(
                            type="objective_mastered",
                            title="Objective Mastered!",
                            description=f"Mastered {objective['title']}",
                            icon="🎉",
                            date=obj["last_date"]
                        ))
                        break

        # Check for skill level ups
        # (Would need historical level tracking, simplified for now)

        # Check for consistent practice
        if len(sessions) >= 4:
            wins.append(Win(
                type="consistent_practice",
                title="Consistent Learner",
                description=f"Practiced {len(sessions)} times this week",
                icon="⭐",
                date=week_end
            ))

        return wins

    async def _generate_weekly_stats(self, sessions: List[dict]) -> WeeklyStats:
        """Calculate weekly statistics."""
        total_minutes = 0.0
        skills_practiced_set = set()
        objectives_completed = 0
        energy_levels = []

        for session in sessions:
            # Get session summary
            summary = await self._get_or_generate_session_summary(session["session_id"])
            if summary:
                total_minutes += summary.duration_minutes
                for skill in summary.skills_practiced:
                    skills_practiced_set.add(skill.skill_id)
                if summary.academic_snapshot and summary.academic_snapshot.mastered_in_session:
                    objectives_completed += 1
                energy_levels.extend(summary.energy_trend)

        avg_energy = sum(energy_levels) / len(energy_levels) if energy_levels else 0.0

        return WeeklyStats(
            total_sessions=len(sessions),
            total_minutes=round(total_minutes, 1),
            skills_practiced=len(skills_practiced_set),
            objectives_completed=objectives_completed,
            avg_energy_level=round(avg_energy, 1),
            daily_breakdown=[]  # Could populate with per-day stats
        )

    async def _generate_whats_next(self, child_id: str) -> List[UpcomingItem]:
        """Generate list of upcoming items."""
        upcoming = []

        # Get active track assignments
        assignments = await learning_track_service.get_assignments(child_id, status="active")

        for assignment in assignments[:2]:  # Next 2 objectives
            if assignment.current_objective_id:
                # Get track details
                track = await self.db.learning_tracks.find_one({"track_id": assignment.track_id})
                if track:
                    # Find current objective
                    for obj in track.get("objectives", []):
                        if obj["objective_id"] == assignment.current_objective_id:
                            upcoming.append(UpcomingItem(
                                type="objective",
                                title=f"Up next: {obj['title']}",
                                description=obj.get("concept", ""),
                                eta_sessions=obj.get("estimated_turns", 10) // 10  # Rough estimate
                            ))
                            break

        return upcoming

    async def _generate_attention_items(
        self,
        child_id: str,
        week_start: datetime,
        week_end: datetime
    ) -> List[AttentionItem]:
        """Generate list of items needing parent attention."""
        attention = []

        # Check for unreviewed misconceptions
        misconceptions = await self.db.misconceptions.find({
            "child_id": child_id,
            "status": "unreviewed",
            "detected_at": {"$gte": week_start, "$lte": week_end}
        }).to_list(5)

        for misc in misconceptions:
            attention.append(AttentionItem(
                type="misconception",
                title="Learning Challenge",
                description=misc.get("description", ""),
                severity="medium",
                action_url=f"/misconceptions/{misc['id']}"
            ))

        return attention

    async def _generate_detailed_breakdown(self, sessions: List[dict]) -> DetailedBreakdown:
        """Generate detailed breakdown of the week."""
        # Simplified version - could be expanded with more metrics
        session_summaries = []
        for session in sessions:
            summary = await self._get_or_generate_session_summary(session["session_id"])
            if summary:
                session_summaries.append(summary)

        return DetailedBreakdown(
            sessions=session_summaries,
            skill_breakdown={},  # Could add per-skill stats
            track_progress={}    # Could add per-track progress
        )

    async def _cache_weekly_report(self, report: WeeklyReport) -> None:
        """Cache weekly report in database."""
        if self.db is None:
            return

        doc = report.model_dump()
        doc["generated_at"] = datetime.utcnow()

        await self.db.weekly_reports.update_one(
            {"report_id": report.report_id},
            {"$set": doc},
            upsert=True
        )
        logger.info(f"Cached weekly report {report.report_id}")


# Singleton instance
analytics_service = AnalyticsService()
