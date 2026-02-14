"""Shared service dependencies for API routes."""
from __future__ import annotations

from functools import lru_cache
from typing import Optional

from app.config import get_settings
from app.db.mongo import get_db
from app.services.claude_service import ClaudeService
from app.services.persistence_service import PersistenceService
from app.services.safety_service import SafetyService


@lru_cache(maxsize=1)
def get_safety_service() -> SafetyService:
    return SafetyService()


@lru_cache(maxsize=1)
def get_claude_service() -> ClaudeService:
    settings = get_settings()
    return ClaudeService(settings, get_safety_service())


def get_persistence_service() -> Optional[PersistenceService]:
    db = get_db()
    return PersistenceService(db) if db is not None else None
