"""Pydantic models for authentication and parent/child management."""
from __future__ import annotations

from datetime import datetime
from typing import List, Optional

from pydantic import BaseModel, EmailStr, Field


# ── Request models ──────────────────────────────────────────────

class RegisterRequest(BaseModel):
    email: EmailStr
    password: str = Field(..., min_length=8)
    name: str = Field(..., min_length=1)
    relationship: str = "parent"
    preferred_language: str = "en"
    timezone: str = "UTC"


class LoginRequest(BaseModel):
    email: EmailStr
    password: str


class RefreshRequest(BaseModel):
    refresh_token: str


class CreateChildRequest(BaseModel):
    child_id: str = Field(..., min_length=1)
    age: int = Field(..., ge=4, le=14)
    interests: List[str] = Field(default_factory=list)


# ── Response models ─────────────────────────────────────────────

class TokenResponse(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"


class ParentResponse(BaseModel):
    parent_id: str
    email: str
    name: str
    relationship: str
    preferred_language: str
    timezone: str
    is_admin: bool
    is_active: bool
    child_ids: List[str]
    created_at: datetime
    updated_at: datetime


class ChildSummary(BaseModel):
    child_id: str
    age: Optional[int] = None
    interests: List[str] = Field(default_factory=list)
    created_at: Optional[datetime] = None


# ── DB document model ───────────────────────────────────────────

class ParentDocument(BaseModel):
    parent_id: str
    email: str
    hashed_password: str
    name: str
    relationship: str = "parent"
    preferred_language: str = "en"
    timezone: str = "UTC"
    is_admin: bool = False
    is_active: bool = True
    child_ids: List[str] = Field(default_factory=list)
    created_at: datetime
    updated_at: datetime
