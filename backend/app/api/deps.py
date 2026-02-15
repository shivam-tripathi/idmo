"""FastAPI authentication dependencies.

Access control tiers
────────────────────
1. Parent-scoped  — Depends(get_current_parent)
   Auth only, no child context required.
   Used by: /auth/me, /children, /admin/characters (read)

2. Child-scoped   — get_current_parent + verify_child_ownership / verify_session_child
   Auth + proof the parent owns the child (or the session's child).
   Used by: /conversation, /profile, /voice, WebSocket

3. Admin-scoped   — Depends(require_admin)
   Auth + is_admin flag.
   Used by: /admin/characters (write)
"""
from __future__ import annotations

from typing import Optional

from fastapi import Depends, HTTPException, Query, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

from app.db.mongo import get_db
from app.services.auth_service import decode_token
from app.utils.mongo_docs import clean_mongo_doc

_bearer_scheme = HTTPBearer()


# ── Tier 1: Parent-scoped ───────────────────────────────────────

async def get_current_parent(
    credentials: HTTPAuthorizationCredentials = Depends(_bearer_scheme),
) -> dict:
    """Extract and validate Bearer token, return parent document (sans password)."""
    payload = decode_token(credentials.credentials)
    if payload is None or payload.get("type") != "access":
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired token",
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

    parent = clean_mongo_doc(parent)
    parent.pop("hashed_password", None)
    return parent


async def get_current_parent_ws(
    token: Optional[str] = Query(default=None),
) -> dict:
    """Same as get_current_parent but reads token from query param (WebSocket)."""
    if not token:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Missing token query parameter",
        )

    payload = decode_token(token)
    if payload is None or payload.get("type") != "access":
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired token",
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

    parent = clean_mongo_doc(parent)
    parent.pop("hashed_password", None)
    return parent


# ── Tier 2: Child-scoped utilities ──────────────────────────────

def verify_child_ownership(parent: dict, child_id: str) -> None:
    """Raise 403 if parent does not own the given child_id.

    Use when child_id comes directly from the request (path, query, body, form).
    """
    if child_id not in parent.get("child_ids", []):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You do not have access to this child",
        )


async def verify_session_child(
    session_id: str,
    parent: dict,
    *,
    expected_child_id: str | None = None,
) -> dict:
    """Load a session, verify the parent owns its child, return the session doc.

    If *expected_child_id* is supplied the function also confirms the session
    actually belongs to that child, preventing the session/child mismatch
    attack where a client pairs a session_id with a different child they own.

    Use when the endpoint accepts a session_id (with or without an explicit
    child_id) and you need to prove the caller may access that session.
    """
    from app.services.dependencies import get_persistence_service

    db = get_db()
    if db is None:
        raise HTTPException(status_code=503, detail="MongoDB not configured")
    persistence = get_persistence_service()
    doc = await persistence.get_session(session_id)
    if not doc:
        raise HTTPException(status_code=404, detail="Session not found")
    if expected_child_id is not None and doc["child_id"] != expected_child_id:
        raise HTTPException(status_code=403, detail="Session does not belong to this child")
    verify_child_ownership(parent, doc["child_id"])
    return doc


# ── Tier 3: Admin-scoped ────────────────────────────────────────

async def require_admin(
    parent: dict = Depends(get_current_parent),
) -> dict:
    """Require the authenticated parent to be an admin."""
    if not parent.get("is_admin", False):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Admin access required",
        )
    return parent
