"""MongoDB connection and index management."""
from __future__ import annotations

from datetime import datetime, timedelta
from typing import Optional

from motor.motor_asyncio import AsyncIOMotorClient, AsyncIOMotorDatabase

from app.config import get_settings
from app.logger import get_logger

logger = get_logger(__name__)

_client: Optional[AsyncIOMotorClient] = None
_db: Optional[AsyncIOMotorDatabase] = None


def get_db() -> Optional[AsyncIOMotorDatabase]:
    return _db


async def connect_mongo() -> Optional[AsyncIOMotorDatabase]:
    settings = get_settings()
    if not settings.mongo_enabled:
        logger.info("MongoDB disabled by configuration")
        return None

    global _client, _db
    logger.info(f"Connecting to MongoDB at {settings.mongo_uri} (db={settings.mongo_db})")
    _client = AsyncIOMotorClient(
        settings.mongo_uri,
        uuidRepresentation="standard",
        tz_aware=True,
    )
    _db = _client[settings.mongo_db]
    await ensure_indexes(_db)
    return _db


async def disconnect_mongo() -> None:
    global _client, _db
    if _client is not None:
        logger.info("Disconnecting MongoDB")
        _client.close()
    _client = None
    _db = None


async def ensure_indexes(db: AsyncIOMotorDatabase) -> None:
    # Sessions: find latest by child
    await db.sessions.create_index([("child_id", 1), ("last_message_at", -1)])
    await db.sessions.create_index([("created_at", -1)])

    # Turns: query per session
    await db.turns.create_index([("session_id", 1), ("created_at", 1)])
    await db.turns.create_index([("message_id", 1)], unique=True)

    # Assessments: query per child/skill
    await db.assessments.create_index([("child_id", 1), ("skill_id", 1), ("created_at", -1)])

    # TTL for turn retention
    await db.turns.create_index(
        [("expires_at", 1)],
        expireAfterSeconds=0,
    )

    # Parents: unique parent_id and email
    await db.parents.create_index([("parent_id", 1)], unique=True)
    await db.parents.create_index([("email", 1)], unique=True)

    # Children: unique child id + parent lookup
    await db.children.create_index([("child_id", 1)], unique=True)
    await db.children.create_index([("parent_id", 1)])

    # Characters: unique id, active filtering, name search, age-based queries
    await db.characters.create_index([("id", 1)], unique=True)
    await db.characters.create_index([("is_active", 1)])
    await db.characters.create_index([("name", 1)])
    await db.characters.create_index([("age_band_min", 1), ("age_band_max", 1)])
    await db.characters.create_index([("created_at", -1)])

    # Refresh Tokens: unique hash + TTL cleanup
    await db.refresh_tokens.create_index([("token_hash", 1)], unique=True)
    await db.refresh_tokens.create_index([("expires_at", 1)], expireAfterSeconds=0)

    # Learning Tracks: unique track_id and slug, filtering by subject/active/age
    await db.learning_tracks.create_index([("track_id", 1)], unique=True)
    await db.learning_tracks.create_index([("slug", 1)], unique=True)
    await db.learning_tracks.create_index([("subject", 1), ("is_active", 1)])
    await db.learning_tracks.create_index([("age_range", 1)])

    # Track Assignments: unique assignment_id, child+status lookup, child+track partial uniqueness
    await db.track_assignments.create_index([("assignment_id", 1)], unique=True)
    await db.track_assignments.create_index([("child_id", 1), ("status", 1)])
    
    # Partial unique index: only one active/paused assignment per child+track. 
    # Also serves as a regular index for (child_id, track_id) queries.
    await db.track_assignments.create_index(
        [("child_id", 1), ("track_id", 1)],
        unique=True,
        partialFilterExpression={"status": {"$in": ["active", "paused"]}}
    )

    # Academic Assessments: query by child+track+objective
    await db.academic_assessments.create_index([("child_id", 1), ("track_id", 1), ("objective_id", 1)])
    await db.academic_assessments.create_index([("session_id", 1)])

    # Session Summaries: unique session_id, query by child+date
    await db.session_summaries.create_index([("session_id", 1)], unique=True)
    await db.session_summaries.create_index([("child_id", 1), ("generated_at", -1)])

    # Misconceptions: unique id, query by child+status+detected_at
    await db.misconceptions.create_index([("id", 1)], unique=True)
    await db.misconceptions.create_index([("child_id", 1), ("status", 1)])
    await db.misconceptions.create_index([("child_id", 1), ("detected_at", -1)])
    await db.misconceptions.create_index([("track_id", 1), ("objective_id", 1)])

    # Weekly Reports: unique report_id, query by child+week
    await db.weekly_reports.create_index([("report_id", 1)], unique=True)
    await db.weekly_reports.create_index([("child_id", 1), ("week", -1)])

    # Notifications: unique notification_id, query by parent+sent_at
    await db.notifications.create_index([("notification_id", 1)], unique=True)
    await db.notifications.create_index([("parent_id", 1), ("sent_at", -1)])
    await db.notifications.create_index([("parent_id", 1), ("read_at", 1)])

    # Notification Preferences: unique parent_id
    await db.notification_preferences.create_index([("parent_id", 1)], unique=True)

    logger.info("Character seeding is managed externally")
