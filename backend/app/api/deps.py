"""FastAPI authentication dependencies."""
from __future__ import annotations

from typing import Optional

from fastapi import Depends, HTTPException, Query, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

from app.db.mongo import get_db
from app.services.auth_service import decode_token

_bearer_scheme = HTTPBearer()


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

    parent.pop("_id", None)
    parent.pop("hashed_password", None)
    return parent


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


async def get_current_parent_ws(
    token: Optional[str] = Query(default=None),
) -> dict:
    """Authenticate WebSocket connections via query-param token."""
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

    parent.pop("_id", None)
    parent.pop("hashed_password", None)
    return parent


def verify_child_ownership(parent: dict, child_id: str) -> None:
    """Raise 403 if parent does not own the given child_id."""
    if child_id not in parent.get("child_ids", []):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You do not have access to this child",
        )
