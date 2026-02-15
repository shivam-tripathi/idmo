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


class AssessmentResult(BaseModel):
    """Result from async assessment agent."""
    skill_id: str
    skill_name: str
    demonstrated: bool = Field(..., description="Whether skill was successfully demonstrated")
    confidence: float = Field(..., ge=0.0, le=1.0)
    evidence: str = Field(..., description="Evidence from conversation supporting the assessment")
    should_update_ledger: bool = Field(..., description="Whether to update skill ledger (>70% confidence)")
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
