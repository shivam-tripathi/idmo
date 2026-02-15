"""Pydantic models for authentication and parent/child management."""
from __future__ import annotations

import re
from datetime import datetime
from typing import List, Optional

from pydantic import BaseModel, EmailStr, Field, field_validator


# ── Request models ──────────────────────────────────────────────

class RegisterRequest(BaseModel):
    email: EmailStr
    password: str = Field(..., min_length=8)
    name: str = Field(..., min_length=1)
    relationship: str = "parent"
    preferred_language: str = "en"
    timezone: str = "UTC"

    @field_validator("password")
    @classmethod
    def validate_password_strength(cls, v: str) -> str:
        if not re.search(r"[A-Z]", v):
            raise ValueError("Password must contain at least one uppercase letter")
        if not re.search(r"[a-z]", v):
            raise ValueError("Password must contain at least one lowercase letter")
        if not re.search(r"\d", v):
            raise ValueError("Password must contain at least one digit")
        if not re.search(r"[!@#$%^&*(),.?\":{}|<>]", v):
            raise ValueError("Password must contain at least one special character")
        return v


class LoginRequest(BaseModel):
    email: EmailStr
    password: str


class RefreshRequest(BaseModel):
    refresh_token: str


class GoogleLoginRequest(BaseModel):
    id_token: str


class LogoutRequest(BaseModel):
    refresh_token: str


class CreateChildRequest(BaseModel):
    child_id: str = Field(..., min_length=1)
    name: str = Field(..., min_length=1)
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
    name: str = "Explorer"
    age: Optional[int] = None
    interests: List[str] = Field(default_factory=list)
    created_at: Optional[datetime] = None


class ChildCreateResponse(BaseModel):
    child_id: str
    parent_id: str


# ── DB document model ───────────────────────────────────────────

class AuthMethod(BaseModel):
    method_type: str  # "password", "google", "apple", "phone"
    provider_id: Optional[str] = None  # e.g., google 'sub'
    metadata: dict = Field(default_factory=dict)
    linked_at: datetime = Field(default_factory=datetime.utcnow)


class ParentDocument(BaseModel):
    parent_id: str
    email: EmailStr
    hashed_password: Optional[str] = None
    phone_number: Optional[str] = None
    name: str
    relationship: str = "parent"
    preferred_language: str = "en"
    timezone: str = "UTC"
    is_admin: bool = False
    is_active: bool = True
    auth_methods: List[AuthMethod] = Field(default_factory=list)
    child_ids: List[str] = Field(default_factory=list)
    created_at: datetime
    updated_at: datetime
