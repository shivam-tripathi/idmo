"""Analytics and reporting schemas for parent dashboard."""
from __future__ import annotations

from datetime import datetime, date, timezone
from typing import List, Optional, Dict, Any
from pydantic import BaseModel, Field


# ── Session Summaries ──────────────────────────────────────────────

class KeyMoment(BaseModel):
    """Significant moment in a conversation."""
    timestamp: datetime
    type: str = Field(..., description="insight, achievement, struggle, question")
    description: str
    evidence: str = Field(..., description="Quote from conversation")
    context: Optional[str] = None


class SkillProgress(BaseModel):
    """Skill progress during a session."""
    skill_id: str
    skill_name: str
    demonstrations: int = Field(..., description="Times demonstrated in session")
    trend: str = Field(..., description="up, stable, down")
    examples: List[str] = Field(default_factory=list, description="Example quotes")


class AcademicSnapshot(BaseModel):
    """Academic progress snapshot at session time."""
    track_id: str
    track_title: str
    objective_id: str
    objective_title: str
    progress_before: int = Field(..., description="Correct attempts before session")
    progress_after: int = Field(..., description="Correct attempts after session")
    mastered_in_session: bool = False


class SessionSummary(BaseModel):
    """Complete session summary for parent view."""
    session_id: str
    child_id: str
    character_id: str
    started_at: datetime
    ended_at: Optional[datetime] = None
    duration_minutes: float
    message_count: int
    conversation_summary: str = Field(..., description="AI-generated summary")
    key_moments: List[KeyMoment] = Field(default_factory=list)
    skills_practiced: List[SkillProgress] = Field(default_factory=list)
    academic_snapshot: Optional[AcademicSnapshot] = None
    energy_trend: List[int] = Field(default_factory=list, description="Energy levels over time")
    generated_at: datetime = Field(default_factory=lambda: datetime.now(timezone.utc))


# ── Daily Summaries ────────────────────────────────────────────────

class Highlight(BaseModel):
    """Highlighted achievement or event."""
    type: str = Field(..., description="achievement, milestone, insight")
    title: str
    description: str
    icon: str
    timestamp: datetime
    related_id: Optional[str] = Field(None, description="session_id, skill_id, or objective_id")


class DailyStats(BaseModel):
    """Statistics for a single day."""
    session_count: int = 0
    total_minutes: float = 0.0
    skills_practiced: int = 0
    objectives_mastered: int = 0
    avg_energy_level: float = 0.0


class DailySummary(BaseModel):
    """Daily summary for parent dashboard."""
    date: date
    child_id: str
    sessions: List[SessionSummary] = Field(default_factory=list)
    highlights: List[Highlight] = Field(default_factory=list)
    stats: DailyStats


# ── Cognitive Skills ───────────────────────────────────────────────

class RadarDataPoint(BaseModel):
    """Data point for radar chart."""
    skill_id: str
    skill_name: str
    value: float = Field(..., ge=0.0, le=10.0, description="Skill level 0-10")


class CognitiveSkillSummary(BaseModel):
    """Summary of a single cognitive skill."""
    skill_id: str
    skill_name: str
    description: str
    current_level: int = Field(..., ge=1, le=10)
    progress: float = Field(..., ge=0.0, le=1.0, description="Progress within current level")
    trend: str = Field(..., description="up, stable, down")
    is_active: bool = False
    attempts: int = 0
    success_rate: float = 0.0
    last_practiced: Optional[datetime] = None


class CognitiveSkillsOverview(BaseModel):
    """Overview of all cognitive skills for radar chart."""
    child_id: str
    skills: List[CognitiveSkillSummary]
    active_skills: List[str] = Field(..., description="Currently coached skill IDs")
    radar_chart_data: List[RadarDataPoint]
    last_updated: datetime = Field(default_factory=lambda: datetime.now(timezone.utc))


class AssessmentSummary(BaseModel):
    """Summary of a single assessment."""
    timestamp: datetime
    category: str = Field(..., description="refusal, scaffolded, independent, spontaneous")
    score: float
    confidence: float
    evidence: str


class SkillExample(BaseModel):
    """Example of skill demonstration."""
    session_id: str
    timestamp: datetime
    context: str
    child_response: str
    assessment_category: str
    score: float


class LevelChange(BaseModel):
    """Record of skill level change."""
    date: datetime
    from_level: int
    to_level: int
    assessment: AssessmentSummary
    trigger: str = Field(..., description="consistent_mastery, spontaneous_demonstration")


class SkillDetail(BaseModel):
    """Detailed view of a single skill."""
    skill_id: str
    skill_name: str
    description: str
    current_level: int
    level_progression: List[LevelChange] = Field(default_factory=list)
    success_rate: float
    recent_examples: List[SkillExample] = Field(default_factory=list)
    assessment_history: List[AssessmentSummary] = Field(default_factory=list)
    next_milestone: str
    estimated_time_to_next: Optional[int] = Field(None, description="Estimated days to next level")


# ── Misconceptions ─────────────────────────────────────────────────

class ConversationTurn(BaseModel):
    """Single turn in conversation snippet."""
    role: str = Field(..., description="user or assistant")
    content: str
    timestamp: datetime


class ConversationSnippet(BaseModel):
    """Snippet of conversation showing misconception."""
    session_id: str
    turns: List[ConversationTurn]
    context: str


class AgentCorrection(BaseModel):
    """How agent corrected the misconception."""
    approach: str = Field(..., description="visual_aids, scaffolding, alternative_explanation")
    explanation: str
    effectiveness: Optional[float] = Field(None, description="If child tried again, was it effective?")


class Misconception(BaseModel):
    """Learning misconception detected in conversation."""
    id: str
    child_id: str
    track_id: str
    objective_id: str
    detected_at: datetime
    description: str
    evidence: ConversationSnippet
    agent_correction: AgentCorrection
    status: str = Field(default="unreviewed", description="unreviewed, reviewed, resolved")
    parent_notes: Optional[str] = None
    reviewed_at: Optional[datetime] = None
    resolution_date: Optional[datetime] = None


# ── Weekly Reports ─────────────────────────────────────────────────

class Win(BaseModel):
    """Weekly win/achievement."""
    type: str = Field(..., description="objective_mastered, skill_level_up, consistent_practice")
    title: str
    description: str
    icon: str
    date: datetime


class UpcomingItem(BaseModel):
    """What's coming next in learning."""
    type: str = Field(..., description="objective, skill, milestone")
    title: str
    description: str
    estimated_date: Optional[date] = None
    eta_sessions: Optional[int] = None


class AttentionItem(BaseModel):
    """Item needing parent attention."""
    type: str = Field(..., description="misconception, low_engagement, stuck_objective")
    title: str
    description: str
    severity: str = Field(..., description="low, medium, high")
    related_id: Optional[str] = None
    action_url: Optional[str] = None


class WeeklyStats(BaseModel):
    """Statistics for the week."""
    total_sessions: int = 0
    total_minutes: float = 0.0
    skills_practiced: int = 0
    objectives_completed: int = 0
    avg_energy_level: float = 0.0
    daily_breakdown: List[DailyStats] = Field(default_factory=list)


class DetailedBreakdown(BaseModel):
    """Detailed breakdown for weekly report."""
    sessions: List[SessionSummary] = Field(default_factory=list)
    skill_breakdown: Dict[str, Any] = Field(default_factory=dict)
    track_progress: Dict[str, Any] = Field(default_factory=dict)


class WeeklyReport(BaseModel):
    """Complete weekly report."""
    report_id: str
    child_id: str
    week: str = Field(..., description="ISO week format: 2025-W07")
    week_start: date
    week_end: date
    wins: List[Win] = Field(default_factory=list)
    activity_summary: WeeklyStats
    whats_next: List[UpcomingItem] = Field(default_factory=list)
    needs_attention: List[AttentionItem] = Field(default_factory=list)
    detailed_breakdown: DetailedBreakdown
    export_url: Optional[str] = None


# ── Session Continuity ─────────────────────────────────────────────

class LatestSession(BaseModel):
    """Latest session info for continuity."""
    session_id: str
    character_id: str
    started_at: datetime
    last_message_at: datetime
    can_continue: bool = Field(..., description="True if within 24h")
    context_summary: str = Field(..., description="Brief context of what was being discussed")
    message_count: int


class SkillDefinitionResponse(BaseModel):
    """Canonical skill definition."""
    id: str
    name: str
    description: str
    category: str
    difficulty: int
    prerequisites: List[str] = []
    examples: List[str] = []


class SkillLibraryResponse(BaseModel):
    """Response containing all available skills."""
    skills: List[SkillDefinitionResponse]
    total: int


# ── Notifications ──────────────────────────────────────────────────

class NotificationPreferences(BaseModel):
    """Parent notification preferences."""
    parent_id: str
    daily_summary: bool = True
    weekly_digest: bool = True
    milestone_alerts: bool = True
    misconception_alerts: bool = True
    email_enabled: bool = True
    push_enabled: bool = False
    quiet_hours_start: Optional[int] = Field(None, ge=0, le=23, description="Hour 0-23")
    quiet_hours_end: Optional[int] = Field(None, ge=0, le=23)


class Notification(BaseModel):
    """Parent notification."""
    notification_id: str
    parent_id: str
    child_id: str
    type: str = Field(..., description="daily_summary, weekly_digest, milestone, misconception")
    title: str
    body: str
    data: Dict[str, Any] = Field(default_factory=dict, description="Type-specific data")
    sent_at: datetime
    read_at: Optional[datetime] = None
    action_url: Optional[str] = None


# ── Response Models ────────────────────────────────────────────────

class SessionSummaryResponse(BaseModel):
    """Response with session summary."""
    summary: SessionSummary


class DailySummaryResponse(BaseModel):
    """Response with daily summary."""
    summary: DailySummary


class HighlightsResponse(BaseModel):
    """Response with highlights list."""
    highlights: List[Highlight]
    total: int


class MisconceptionsResponse(BaseModel):
    """Response with misconceptions list."""
    misconceptions: List[Misconception]
    total: int
    unreviewed_count: int
