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
from app.services.llm_interface import BaseLLMService
from app.services.claude_service import ClaudeService
from app.services.google_adk_service import GoogleADKService
from app.services.persistence_service import PersistenceService
from app.services.safety_service import SafetyService
from app.services.assessment_service import AssessmentService
from app.services.learning_track_service import learning_track_service
from app.services.academic_assessment_service import academic_assessment_service
from app.services.module_router_service import ModuleRouterService
from app.services.skill_injector_service import SkillInjectorService


@lru_cache(maxsize=1)
def get_safety_service() -> SafetyService:
    return SafetyService()


@lru_cache(maxsize=1)
def get_llm_service() -> BaseLLMService:
    """Get the active LLM service based on configuration."""
    settings = get_settings()
    backend = settings.orchestration_backend.lower().strip()
    
    if backend == "google_adk":
        return GoogleADKService(settings, get_safety_service())
    
    # Default to Claude
    return ClaudeService(settings, get_safety_service())


@lru_cache(maxsize=1)
def get_orchestration_service() -> OrchestrationService:
    settings = get_settings()
    # We use get_persistence_service directly here
    db = get_db()
    persistence = PersistenceService(db) if db is not None else None
    return build_orchestration_service(
        settings, 
        get_safety_service(),
        get_module_router_service(),
        get_skill_injector_service(),
        persistence
    )


@lru_cache(maxsize=1)
def get_claude_service() -> ClaudeService:
    settings = get_settings()
    # We want the actual ClaudeService for assessment and other internal calls
    return ClaudeService(settings, get_safety_service())


@lru_cache(maxsize=1)
def get_assessment_service() -> AssessmentService:
    settings = get_settings()
    # Circular dependency protection: use get_db here
    db = get_db()
    persistence = PersistenceService(db) if db is not None else None
    return AssessmentService(settings, get_claude_service(), persistence)


@lru_cache(maxsize=1)
def get_persistence_service() -> PersistenceService:
    db = get_db()
    if db is None:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="MongoDB not configured",
        )
    return PersistenceService(db)


@lru_cache(maxsize=1)
def get_learning_track_service():
    """Get singleton learning track service."""
    db = get_db()
    if learning_track_service.db is None and db is not None:
        learning_track_service.db = db
    return learning_track_service


@lru_cache(maxsize=1)
def get_academic_assessment_service():
    """Get singleton academic assessment service."""
    db = get_db()
    if academic_assessment_service.db is None and db is not None:
        academic_assessment_service.db = db
    return academic_assessment_service


@lru_cache(maxsize=1)
def get_module_router_service() -> ModuleRouterService:
    """Get module router service."""
    settings = get_settings()
    return ModuleRouterService(settings, get_llm_service())


@lru_cache(maxsize=1)
def get_skill_injector_service() -> SkillInjectorService:
    """Get skill injector service."""
    settings = get_settings()
    return SkillInjectorService(settings, get_llm_service())
