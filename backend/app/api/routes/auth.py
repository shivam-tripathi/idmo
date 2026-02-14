"""Authentication API routes: register, login, refresh, me."""
from __future__ import annotations

import uuid
from datetime import datetime

from fastapi import APIRouter, Depends, HTTPException, status

from app.db.mongo import get_db
from app.schemas.auth_models import (
    LoginRequest,
    ParentResponse,
    RefreshRequest,
    RegisterRequest,
    TokenResponse,
)
from app.services.auth_service import (
    create_access_token,
    create_refresh_token,
    decode_token,
    hash_password,
    verify_password,
)
from app.api.deps import get_current_parent
from app.logger import get_logger

logger = get_logger(__name__)

router = APIRouter(prefix="/api/v1/auth", tags=["auth"])


@router.post("/register", response_model=TokenResponse, status_code=status.HTTP_201_CREATED)
async def register(request: RegisterRequest) -> TokenResponse:
    """Create a new parent account and return tokens."""
    db = get_db()
    if db is None:
        raise HTTPException(status_code=503, detail="MongoDB not configured")

    email = request.email.lower()
    existing = await db.parents.find_one({"email": email})
    if existing:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Email already registered",
        )

    now = datetime.utcnow()
    parent_id = str(uuid.uuid4())
    doc = {
        "parent_id": parent_id,
        "email": email,
        "hashed_password": hash_password(request.password),
        "name": request.name,
        "relationship": request.relationship,
        "preferred_language": request.preferred_language,
        "timezone": request.timezone,
        "is_admin": False,
        "is_active": True,
        "child_ids": [],
        "created_at": now,
        "updated_at": now,
    }
    await db.parents.insert_one(doc)
    logger.info(f"Registered parent {parent_id} ({email})")

    return TokenResponse(
        access_token=create_access_token(parent_id),
        refresh_token=create_refresh_token(parent_id),
    )


@router.post("/login", response_model=TokenResponse)
async def login(request: LoginRequest) -> TokenResponse:
    """Verify credentials and return tokens."""
    db = get_db()
    if db is None:
        raise HTTPException(status_code=503, detail="MongoDB not configured")

    email = request.email.lower()
    parent = await db.parents.find_one({"email": email})
    if parent is None or not verify_password(request.password, parent["hashed_password"]):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password",
        )
    if not parent.get("is_active", True):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Account is deactivated",
        )

    return TokenResponse(
        access_token=create_access_token(parent["parent_id"], parent.get("is_admin", False)),
        refresh_token=create_refresh_token(parent["parent_id"]),
    )


@router.post("/refresh", response_model=TokenResponse)
async def refresh(request: RefreshRequest) -> TokenResponse:
    """Exchange a refresh token for a new token pair."""
    payload = decode_token(request.refresh_token)
    if payload is None or payload.get("type") != "refresh":
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired refresh token",
        )

    db = get_db()
    if db is None:
        raise HTTPException(status_code=503, detail="MongoDB not configured")

    parent = await db.parents.find_one({"parent_id": payload["sub"]})
    if parent is None or not parent.get("is_active", True):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Parent account not found or inactive",
        )

    return TokenResponse(
        access_token=create_access_token(parent["parent_id"], parent.get("is_admin", False)),
        refresh_token=create_refresh_token(parent["parent_id"]),
    )


@router.get("/me", response_model=ParentResponse)
async def me(parent: dict = Depends(get_current_parent)) -> ParentResponse:
    """Return authenticated parent profile."""
    return ParentResponse(**parent)
