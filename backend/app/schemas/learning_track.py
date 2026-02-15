"""Learning track schemas for academic skill tracking (Layer 2)."""
from __future__ import annotations

from datetime import datetime
from typing import List, Optional, Dict, Any
from pydantic import BaseModel, Field


class LearningObjective(BaseModel):
    """Individual learning objective within a track."""
    objective_id: str = Field(..., description="Unique objective ID (e.g. 'frac-equiv-01')")
    title: str = Field(..., description="Short title (e.g. 'Equivalent Fractions')")
    concept: str = Field(..., description="Core concept being taught")
    order: int = Field(..., ge=1, description="Position in sequence (1-based)")
    prerequisites: List[str] = Field(default_factory=list, description="Objective IDs that must be completed first")
    assessment_criteria: str = Field(..., description="How to assess mastery")
    difficulty: int = Field(..., ge=1, le=5, description="Difficulty level 1-5")
    estimated_turns: int = Field(default=10, ge=1, description="Expected conversation turns to master")
    hints: List[str] = Field(default_factory=list, max_length=3, description="Agent hints for teaching")
    tags: List[str] = Field(default_factory=list, description="Searchable tags")


class LearningTrack(BaseModel):
    """Template definition for a structured learning track."""
    track_id: str = Field(..., description="Unique track ID")
    slug: str = Field(..., description="URL-friendly unique identifier")
    title: str = Field(..., description="Display title")
    description: str = Field(..., description="Full description for parents")
    subject: str = Field(..., description="Subject area (math, english, hindi, science, etc.)")
    board: Optional[str] = Field(None, description="Educational board (CBSE, ICSE, State, null for universal)")
    grade_level: Optional[str] = Field(None, description="Grade level (e.g. 'Class 4', 'Age 7-8')")
    age_range: List[int] = Field(..., description="[min_age, max_age]")
    objectives: List[LearningObjective] = Field(..., description="Ordered list of learning objectives")
    total_objectives: int = Field(..., ge=1, description="Denormalized count")
    estimated_hours: float = Field(..., ge=0.1, description="Estimated completion time")
    tags: List[str] = Field(default_factory=list, description="Searchable tags")
    is_active: bool = Field(default=True, description="Whether track is available for assignment")
    created_by: str = Field(default="system", description="Creator ID ('system' or parent_id)")
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    deleted_at: Optional[datetime] = None


class ObjectiveProgress(BaseModel):
    """Progress tracking for a single objective within an assignment."""
    objective_id: str
    status: str = Field(default="not_started", description="not_started, in_progress, practiced, mastered")
    attempts: int = Field(default=0, ge=0, description="Total attempts")
    correct_attempts: int = Field(default=0, ge=0, description="Correct attempts")
    last_attempted_at: Optional[datetime] = None
    mastered_at: Optional[datetime] = None
    notes: List[str] = Field(default_factory=list, description="Agent observations")


class TrackAssignment(BaseModel):
    """Links a track to a child with per-objective progress."""
    assignment_id: str = Field(..., description="Unique assignment ID")
    child_id: str = Field(..., description="Child this track is assigned to")
    track_id: str = Field(..., description="Track template ID")
    assigned_by: str = Field(..., description="Parent ID who assigned the track")
    status: str = Field(default="active", description="active, paused, completed, abandoned")
    current_objective_id: Optional[str] = Field(None, description="Current objective being worked on")
    objective_progress: List[ObjectiveProgress] = Field(default_factory=list, description="Progress per objective")
    started_at: datetime = Field(default_factory=datetime.utcnow)
    paused_at: Optional[datetime] = None
    completed_at: Optional[datetime] = None
    updated_at: datetime = Field(default_factory=datetime.utcnow)


class AcademicAssessment(BaseModel):
    """Correctness-based assessment for academic objectives (Layer 2)."""
    id: str = Field(..., description="Unique assessment ID")
    child_id: str
    session_id: str
    message_id: str
    track_id: str
    objective_id: str
    is_correct: bool = Field(..., description="Whether response was correct")
    partial_credit: float = Field(default=0.0, ge=0.0, le=1.0, description="Partial credit score")
    confidence: float = Field(..., ge=0.0, le=1.0, description="Confidence in assessment")
    evidence: str = Field(..., description="Evidence supporting the assessment")
    reasoning: str = Field(..., description="Reasoning behind correctness judgment")
    misconception_detected: Optional[str] = Field(None, description="Identified misconception if incorrect")
    created_at: datetime = Field(default_factory=datetime.utcnow)


# Request/Response Models

class TrackCreateRequest(BaseModel):
    """Admin request to create a new track."""
    slug: str
    title: str
    description: str
    subject: str
    board: Optional[str] = None
    grade_level: Optional[str] = None
    age_range: List[int]
    objectives: List[LearningObjective]
    estimated_hours: float
    tags: List[str] = Field(default_factory=list)


class TrackUpdateRequest(BaseModel):
    """Admin request to update track (all fields optional)."""
    title: Optional[str] = None
    description: Optional[str] = None
    subject: Optional[str] = None
    board: Optional[str] = None
    grade_level: Optional[str] = None
    age_range: Optional[List[int]] = None
    objectives: Optional[List[LearningObjective]] = None
    estimated_hours: Optional[float] = None
    tags: Optional[List[str]] = None
    is_active: Optional[bool] = None


class TrackAssignRequest(BaseModel):
    """Parent request to assign track to child."""
    track_id: str


class TrackAssignmentStatusUpdate(BaseModel):
    """Parent request to update assignment status."""
    status: str = Field(..., description="Must be: active, paused, or abandoned")


class TrackBrowseFilters(BaseModel):
    """Filters for browsing tracks."""
    subject: Optional[str] = None
    board: Optional[str] = None
    age: Optional[int] = None
    tags: Optional[List[str]] = None


class TrackListResponse(BaseModel):
    """Response with list of tracks."""
    tracks: List[LearningTrack]
    total: int


class AssignmentWithProgress(BaseModel):
    """Assignment with detailed progress information."""
    assignment: TrackAssignment
    track: LearningTrack
    progress_summary: Dict[str, Any] = Field(
        ...,
        description="Summary stats: objectives_total, objectives_completed, objectives_mastered, completion_percentage"
    )
