"""Structured output schemas for Claude Agent SDK responses."""

from enum import Enum
from typing import Optional, List, Dict, Any
from datetime import datetime
from pydantic import BaseModel, Field, field_validator


class Mode(str, Enum):
    """Conversation mode for agent response."""
    FREE_CONVERSATION = "free_conversation"
    PREPARED_MODULE = "prepared_module"
    ASSESSMENT = "assessment"
    SAFETY_REDIRECT = "safety_redirect"
    ACADEMIC_FOCUSED = "academic_focused"


class SkillAttempt(BaseModel):
    """Represents a skill injection attempt in the response."""
    skill_id: str = Field(..., description="Unique identifier for the cognitive skill")
    skill_name: str = Field(..., description="Human-readable skill name")
    context: str = Field(..., description="How the skill was embedded naturally")
    confidence: float = Field(..., ge=0.0, le=1.0, description="Confidence in skill injection (0-1)")


class SafetyFlags(BaseModel):
    """Safety monitoring flags for content filtering."""
    contains_pii: bool = Field(default=False, description="Contains personally identifiable information")
    requires_parent_notification: bool = Field(default=False, description="Needs parent alert")
    inappropriate_content: bool = Field(default=False, description="Contains inappropriate content")
    redirect_needed: bool = Field(default=False, description="Should redirect conversation")
    severity: str = Field(default="none", description="Severity: none, low, medium, high, critical")
    redirect_suggestion: Optional[str] = Field(None, description="Suggested redirect message")


class AcademicAttempt(BaseModel):
    """Academic assessment attempt (Layer 2 - correctness-based)."""
    track_id: str = Field(..., description="Track ID")
    objective_id: str = Field(..., description="Objective ID being assessed")
    is_correct: bool = Field(..., description="Whether the response was correct")
    partial_credit: float = Field(default=0.0, ge=0.0, le=1.0, description="Partial credit 0-1")
    confidence: float = Field(..., ge=0.0, le=1.0, description="Confidence in assessment")
    evidence: str = Field(..., description="Evidence supporting the assessment")
    misconception: Optional[str] = Field(None, description="Detected misconception if incorrect")


class AssessmentResult(BaseModel):
    """Result from async assessment agent."""
    skill_id: str
    skill_name: str
    assessment_category: str  # [refusal, scaffolded, independent, spontaneous, uncertain]
    score: float = Field(..., ge=0.0, le=1.0)
    confidence: float = Field(..., ge=0.0, le=1.0)
    evidence: str = Field(..., description="Evidence from conversation supporting the assessment")
    reasoning: str = Field(..., description="Reasoning behind the assessment")
    should_update_ledger: bool = Field(..., description="Whether to update skill ledger (score >= 0.7 AND confidence >= 0.7)")
    suggested_level_change: int = Field(default=0, ge=-1, le=1)
    next_steps: Optional[str] = None
    timestamp: datetime = Field(default_factory=datetime.utcnow)


class AgentResponse(BaseModel):
    """Structured response from Claude Agent SDK.
    
    This is the primary response schema that ensures type-safe
    communication between backend and Flutter frontend.
    """
    response_text: str = Field(..., description="The actual message to display to the child")
    
    # Skill tracking
    skill_attempted: Optional[SkillAttempt] = Field(
        None,
        description="Skill injection details if a skill was embedded"
    )
    
    # Child state
    energy_level: int = Field(
        ...,
        ge=1,
        le=10,
        description="Estimated energy/engagement level (1-10)"
    )
    
    # Assessment trigger
    should_assess: bool = Field(
        default=False,
        description="Whether to trigger async assessment after this turn"
    )
    
    # Safety
    safety_flags: SafetyFlags = Field(
        default_factory=SafetyFlags,
        description="Safety monitoring results"
    )
    
    # Context
    module_id: Optional[str] = Field(
        None,
        description="ID of prepared module if in prepared_module mode"
    )
    mode: Mode = Field(
        default=Mode.FREE_CONVERSATION,
        description="Current conversation mode"
    )
    
    # Metadata
    confidence: float = Field(
        default=0.9,
        ge=0.0,
        le=1.0,
        description="Overall response confidence"
    )
    active_skills: List[str] = Field(
        default_factory=list,
        description="Currently active skill IDs (max 3)"
    )

    # Academic assessment (Layer 2)
    academic_assessment: Optional[AcademicAttempt] = Field(
        None,
        description="Academic correctness assessment if academic track is active"
    )

    @field_validator("active_skills")
    @classmethod
    def validate_active_skills_count(cls, v: List[str]) -> List[str]:
        """Ensure max 3 active skills."""
        if len(v) > 3:
            raise ValueError("Maximum 3 active skills allowed")
        return v


class ChildProfile(BaseModel):
    """Child profile data structure."""
    child_id: str
    name: str = "Explorer"
    age: int = Field(..., ge=4, le=14, description="Child age must be 4-14")
    interests: List[str] = Field(default_factory=list, description="Current interests")
    skill_ledger: Dict[str, Any] = Field(
        default_factory=dict,
        description="Skill ID -> {level, attempts, last_updated}"
    )
    relationships: Dict[str, str] = Field(
        default_factory=dict,
        description="Name -> relationship (e.g., 'mom', 'best friend Sam')"
    )
    active_skills: List[str] = Field(
        default_factory=list,
        description="Currently active skill IDs (max 3)"
    )
    energy_history: List[int] = Field(
        default_factory=list,
        description="Recent energy levels for pattern detection"
    )
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)

    @field_validator("active_skills")
    @classmethod
    def validate_active_skills(cls, v: List[str]) -> List[str]:
        """Ensure max 3 active skills."""
        if len(v) > 3:
            raise ValueError("Maximum 3 active skills allowed")
        return v


class SkillLedgerEntry(BaseModel):
    """Individual entry in child's skill ledger."""
    skill_id: str
    skill_name: str
    level: int = Field(default=1, ge=1, le=10, description="Skill mastery level 1-10")
    attempts: int = Field(default=0, description="Number of times skill was attempted")
    successes: int = Field(default=0, description="Number of successful demonstrations")
    last_updated: datetime = Field(default_factory=datetime.utcnow)
    last_confidence: float = Field(default=0.0, ge=0.0, le=1.0)
    evidence: List[str] = Field(
        default_factory=list,
        description="Recent evidence snippets (max 5)"
    )

    @property
    def success_rate(self) -> float:
        """Calculate success rate."""
        if self.attempts == 0:
            return 0.0
        return self.successes / self.attempts


class TTSSynthesizeRequest(BaseModel):
    """Request schema for TTS synthesis endpoint."""
    text: str = Field(..., max_length=5000, description="Text to synthesize (max 5000 characters)")
    voice: Optional[str] = Field(None, description="Optional voice ID/name for synthesis")
