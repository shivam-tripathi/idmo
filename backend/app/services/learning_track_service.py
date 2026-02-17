"""Service for managing learning tracks and track assignments."""
from __future__ import annotations

import uuid
from datetime import datetime
from typing import List, Optional, Dict, Any

from motor.motor_asyncio import AsyncIOMotorDatabase

from app.schemas.learning_track import (
    LearningTrack,
    TrackAssignment,
    ObjectiveProgress,
    LearningObjective,
)
from app.logger import get_logger

logger = get_logger(__name__)


class LearningTrackService:
    """Manages learning tracks (Layer 2 - Academic Skills)."""

    def __init__(self, db: Optional[AsyncIOMotorDatabase] = None):
        self.db = db

    # ── Admin CRUD ──────────────────────────────────────────────────

    async def create_track(self, data: dict) -> LearningTrack:
        """Create a new learning track (admin only)."""
        if self.db is None:
            raise RuntimeError("Database not configured")

        track_id = str(uuid.uuid4())
        total_objectives = len(data.get("objectives", []))

        track_data = {
            **data,
            "track_id": track_id,
            "total_objectives": total_objectives,
            "is_active": True,
            "created_by": data.get("created_by", "system"),
            "created_at": datetime.utcnow(),
            "updated_at": datetime.utcnow(),
            "deleted_at": None,
        }

        track = LearningTrack(**track_data)
        await self.db.learning_tracks.insert_one(track.model_dump(mode="json"))

        logger.info(f"Created track: {track.slug} ({track_id})")
        return track

    async def get_all_tracks(
        self, filters: Optional[Dict[str, Any]] = None, include_inactive: bool = False
    ) -> List[LearningTrack]:
        """Get all tracks with optional filters (admin)."""
        if self.db is None:
            return []

        query: Dict[str, Any] = {}
        if not include_inactive:
            query["is_active"] = True

        if filters:
            if "subject" in filters:
                query["subject"] = filters["subject"]
            if "board" in filters:
                query["board"] = filters["board"]
            if "age" in filters:
                age = filters["age"]
                query["age_range.0"] = {"$lte": age}
                query["age_range.1"] = {"$gte": age}

        docs = await self.db.learning_tracks.find(query).sort("created_at", -1).to_list(None)
        cleaned = []
        for doc in docs:
            doc.pop("_id", None)
            cleaned.append(LearningTrack(**doc))
        return cleaned

    async def get_track(self, track_id: str, include_inactive: bool = False) -> Optional[LearningTrack]:
        """Get track by ID."""
        if self.db is None:
            return None

        query = {"track_id": track_id}
        if not include_inactive:
            query["is_active"] = True

        doc = await self.db.learning_tracks.find_one(query)
        if doc:
            doc.pop("_id", None)
            return LearningTrack(**doc)
        return None

    async def get_track_by_slug(self, slug: str) -> Optional[LearningTrack]:
        """Get track by slug."""
        if self.db is None:
            return None

        doc = await self.db.learning_tracks.find_one({"slug": slug, "is_active": True})
        if doc:
            doc.pop("_id", None)
            return LearningTrack(**doc)
        return None

    async def update_track(self, track_id: str, data: dict, include_inactive: bool = False) -> Optional[LearningTrack]:
        """Update an existing track (admin only)."""
        if self.db is None:
            return None

        # If objectives updated, recalculate total_objectives
        if "objectives" in data:
            data["total_objectives"] = len(data["objectives"])

        data["updated_at"] = datetime.utcnow()

        query = {"track_id": track_id}
        if not include_inactive:
            query["is_active"] = True

        result = await self.db.learning_tracks.find_one_and_update(
            query,
            {"$set": data},
            return_document=True,
        )

        if result:
            logger.info(f"Updated track: {track_id}")
            result.pop("_id", None)
            return LearningTrack(**result)
        return None

    async def delete_track(self, track_id: str) -> bool:
        """Soft delete a track (admin only)."""
        if self.db is None:
            return False

        result = await self.db.learning_tracks.find_one_and_update(
            {"track_id": track_id},
            {
                "$set": {
                    "is_active": False,
                    "deleted_at": datetime.utcnow(),
                    "updated_at": datetime.utcnow(),
                }
            },
            return_document=True,
        )

        if result:
            logger.info(f"Deleted track: {track_id}")
            return True
        return False

    # ── Parent Track Assignment ─────────────────────────────────────

    async def assign_track(self, child_id: str, track_id: str, parent_id: str) -> TrackAssignment:
        """Assign a track to a child (parent operation)."""
        if self.db is None:
            raise RuntimeError("Database not configured")

        # Verify track exists
        track = await self.get_track(track_id)
        if not track:
            raise ValueError(f"Track not found: {track_id}")

        # Check if already assigned and active/paused
        existing = await self.db.track_assignments.find_one(
            {
                "child_id": child_id,
                "track_id": track_id,
                "status": {"$in": ["active", "paused"]},
            }
        )
        if existing:
            raise ValueError(f"Track is already active or paused for this child")

        assignment_id = str(uuid.uuid4())

        # Initialize progress for all objectives
        objective_progress = []
        for obj in track.objectives:
            objective_progress.append(
                ObjectiveProgress(
                    objective_id=obj.objective_id,
                    status="not_started",
                    attempts=0,
                    correct_attempts=0,
                ).model_dump(mode="json")
            )

        # Set first objective as current
        current_objective_id = track.objectives[0].objective_id if track.objectives else None

        assignment_data = {
            "assignment_id": assignment_id,
            "child_id": child_id,
            "track_id": track_id,
            "assigned_by": parent_id,
            "status": "active",
            "current_objective_id": current_objective_id,
            "objective_progress": objective_progress,
            "started_at": datetime.utcnow(),
            "paused_at": None,
            "completed_at": None,
            "updated_at": datetime.utcnow(),
        }

        assignment = TrackAssignment(**assignment_data)
        await self.db.track_assignments.insert_one(assignment.model_dump(mode="json"))

        # Add to child's active_track_ids
        await self.db.children.update_one(
            {"child_id": child_id}, {"$addToSet": {"active_track_ids": assignment_id}}
        )

        logger.info(f"Assigned track {track_id} to child {child_id} (assignment: {assignment_id})")
        return assignment

    async def get_assignments(
        self, child_id: str, status: Optional[str] = None
    ) -> List[TrackAssignment]:
        """Get track assignments for a child."""
        if self.db is None:
            return []

        query: Dict[str, Any] = {"child_id": child_id}
        if status:
            query["status"] = status

        docs = await self.db.track_assignments.find(query).sort("started_at", -1).to_list(None)
        cleaned = []
        for doc in docs:
            doc.pop("_id", None)
            cleaned.append(TrackAssignment(**doc))
        return cleaned

    async def get_assignment(self, assignment_id: str) -> Optional[TrackAssignment]:
        """Get a specific assignment by ID."""
        if self.db is None:
            return None

        doc = await self.db.track_assignments.find_one({"assignment_id": assignment_id})
        if doc:
            doc.pop("_id", None)
            return TrackAssignment(**doc)
        return None

    async def update_assignment_status(self, assignment_id: str, status: str) -> TrackAssignment:
        """Update assignment status (parent: pause/resume/abandon)."""
        if self.db is None:
            raise RuntimeError("Database not configured")

        if status not in ["active", "paused", "abandoned"]:
            raise ValueError(f"Invalid status: {status}")

        update_data: Dict[str, Any] = {"status": status, "updated_at": datetime.utcnow()}

        if status == "paused":
            update_data["paused_at"] = datetime.utcnow()
        elif status == "active":
            update_data["paused_at"] = None

        result = await self.db.track_assignments.find_one_and_update(
            {"assignment_id": assignment_id},
            {"$set": update_data},
            return_document=True,
        )

        if not result:
            raise ValueError(f"Assignment not found: {assignment_id}")

        logger.info(f"Updated assignment {assignment_id} status to {status}")
        return TrackAssignment(**result)

    async def abandon_assignment(self, assignment_id: str) -> bool:
        """Abandon a track assignment (parent operation)."""
        if self.db is None:
            return False

        assignment = await self.get_assignment(assignment_id)
        if not assignment:
            return False

        # Set status to abandoned
        await self.update_assignment_status(assignment_id, "abandoned")

        # Remove from child's active_track_ids
        await self.db.children.update_one(
            {"child_id": assignment.child_id},
            {"$pull": {"active_track_ids": assignment_id}},
        )

        logger.info(f"Abandoned assignment {assignment_id}")
        return True

    # ── Agent Context ───────────────────────────────────────────────

    async def get_current_academic_context(self, child_id: str) -> Optional[Dict[str, Any]]:
        """Get current academic context for agent prompt (Layer 2).

        Returns:
            Dict with track info, current objective, progress, or None if no active tracks.
        """
        if self.db is None:
            return None

        # Get first active assignment
        assignments = await self.get_assignments(child_id, status="active")
        if not assignments:
            return None

        assignment = assignments[0]  # Use first active track

        # Get track details
        track = await self.get_track(assignment.track_id)
        if not track or not assignment.current_objective_id:
            return None

        # Find current objective
        current_obj = None
        for obj in track.objectives:
            if obj.objective_id == assignment.current_objective_id:
                current_obj = obj
                break

        if not current_obj:
            return None

        # Get progress for current objective
        obj_progress = None
        for prog in assignment.objective_progress:
            if prog.objective_id == assignment.current_objective_id:
                obj_progress = prog
                break

        if not obj_progress:
            return None

        # Calculate how many correct attempts needed for mastery (3 in a row or 5 total)
        needed_correct = 3  # Conservative: 3 consecutive correct

        return {
            "track_id": track.track_id,
            "track_title": track.title,
            "objective_id": current_obj.objective_id,
            "objective_title": current_obj.title,
            "concept": current_obj.concept,
            "assessment_criteria": current_obj.assessment_criteria,
            "difficulty": current_obj.difficulty,
            "hints": current_obj.hints,
            "attempts": obj_progress.attempts,
            "correct_attempts": obj_progress.correct_attempts,
            "needed_correct": needed_correct,
        }

    # ── Progress Management ─────────────────────────────────────────

    async def record_academic_assessment(
        self, assignment_id: str, objective_id: str, is_correct: bool, evidence: str
    ) -> None:
        """Record an academic assessment and update progress."""
        if self.db is None:
            return

        assignment = await self.get_assignment(assignment_id)
        if not assignment:
            logger.error(f"Assignment not found: {assignment_id}")
            return

        # Find objective progress
        obj_idx = None
        for idx, prog in enumerate(assignment.objective_progress):
            if prog.objective_id == objective_id:
                obj_idx = idx
                break

        if obj_idx is None:
            logger.error(f"Objective {objective_id} not found in assignment {assignment_id}")
            return

        # Update progress
        obj_progress = assignment.objective_progress[obj_idx]
        obj_progress.attempts += 1
        if is_correct:
            obj_progress.correct_attempts += 1

        obj_progress.last_attempted_at = datetime.utcnow()

        # Update status
        if obj_progress.status == "not_started":
            obj_progress.status = "in_progress"

        # Check mastery threshold: 3 correct in a row OR 5 total correct
        mastered = False
        if obj_progress.correct_attempts >= 5:
            mastered = True
        # TODO: Add logic for "3 consecutive correct" (requires tracking recent attempts)

        if mastered and obj_progress.status != "mastered":
            obj_progress.status = "mastered"
            obj_progress.mastered_at = datetime.utcnow()

            # Trigger notification for mastery
            try:
                from app.services.notification_service import notification_service
                parent_id = await notification_service._get_parent_id(assignment.child_id)
                if parent_id:
                    # Find objective title
                    obj_title = objective_id
                    track = await self.get_track(assignment.track_id)
                    if track:
                        for obj in track.objectives:
                            if obj.objective_id == objective_id:
                                obj_title = obj.title
                                break
                    
                    await notification_service.send_milestone_alert(
                        parent_id=parent_id,
                        child_id=assignment.child_id,
                        milestone_type="objective_mastered",
                        description=f"Great news! Your child mastered: {obj_title}"
                    )
            except Exception as e:
                logger.error(f"Error triggering mastery notification: {str(e)}")

            # Advance to next objective
            await self._advance_to_next_objective(assignment, objective_id)

        # Persist update
        await self.db.track_assignments.update_one(
            {"assignment_id": assignment_id},
            {
                "$set": {
                    f"objective_progress.{obj_idx}": obj_progress.model_dump(mode="json"),
                    "updated_at": datetime.utcnow(),
                }
            },
        )

        logger.info(
            f"Recorded assessment for {assignment_id}/{objective_id}: "
            f"correct={is_correct}, attempts={obj_progress.attempts}, mastered={mastered}"
        )

    async def _advance_to_next_objective(
        self, assignment: TrackAssignment, completed_objective_id: str
    ) -> None:
        """Advance to the next objective after mastering current one."""
        track = await self.get_track(assignment.track_id)
        if not track:
            return

        # Find current objective index
        current_idx = None
        for idx, obj in enumerate(track.objectives):
            if obj.objective_id == completed_objective_id:
                current_idx = idx
                break

        if current_idx is None:
            return

        # Check if there's a next objective
        if current_idx + 1 < len(track.objectives):
            next_obj = track.objectives[current_idx + 1]

            # Update current_objective_id
            await self.db.track_assignments.update_one(
                {"assignment_id": assignment.assignment_id},
                {"$set": {"current_objective_id": next_obj.objective_id}},
            )

            logger.info(
                f"Advanced assignment {assignment.assignment_id} to objective {next_obj.objective_id}"
            )
        else:
            # All objectives completed!
            await self.db.track_assignments.update_one(
                {"assignment_id": assignment.assignment_id},
                {
                    "$set": {
                        "status": "completed",
                        "completed_at": datetime.utcnow(),
                        "current_objective_id": None,
                    }
                },
            )

            # Trigger notification for track completion
            try:
                from app.services.notification_service import notification_service
                parent_id = await notification_service._get_parent_id(assignment.child_id)
                if parent_id:
                    track_title = "a learning track"
                    track = await self.get_track(assignment.track_id)
                    if track:
                        track_title = track.title
                    
                    await notification_service.send_milestone_alert(
                        parent_id=parent_id,
                        child_id=assignment.child_id,
                        milestone_type="track_completed",
                        description=f"Congratulations! Your child completed the {track_title} track! 🎓"
                    )
            except Exception as e:
                logger.error(f"Error triggering track completion notification: {str(e)}")

            # Remove from child's active tracks
            await self.db.children.update_one(
                {"child_id": assignment.child_id},
                {"$pull": {"active_track_ids": assignment.assignment_id}},
            )

            logger.info(f"Completed track assignment {assignment.assignment_id}")


# Singleton instance
learning_track_service = LearningTrackService()
