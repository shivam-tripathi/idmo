"""Service for managing parent notifications and digests."""
from __future__ import annotations

import uuid
from datetime import datetime
from typing import List, Optional

from motor.motor_asyncio import AsyncIOMotorDatabase

from app.schemas.analytics import Notification, NotificationPreferences
from app.logger import get_logger

logger = get_logger(__name__)


class NotificationService:
    """Manage parent notifications and preferences."""

    def __init__(self, db: Optional[AsyncIOMotorDatabase] = None):
        self.db = db

    # ── Notification Preferences ───────────────────────────────────

    async def get_preferences(self, parent_id: str) -> Optional[NotificationPreferences]:
        """Get notification preferences for a parent."""
        if self.db is None:
            return None

        prefs = await self.db.notification_preferences.find_one({"parent_id": parent_id})
        if prefs:
            prefs.pop("_id", None)
            return NotificationPreferences(**prefs)

        # Return defaults if not found
        return NotificationPreferences(parent_id=parent_id)

    async def update_preferences(
        self,
        parent_id: str,
        preferences: NotificationPreferences
    ) -> NotificationPreferences:
        """Update notification preferences."""
        if self.db is None:
            return preferences

        doc = preferences.model_dump()

        await self.db.notification_preferences.update_one(
            {"parent_id": parent_id},
            {"$set": doc},
            upsert=True
        )

        logger.info(f"Updated notification preferences for parent {parent_id}")
        return preferences

    # ── Notification Management ────────────────────────────────────

    async def create_notification(
        self,
        parent_id: str,
        child_id: str,
        notification_type: str,
        title: str,
        body: str,
        data: dict = None,
        action_url: str = None
    ) -> Notification:
        """Create a new notification."""
        if self.db is None:
            raise Exception("Database not configured")

        notification = Notification(
            notification_id=str(uuid.uuid4()),
            parent_id=parent_id,
            child_id=child_id,
            type=notification_type,
            title=title,
            body=body,
            data=data or {},
            sent_at=datetime.utcnow(),
            action_url=action_url
        )

        await self.db.notifications.insert_one(notification.model_dump())
        logger.info(f"Created notification {notification.notification_id} for parent {parent_id}")

        return notification

    async def get_notifications(
        self,
        parent_id: str,
        child_id: Optional[str] = None,
        limit: int = 50,
        unread_only: bool = False
    ) -> List[Notification]:
        """Get notifications for a parent."""
        if self.db is None:
            return []

        query = {"parent_id": parent_id}
        if child_id:
            query["child_id"] = child_id
        if unread_only:
            query["read_at"] = None

        cursor = self.db.notifications.find(query).sort("sent_at", -1).limit(limit)
        notifications = await cursor.to_list(limit)

        result = []
        for notif in notifications:
            notif.pop("_id", None)
            result.append(Notification(**notif))

        return result

    async def mark_read(self, notification_id: str) -> Optional[Notification]:
        """Mark a notification as read."""
        if self.db is None:
            return None

        await self.db.notifications.update_one(
            {"notification_id": notification_id},
            {"$set": {"read_at": datetime.utcnow()}}
        )

        notif = await self.db.notifications.find_one({"notification_id": notification_id})
        if notif:
            notif.pop("_id", None)
            return Notification(**notif)

        return None

    async def get_unread_count(self, parent_id: str, child_id: Optional[str] = None) -> int:
        """Get count of unread notifications."""
        if self.db is None:
            return 0

        query = {
            "parent_id": parent_id,
            "read_at": None
        }
        if child_id:
            query["child_id"] = child_id
        return await self.db.notifications.count_documents(query)

    async def _get_parent_id(self, child_id: str) -> Optional[str]:
        """Helper to get parent_id from child_id."""
        if self.db is None:
            return None
        
        child = await self.db.children.find_one({"child_id": child_id})
        if child:
            return child.get("parent_id")
        return None

    # ── Notification Triggers ──────────────────────────────────────

    async def send_daily_summary_notification(
        self,
        parent_id: str,
        child_id: str,
        session_count: int,
        highlights: List[str]
    ) -> None:
        """Send daily summary notification."""
        prefs = await self.get_preferences(parent_id)
        if not prefs or not prefs.daily_summary:
            return

        # Get child name for better notification body
        child_name = "Your child"
        if self.db is not None:
            child = await self.db.children.find_one({"child_id": child_id})
            if child:
                child_name = child.get("name", "Your child")

        title = f"Today's learning summary"
        
        if session_count == 1:
            body = f"{child_name} completed a focused session today."
        else:
            body = f"{child_name} completed {session_count} focused sessions today."
            
        if highlights:
            # Clean up highlight description if it's too long or has period
            highlight = highlights[0].strip()
            if highlight.endswith('.'):
                highlight = highlight[:-1]
            body += f" They practiced {highlight.lower()}."

        await self.create_notification(
            parent_id=parent_id,
            child_id=child_id,
            notification_type="daily_summary",
            title=title,
            body=body,
            data={"session_count": session_count, "highlights": highlights},
            action_url=f"/children/{child_id}/daily-summary"
        )

    async def send_weekly_digest_notification(
        self,
        parent_id: str,
        child_id: str,
        week: str,
        wins_count: int
    ) -> None:
        """Send weekly digest notification."""
        prefs = await self.get_preferences(parent_id)
        if not prefs or not prefs.weekly_digest:
            return

        # Get child name
        child_name = "Your child"
        if self.db is not None:
            child = await self.db.children.find_one({"child_id": child_id})
            if child:
                child_name = child.get("name", "Your child")

        title = f"Weekly learning report - {week}"
        
        if wins_count == 0:
            body = f"View {child_name}'s learning activity for the week of {week}."
        elif wins_count == 1:
            body = f"{child_name} had a learning win this week!"
        else:
            body = f"{child_name} had {wins_count} learning wins this week!"

        await self.create_notification(
            parent_id=parent_id,
            child_id=child_id,
            notification_type="weekly_digest",
            title=title,
            body=body,
            data={"week": week, "wins_count": wins_count},
            action_url=f"/children/{child_id}/weekly-report?week={week}"
        )

    async def send_milestone_alert(
        self,
        parent_id: str,
        child_id: str,
        milestone_type: str,
        description: str
    ) -> None:
        """Send milestone achievement alert."""
        prefs = await self.get_preferences(parent_id)
        if not prefs or not prefs.milestone_alerts:
            return

        title = "New milestone! 🎉"
        body = description

        await self.create_notification(
            parent_id=parent_id,
            child_id=child_id,
            notification_type="milestone",
            title=title,
            body=body,
            data={"milestone_type": milestone_type},
            action_url=f"/children/{child_id}/progress"
        )

    async def send_misconception_alert(
        self,
        parent_id: str,
        child_id: str,
        misconception_id: str,
        description: str
    ) -> None:
        """Send misconception alert."""
        prefs = await self.get_preferences(parent_id)
        if not prefs or not prefs.misconception_alerts:
            return

        title = "Learning challenge detected"
        body = description

        await self.create_notification(
            parent_id=parent_id,
            child_id=child_id,
            notification_type="misconception",
            title=title,
            body=body,
            data={"misconception_id": misconception_id},
            action_url=f"/children/{child_id}/misconceptions/{misconception_id}"
        )


# Singleton instance
notification_service = NotificationService()
