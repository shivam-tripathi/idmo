"""Helpers for sanitizing Mongo documents for API responses."""
from __future__ import annotations

from typing import Any


def clean_mongo_doc(doc: dict[str, Any]) -> dict[str, Any]:
    """Return a document copy without internal MongoDB fields."""
    cleaned = dict(doc)
    cleaned.pop("_id", None)
    return cleaned


def clean_mongo_docs(docs: list[dict[str, Any]]) -> list[dict[str, Any]]:
    """Sanitize a list of Mongo documents."""
    return [clean_mongo_doc(doc) for doc in docs]
