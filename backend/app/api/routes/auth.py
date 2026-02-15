"""Authentication API routes: register, login, refresh, me."""
from __future__ import annotations

import uuid
import hashlib
from datetime import datetime, timedelta

from fastapi import APIRouter, Depends, HTTPException, status, Request

from app.db.mongo import get_db
from app.config import get_settings
from app.schemas.auth_models import (
    GoogleLoginRequest,
    LoginRequest,
    LogoutRequest,
    ParentResponse,
    RefreshRequest,
    RegisterRequest,
    TokenResponse,
)
from app.schemas import MessageResponse
from app.services.auth_service import (
    create_access_token,
    create_refresh_token,
    decode_token,
    hash_password,
    verify_password,
    verify_google_token,
)
from app.api.deps import get_current_parent
from app.logger import get_logger
from app.limiter import limiter

logger = get_logger(__name__)

router = APIRouter(prefix="/api/v1/auth", tags=["auth"])


async def _store_refresh_token(db, parent_id: str, refresh_token: str):
    """Store refresh token hash for revocation support."""
    settings = get_settings()
    # We store a hash of the token, not the token itself
    token_hash = hashlib.sha256(refresh_token.encode()).hexdigest()
    now = datetime.utcnow()
    await db.refresh_tokens.insert_one({
        "parent_id": parent_id,
        "token_hash": token_hash,
        "created_at": now,
        "expires_at": now + timedelta(days=settings.refresh_token_expire_days)
    })


@router.post("/register", response_model=TokenResponse, status_code=status.HTTP_201_CREATED)
@limiter.limit("5/minute")
async def register(payload: RegisterRequest, request: Request) -> TokenResponse:
    """Create a new parent account and return tokens."""
    db = get_db()
    if db is None:
        raise HTTPException(status_code=503, detail="MongoDB not configured")

    email = payload.email.lower()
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
        "hashed_password": hash_password(payload.password),
        "name": payload.name,
        "relationship": payload.relationship,
        "preferred_language": payload.preferred_language,
        "timezone": payload.timezone,
        "is_admin": False,
        "is_active": True,
        "child_ids": [],
        "auth_methods": [
            {
                "method_type": "password",
                "linked_at": now,
            }
        ],
        "created_at": now,
        "updated_at": now,
    }
    await db.parents.insert_one(doc)
    logger.info(f"Registered parent {parent_id} ({email})")

    access_token = create_access_token(parent_id)
    refresh_token = create_refresh_token(parent_id)
    
    await _store_refresh_token(db, parent_id, refresh_token)

    return TokenResponse(
        access_token=access_token,
        refresh_token=refresh_token,
    )


@router.post("/login", response_model=TokenResponse)
@limiter.limit("10/minute")
async def login(payload: LoginRequest, request: Request) -> TokenResponse:
    """Verify credentials and return tokens."""
    db = get_db()
    if db is None:
        raise HTTPException(status_code=503, detail="MongoDB not configured")

    email = payload.email.lower()
    parent = await db.parents.find_one({"email": email})
    
    # Check if parent exists and has a password method linked
    hashed_pwd = parent.get("hashed_password") if parent else None
    if parent is None or hashed_pwd is None or not verify_password(payload.password, hashed_pwd):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password",
        )
    if not parent.get("is_active", True):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Account is deactivated",
        )

    access_token = create_access_token(parent["parent_id"], parent.get("is_admin", False))
    refresh_token = create_refresh_token(parent["parent_id"])
    
    await _store_refresh_token(db, parent["parent_id"], refresh_token)

    return TokenResponse(
        access_token=access_token,
        refresh_token=refresh_token,
    )


@router.post("/google", response_model=TokenResponse)
@limiter.limit("10/minute")
async def google_login(payload: GoogleLoginRequest, request: Request) -> TokenResponse:
    """Verify Google token, find/create parent, link auth method, return tokens."""
    google_payload = verify_google_token(payload.id_token)
    if not google_payload:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid Google token",
        )

    email = google_payload["email"].lower()
    db = get_db()
    if db is None:
        raise HTTPException(status_code=503, detail="MongoDB not configured")

    now = datetime.utcnow()
    parent = await db.parents.find_one({"email": email})
    
    new_auth_method = {
        "method_type": "google",
        "provider_id": google_payload["sub"],
        "linked_at": now,
        "metadata": {
            "name": google_payload.get("name"),
            "picture": google_payload.get("picture")
        }
    }

    if not parent:
        # Auto-register new parent from Google info
        parent_id = str(uuid.uuid4())
        doc = {
            "parent_id": parent_id,
            "email": email,
            "hashed_password": None, 
            "name": google_payload.get("name", email.split("@")[0]),
            "relationship": "parent",
            "preferred_language": "en",
            "timezone": "UTC",
            "is_admin": False,
            "is_active": True,
            "child_ids": [],
            "auth_methods": [new_auth_method],
            "created_at": now,
            "updated_at": now,
        }
        await db.parents.insert_one(doc)
        parent = doc
        logger.info(f"Auto-registered parent {parent_id} via Google ({email})")
    else:
        # Check if Google is already linked
        existing_methods = parent.get("auth_methods", [])
        is_linked = any(m.get("method_type") == "google" for m in existing_methods)
        
        if not is_linked:
            # Merge Google SSO into existing account
            await db.parents.update_one(
                {"parent_id": parent["parent_id"]},
                {
                    "$push": {"auth_methods": new_auth_method},
                    "$set": {"updated_at": now}
                }
            )
            logger.info(f"Merged Google SSO into existing parent {parent['parent_id']} ({email})")
        else:
            # Update existing Google metadata if needed
            await db.parents.update_one(
                {"parent_id": parent["parent_id"], "auth_methods.method_type": "google"},
                {
                    "$set": {
                        "auth_methods.$.metadata": new_auth_method["metadata"],
                        "updated_at": now
                    }
                }
            )

    if not parent.get("is_active", True):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Account is deactivated",
        )

    access_token = create_access_token(parent["parent_id"], parent.get("is_admin", False))
    refresh_token = create_refresh_token(parent["parent_id"])
    
    await _store_refresh_token(db, parent["parent_id"], refresh_token)

    return TokenResponse(
        access_token=access_token,
        refresh_token=refresh_token,
    )


@router.post("/refresh", response_model=TokenResponse)
async def refresh(payload: RefreshRequest) -> TokenResponse:
    """Exchange a refresh token for a new token pair (with rotation)."""
    token_payload = decode_token(payload.refresh_token)
    if token_payload is None or token_payload.get("type") != "refresh":
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired refresh token",
        )

    db = get_db()
    if db is None:
        raise HTTPException(status_code=503, detail="MongoDB not configured")

    # Verify token exists in database (not revoked)
    token_hash = hashlib.sha256(payload.refresh_token.encode()).hexdigest()
    stored_token = await db.refresh_tokens.find_one({"token_hash": token_hash})
    if not stored_token:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token has been revoked or is invalid",
        )

    parent = await db.parents.find_one({"parent_id": token_payload["sub"]})
    if parent is None or not parent.get("is_active", True):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Parent account not found or inactive",
        )

    # Token rotation: remove old token, create new pair
    await db.refresh_tokens.delete_one({"token_hash": token_hash})
    
    access_token = create_access_token(parent["parent_id"], parent.get("is_admin", False))
    refresh_token = create_refresh_token(parent["parent_id"])
    
    await _store_refresh_token(db, parent["parent_id"], refresh_token)

    return TokenResponse(
        access_token=access_token,
        refresh_token=refresh_token,
    )


@router.get("/me", response_model=ParentResponse)
async def me(parent: dict = Depends(get_current_parent)) -> ParentResponse:
    """Return authenticated parent profile."""
    return ParentResponse(**parent)


@router.post("/logout", response_model=MessageResponse)
async def logout(payload: LogoutRequest) -> MessageResponse:
    """Revoke a refresh token."""
    db = get_db()
    if db is None:
        raise HTTPException(status_code=503, detail="MongoDB not configured")

    token_hash = hashlib.sha256(payload.refresh_token.encode()).hexdigest()
    await db.refresh_tokens.delete_one({"token_hash": token_hash})
    
    return MessageResponse(message="Logged out successfully")
