"""Service for generating AI-powered summaries of conversations using Claude."""
from __future__ import annotations

from datetime import datetime
from typing import List, Optional
import json

from motor.motor_asyncio import AsyncIOMotorDatabase
from anthropic import AsyncAnthropic

from app.schemas.analytics import KeyMoment, SessionSummary, SkillProgress, AcademicSnapshot
from app.config import get_settings
from app.logger import get_logger

logger = get_logger(__name__)


class SummaryService:
    """Generate AI-powered summaries of learning conversations."""

    def __init__(self, db: Optional[AsyncIOMotorDatabase] = None):
        self.db = db
        # Initialize Anthropic client directly for summary generation
        settings = get_settings()
        self.client = AsyncAnthropic(api_key=settings.client_api_key)
        self.model = settings.model_name

    async def generate_session_summary(self, session_id: str) -> Optional[SessionSummary]:
        """Generate comprehensive session summary with AI-generated narrative.

        This creates a parent-friendly summary of what happened in the conversation,
        extracting key moments, skills practiced, and academic progress.
        """
        if self.db is None:
            logger.warning("Database not configured, cannot generate summary")
            return None

        # Get session data
        session = await self.db.sessions.find_one({"session_id": session_id})
        if not session:
            logger.warning(f"Session {session_id} not found")
            return None

        # Get all turns in the session
        turns = await self.db.turns.find(
            {"session_id": session_id}
        ).sort("created_at", 1).to_list(None)

        if not turns:
            logger.warning(f"No turns found for session {session_id}")
            return None

        # Build conversation text for Claude
        conversation_text = self._build_conversation_text(turns)

        # Get assessments for skills practiced
        skills_practiced = await self._get_skills_practiced(session_id, turns)

        # Get academic snapshot
        academic_snapshot = await self._get_academic_snapshot(session_id)

        # Calculate session duration
        first_turn = turns[0]
        last_turn = turns[-1]
        duration = (last_turn["created_at"] - first_turn["created_at"]).total_seconds() / 60.0

        # Generate AI summary and key moments
        summary_text, key_moments = await self._generate_ai_summary(
            conversation_text,
            session.get("character_id", "unknown"),
            skills_practiced,
            academic_snapshot
        )

        # Get energy trend from turns
        energy_trend = []
        for turn in turns:
            if turn.get("output", {}).get("energy"):
                energy_trend.append(turn["output"]["energy"])

        # Create SessionSummary
        summary = SessionSummary(
            session_id=session_id,
            child_id=session["child_id"],
            character_id=session.get("character_id", "unknown"),
            started_at=session["created_at"],
            ended_at=last_turn.get("timestamps", {}).get("completed_at") or last_turn["created_at"],
            duration_minutes=round(duration, 1),
            message_count=len(turns),
            conversation_summary=summary_text,
            key_moments=key_moments,
            skills_practiced=skills_practiced,
            academic_snapshot=academic_snapshot,
            energy_trend=energy_trend
        )

        # Cache the summary
        await self._cache_summary(summary)

        # Trigger notification
        try:
            from app.services.notification_service import notification_service
            parent_id = await notification_service._get_parent_id(session["child_id"])
            if parent_id:
                # Get highlights for notification body
                highlights = [m.description for m in key_moments]
                await notification_service.send_daily_summary_notification(
                    parent_id=parent_id,
                    child_id=session["child_id"],
                    session_count=1, # This is a per-session alert currently
                    highlights=highlights
                )
        except Exception as e:
            logger.error(f"Error triggering summary notification: {str(e)}")

        return summary

    def _build_conversation_text(self, turns: List[dict]) -> str:
        """Build readable conversation text from turns."""
        lines = []
        for turn in turns:
            input_text = turn.get("input", {}).get("text_redacted", "")
            output_text = turn.get("output", {}).get("text_redacted", "")

            if input_text:
                lines.append(f"Child: {input_text}")
            if output_text:
                lines.append(f"Agent: {output_text}")

        return "\n".join(lines)

    async def _get_skills_practiced(self, session_id: str, turns: List[dict]) -> List[SkillProgress]:
        """Extract cognitive skills practiced in session."""
        if self.db is None:
            return []

        # Get all assessments for this session
        assessments = await self.db.assessments.find({
            "session_id": session_id
        }).to_list(None)

        # Count demonstrations per skill
        skill_counts = {}
        for assessment in assessments:
            skill_id = assessment.get("skill_id")
            if skill_id:
                if skill_id not in skill_counts:
                    skill_counts[skill_id] = {
                        "count": 0,
                        "skill_name": assessment.get("skill_name", skill_id),
                        "examples": []
                    }
                skill_counts[skill_id]["count"] += 1

                # Store example if available
                evidence = assessment.get("context", "")
                if evidence and len(skill_counts[skill_id]["examples"]) < 2:
                    skill_counts[skill_id]["examples"].append(evidence)

        # Convert to SkillProgress objects
        skills_practiced = []
        for skill_id, data in skill_counts.items():
            skills_practiced.append(SkillProgress(
                skill_id=skill_id,
                skill_name=data["skill_name"],
                demonstrations=data["count"],
                trend="stable",  # Would need historical data for real trend
                examples=data["examples"]
            ))

        return skills_practiced

    async def _get_academic_snapshot(self, session_id: str) -> Optional[AcademicSnapshot]:
        """Get academic progress snapshot for session."""
        if self.db is None:
            return None

        # Get academic assessments for this session
        assessments = await self.db.academic_assessments.find({
            "session_id": session_id
        }).sort("created_at", 1).to_list(None)

        if not assessments:
            return None

        # Get track info from first assessment
        first = assessments[0]
        track = await self.db.learning_tracks.find_one({"track_id": first["track_id"]})
        if not track:
            return None

        # Find the objective
        objective = None
        for obj in track.get("objectives", []):
            if obj["objective_id"] == first["objective_id"]:
                objective = obj
                break

        if not objective:
            return None

        # Get progress before this session (from assignment)
        from app.services.learning_track_service import learning_track_service
        assignments = await learning_track_service.get_assignments(first["child_id"], status=None)

        progress_before = 0
        for assignment in assignments:
            if assignment.track_id == first["track_id"]:
                for obj_progress in assignment.objective_progress:
                    if obj_progress.objective_id == first["objective_id"]:
                        # Get correct attempts before this session
                        progress_before = obj_progress.correct_attempts
                        break

        # Count correct attempts in this session
        correct_in_session = sum(1 for a in assessments if a.get("is_correct", False))

        # Progress after = before + new correct attempts
        progress_after = progress_before + correct_in_session

        # Check if mastered in this session (3+ correct total, or 3+ in session)
        mastered_in_session = correct_in_session >= 3 or (progress_after >= 3 and progress_before < 3)

        return AcademicSnapshot(
            track_id=first["track_id"],
            track_title=track["title"],
            objective_id=first["objective_id"],
            objective_title=objective["title"],
            progress_before=progress_before,
            progress_after=progress_after,
            mastered_in_session=mastered_in_session
        )

    async def _generate_ai_summary(
        self,
        conversation_text: str,
        character_id: str,
        skills_practiced: List[SkillProgress],
        academic_snapshot: Optional[AcademicSnapshot]
    ) -> tuple[str, List[KeyMoment]]:
        """Use Claude to generate parent-friendly summary and extract key moments."""

        # Build prompt for Claude
        prompt = f"""You are analyzing a learning conversation between a child and an AI character named {character_id}.

Generate a brief parent-friendly summary (2-3 sentences) of what the child learned and how the conversation went.

Then identify 2-3 key moments from the conversation. Key moments are:
- Breakthroughs or "aha" moments
- Interesting questions the child asked
- Creative thinking or problem-solving
- Struggles that were overcome
- Moments showing curiosity or engagement

Conversation:
{conversation_text[:4000]}  # Limit to avoid token overflow

Respond in JSON format:
{{
  "summary": "Brief 2-3 sentence summary for parents",
  "key_moments": [
    {{
      "type": "insight|achievement|question|struggle",
      "description": "Brief description of the moment",
      "evidence": "Quote from conversation"
    }}
  ]
}}"""

        try:
            # Call Claude API for summary generation
            response = await self.client.messages.create(
                model=self.model,
                max_tokens=500,
                temperature=0.7,
                messages=[{"role": "user", "content": prompt}]
            )

            # Parse response
            if not response or not response.content or len(response.content) == 0:
                logger.warning("Empty response from Claude API for summary generation")
                raise ValueError("Empty response from Claude")
            
            content_block = response.content[0]
            if not hasattr(content_block, 'text') or not content_block.text:
                logger.warning(f"Invalid content block from Claude: {content_block}")
                raise ValueError("Invalid content block")
            
            result = json.loads(content_block.text)

            summary_text = result.get("summary", "Had a learning conversation")

            # Convert key moments to KeyMoment objects
            key_moments = []
            for moment in result.get("key_moments", [])[:3]:  # Max 3
                key_moments.append(KeyMoment(
                    timestamp=datetime.utcnow(),  # Would need actual timestamp from turn
                    type=moment.get("type", "insight"),
                    description=moment.get("description", ""),
                    evidence=moment.get("evidence", ""),
                    context=None
                ))

            return summary_text, key_moments

        except Exception as e:
            logger.error(f"Error generating AI summary: {str(e)}")
            # Fallback to basic summary
            summary_text = f"Had a conversation about "
            if academic_snapshot:
                summary_text += f"{academic_snapshot.objective_title.lower()}"
            elif skills_practiced:
                summary_text += f"practicing {skills_practiced[0].skill_name.lower()}"
            else:
                summary_text += "various topics"

            return summary_text, []

    async def _cache_summary(self, summary: SessionSummary) -> None:
        """Cache the generated summary in session_summaries collection."""
        if self.db is None:
            return

        doc = summary.model_dump()
        doc["generated_at"] = datetime.utcnow()
        doc["summary_version"] = 1

        await self.db.session_summaries.update_one(
            {"session_id": summary.session_id},
            {"$set": doc},
            upsert=True
        )
        logger.info(f"Cached summary for session {summary.session_id}")

    async def extract_key_moments(self, session_id: str) -> List[KeyMoment]:
        """Extract key moments from a session (called separately if needed)."""
        summary = await self.generate_session_summary(session_id)
        return summary.key_moments if summary else []


# Singleton instance
summary_service = SummaryService()
