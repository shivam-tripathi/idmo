"""Misconception tracking and management service."""
from __future__ import annotations

import uuid
from datetime import datetime
from typing import List, Optional

from motor.motor_asyncio import AsyncIOMotorDatabase

from app.schemas.analytics import (
    Misconception,
    ConversationSnippet,
    ConversationTurn,
    AgentCorrection,
)
from app.logger import get_logger

logger = get_logger(__name__)


class MisconceptionService:
    """Track and manage learning misconceptions."""

    def __init__(self, db: Optional[AsyncIOMotorDatabase] = None):
        self.db = db

    async def record_misconception(
        self,
        child_id: str,
        track_id: str,
        objective_id: str,
        description: str,
        evidence: ConversationSnippet,
        agent_correction: AgentCorrection,
    ) -> Misconception:
        """Record a new misconception detected in conversation."""
        if self.db is None:
            raise RuntimeError("Database not configured")

        misconception_id = str(uuid.uuid4())

        misconception = Misconception(
            id=misconception_id,
            child_id=child_id,
            track_id=track_id,
            objective_id=objective_id,
            detected_at=datetime.utcnow(),
            description=description,
            evidence=evidence,
            agent_correction=agent_correction,
            status="unreviewed",
            parent_notes=None,
            reviewed_at=None,
            resolution_date=None
        )

        await self.db.misconceptions.insert_one(misconception.model_dump(mode="json"))

        logger.info(
            f"Recorded misconception: child={child_id}, track={track_id}, "
            f"obj={objective_id}, desc={description}"
        )

        # Trigger notification
        try:
            from app.services.notification_service import notification_service
            parent_id = await notification_service._get_parent_id(child_id)
            if parent_id:
                await notification_service.send_misconception_alert(
                    parent_id=parent_id,
                    child_id=child_id,
                    misconception_id=misconception_id,
                    description=description
                )
        except Exception as e:
            logger.error(f"Error triggering misconception notification: {str(e)}")

        return misconception

    async def get_misconceptions(
        self,
        child_id: str,
        status: Optional[str] = None,
        track_id: Optional[str] = None,
        limit: int = 50
    ) -> List[Misconception]:
        """Get misconceptions for a child."""
        if self.db is None:
            return []

        query = {"child_id": child_id}
        if status:
            query["status"] = status
        if track_id:
            query["track_id"] = track_id

        docs = await self.db.misconceptions.find(query).sort("detected_at", -1).limit(limit).to_list(limit)

        misconceptions = []
        for doc in docs:
            doc.pop("_id", None)
            misconceptions.append(Misconception(**doc))

        return misconceptions

    async def get_misconception(self, misconception_id: str) -> Optional[Misconception]:
        """Get a specific misconception by ID."""
        if self.db is None:
            return None

        doc = await self.db.misconceptions.find_one({"id": misconception_id})
        if doc:
            doc.pop("_id", None)
            return Misconception(**doc)

        return None

    async def mark_reviewed(
        self,
        misconception_id: str,
        parent_notes: Optional[str] = None
    ) -> Optional[Misconception]:
        """Mark a misconception as reviewed by parent."""
        if self.db is None:
            return None

        update_data = {
            "status": "reviewed",
            "reviewed_at": datetime.utcnow()
        }
        if parent_notes:
            update_data["parent_notes"] = parent_notes

        result = await self.db.misconceptions.find_one_and_update(
            {"id": misconception_id},
            {"$set": update_data},
            return_document=True
        )

        if result:
            result.pop("_id", None)
            logger.info(f"Marked misconception {misconception_id} as reviewed")
            return Misconception(**result)

        return None

    async def mark_resolved(self, misconception_id: str) -> Optional[Misconception]:
        """Mark a misconception as resolved (child demonstrated understanding)."""
        if self.db is None:
            return None

        result = await self.db.misconceptions.find_one_and_update(
            {"id": misconception_id},
            {
                "$set": {
                    "status": "resolved",
                    "resolution_date": datetime.utcnow()
                }
            },
            return_document=True
        )

        if result:
            result.pop("_id", None)
            logger.info(f"Marked misconception {misconception_id} as resolved")
            return Misconception(**result)

        return None

    async def get_unreviewed_count(self, child_id: str) -> int:
        """Get count of unreviewed misconceptions."""
        if self.db is None:
            return 0

        return await self.db.misconceptions.count_documents({
            "child_id": child_id,
            "status": "unreviewed"
        })

    async def get_common_misconceptions(self, track_id: str, limit: int = 10) -> List[dict]:
        """Get most common misconceptions for a track (aggregated)."""
        if self.db is None:
            return []

        # Aggregate by description
        pipeline = [
            {"$match": {"track_id": track_id}},
            {
                "$group": {
                    "_id": "$description",
                    "count": {"$sum": 1},
                    "example": {"$first": "$evidence"}
                }
            },
            {"$sort": {"count": -1}},
            {"$limit": limit}
        ]

        results = await self.db.misconceptions.aggregate(pipeline).to_list(limit)

        common = []
        for result in results:
            common.append({
                "description": result["_id"],
                "frequency": result["count"],
                "example": result.get("example")
            })

        return common


# Singleton instance
misconception_service = MisconceptionService()
