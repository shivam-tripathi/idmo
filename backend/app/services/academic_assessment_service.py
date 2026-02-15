"""Service for processing academic assessments (Layer 2)."""
from __future__ import annotations

import uuid
from datetime import datetime
from typing import Optional

from motor.motor_asyncio import AsyncIOMotorDatabase

from app.schemas.structured_outputs import AcademicAttempt
from app.schemas.analytics import ConversationSnippet, ConversationTurn, AgentCorrection
from app.services.learning_track_service import learning_track_service
from app.services.misconception_service import misconception_service
from app.logger import get_logger

logger = get_logger(__name__)


class AcademicAssessmentService:
    """Processes academic correctness assessments and updates objective progress."""

    def __init__(self, db: Optional[AsyncIOMotorDatabase] = None):
        self.db = db
        self.track_service = learning_track_service

    async def process_academic_assessment(
        self,
        child_id: str,
        session_id: str,
        message_id: str,
        academic_attempt: AcademicAttempt,
    ) -> None:
        """Process an academic assessment from agent response.

        Flow:
        1. Persist assessment to academic_assessments collection
        2. Find active assignment for this track
        3. Update ObjectiveProgress
        4. Check mastery threshold
        5. Advance objective if mastered
        6. Complete assignment if all objectives done
        """
        if self.db is None:
            logger.warning("Database not configured, skipping academic assessment persistence")
            return

        assessment_id = str(uuid.uuid4())

        # 1. Persist assessment
        assessment_doc = {
            "id": assessment_id,
            "child_id": child_id,
            "session_id": session_id,
            "message_id": message_id,
            "track_id": academic_attempt.track_id,
            "objective_id": academic_attempt.objective_id,
            "is_correct": academic_attempt.is_correct,
            "partial_credit": academic_attempt.partial_credit,
            "confidence": academic_attempt.confidence,
            "evidence": academic_attempt.evidence,
            "reasoning": academic_attempt.evidence,  # Use evidence as reasoning
            "misconception_detected": academic_attempt.misconception,
            "created_at": datetime.utcnow(),
        }

        await self.db.academic_assessments.insert_one(assessment_doc)

        logger.info(
            f"Persisted academic assessment: child={child_id}, "
            f"track={academic_attempt.track_id}, obj={academic_attempt.objective_id}, "
            f"correct={academic_attempt.is_correct}"
        )

        # 2. Find active assignment for this track
        assignments = await self.track_service.get_assignments(child_id, status="active")
        assignment = None
        for asg in assignments:
            if asg.track_id == academic_attempt.track_id:
                assignment = asg
                break

        if not assignment:
            logger.warning(
                f"No active assignment found for child={child_id}, track={academic_attempt.track_id}"
            )
            return

        # 3. Update objective progress via track service
        await self.track_service.record_academic_assessment(
            assignment_id=assignment.assignment_id,
            objective_id=academic_attempt.objective_id,
            is_correct=academic_attempt.is_correct,
            evidence=academic_attempt.evidence,
        )

        # 4. Record misconception if incorrect and detected
        if not academic_attempt.is_correct and academic_attempt.misconception:
            try:
                # Get conversation context for evidence
                turns = await self.db.turns.find(
                    {"session_id": session_id}
                ).sort("created_at", -1).limit(4).to_list(4)

                # Build conversation snippet
                conversation_turns = []
                for turn in reversed(turns):
                    if turn.get("input", {}).get("text_redacted"):
                        conversation_turns.append(ConversationTurn(
                            role="user",
                            content=turn["input"]["text_redacted"],
                            timestamp=turn["created_at"]
                        ))
                    if turn.get("output", {}).get("text_redacted"):
                        conversation_turns.append(ConversationTurn(
                            role="assistant",
                            content=turn["output"]["text_redacted"],
                            timestamp=turn.get("timestamps", {}).get("completed_at", turn["created_at"])
                        ))

                snippet = ConversationSnippet(
                    session_id=session_id,
                    turns=conversation_turns[-4:],  # Last 2 exchanges
                    context=academic_attempt.evidence
                )

                # Infer correction approach from evidence
                correction = AgentCorrection(
                    approach="scaffolding",  # Default, could be smarter
                    explanation=academic_attempt.evidence,
                    effectiveness=None
                )

                await misconception_service.record_misconception(
                    child_id=child_id,
                    track_id=academic_attempt.track_id,
                    objective_id=academic_attempt.objective_id,
                    description=academic_attempt.misconception,
                    evidence=snippet,
                    agent_correction=correction
                )
            except Exception as e:
                logger.error(f"Error recording misconception: {str(e)}")

    async def get_recent_assessments(
        self, child_id: str, track_id: Optional[str] = None, limit: int = 20
    ) -> list:
        """Get recent academic assessments for a child."""
        if self.db is None:
            return []

        query = {"child_id": child_id}
        if track_id:
            query["track_id"] = track_id

        cursor = (
            self.db.academic_assessments.find(query)
            .sort("created_at", -1)
            .limit(limit)
        )
        return await cursor.to_list(length=limit)


# Singleton instance
academic_assessment_service = AcademicAssessmentService()
