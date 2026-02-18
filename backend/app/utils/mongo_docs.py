"""Helpers for sanitizing Mongo documents for API responses."""
from __future__ import annotations

from datetime import datetime, timezone
from typing import Any


def _normalize_value(value: Any) -> Any:
    if isinstance(value, datetime):
        if value.tzinfo is None:
            return value.replace(tzinfo=timezone.utc)
        return value.astimezone(timezone.utc)
    if isinstance(value, dict):
        return {k: _normalize_value(v) for k, v in value.items() if k != "_id"}
    if isinstance(value, list):
        return [_normalize_value(v) for v in value]
    return value


def clean_mongo_doc(doc: dict[str, Any]) -> dict[str, Any]:
    """Return a document copy without internal MongoDB fields."""
    return _normalize_value(doc)


def clean_mongo_docs(docs: list[dict[str, Any]]) -> list[dict[str, Any]]:
    """Sanitize a list of Mongo documents."""
    return [clean_mongo_doc(doc) for doc in docs]
