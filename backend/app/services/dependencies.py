"""Shared service dependencies for API routes."""
from __future__ import annotations

from functools import lru_cache

from fastapi import HTTPException, status

from app.config import get_settings
from app.db.mongo import get_db
from app.services.orchestration import (
    OrchestrationService,
    build_orchestration_service,
)
from app.services.persistence_service import PersistenceService
from app.services.safety_service import SafetyService


@lru_cache(maxsize=1)
def get_safety_service() -> SafetyService:
    return SafetyService()


@lru_cache(maxsize=1)
def get_orchestration_service() -> OrchestrationService:
    settings = get_settings()
    return build_orchestration_service(settings, get_safety_service())


@lru_cache(maxsize=1)
def get_claude_service() -> OrchestrationService:
    return get_orchestration_service()


def get_persistence_service() -> PersistenceService:
    db = get_db()
    if db is None:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="MongoDB not configured",
        )
    return PersistenceService(db)
