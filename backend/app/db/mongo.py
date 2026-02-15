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
    _client = AsyncIOMotorClient(settings.mongo_uri, uuidRepresentation="standard")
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

    logger.info("Character seeding is managed externally")
