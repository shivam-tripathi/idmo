"""Pydantic models for persisted entities."""
from __future__ import annotations

from datetime import datetime
from typing import Any, Dict, List, Optional

from pydantic import BaseModel, Field


class InterestGraph(BaseModel):
    core_obsessions: List[str] = Field(default_factory=list)
    current_hooks: List[str] = Field(default_factory=list)
    entry_points: List[str] = Field(default_factory=list)


class ModuleAffinities(BaseModel):
    favorite_modules: List[str] = Field(default_factory=list)
    module_success_history: List[Dict[str, Any]] = Field(default_factory=list)


class SkillLedger(BaseModel):
    active_skills: List[str] = Field(default_factory=list)
    recent_attempts: List[Dict[str, Any]] = Field(default_factory=list)
    success_rate: Dict[str, float] = Field(default_factory=dict)


class RelationshipHistory(BaseModel):
    nicknames: List[str] = Field(default_factory=list)
    shared_memories: List[str] = Field(default_factory=list)
    energy_preference: Optional[str] = None


class ChildDocument(BaseModel):
    child_id: str
    name: str = "Explorer"
    parent_id: Optional[str] = None
    age: Optional[int] = None
    created_at: datetime
    updated_at: datetime
    memory_opt_in: bool
    retention_days: int
    pii_redaction_version: int
    interest_graph: InterestGraph
    module_affinities: ModuleAffinities
    skill_ledger: SkillLedger
    relationship_history: RelationshipHistory
    active_track_ids: List[str] = Field(default_factory=list, description="Active track assignment IDs")


class SessionDocument(BaseModel):
    session_id: str
    child_id: str
    created_at: datetime
    last_message_at: datetime
    status: str
    summary: Optional[str] = None
    active_skills_snapshot: List[str] = Field(default_factory=list)
    module_context: Optional[Dict[str, Any]] = None
    academic_context_snapshot: Optional[Dict[str, Any]] = Field(
        None,
        description="Academic track context at session start: track_id, objective_id, objective_title"
    )


class TurnIO(BaseModel):
    text_redacted: Optional[str] = None
    text_hash: Optional[str] = None


class TurnTimestamps(BaseModel):
    input_received: datetime
    first_token_at: Optional[datetime] = None
    completed_at: Optional[datetime] = None


class TurnDocument(BaseModel):
    message_id: str
    session_id: str
    child_id: str
    created_at: datetime
    input: TurnIO
    output: Optional[TurnIO] = None
    final: bool
    timestamps: TurnTimestamps
    meta: Dict[str, Any] = Field(default_factory=dict)
    redaction_version: int = 1


class TurnsResponse(BaseModel):
    session_id: str
    turns: List[TurnDocument]


class AssessmentDocument(BaseModel):
    child_id: str
    session_id: str
    message_id: str
    skill_id: Optional[str] = None
    skill_name: Optional[str] = None
    confidence: float = 0.0
    context: Optional[str] = None
    label: str = "pending"
    created_at: datetime
