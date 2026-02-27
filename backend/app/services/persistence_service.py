"""MongoDB persistence helpers for sessions and turns."""
from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime, timedelta
import hashlib
import re
from typing import Any, Dict, Optional, Tuple

from motor.motor_asyncio import AsyncIOMotorDatabase

from app.logger import get_logger

logger = get_logger(__name__)


_EMAIL_RE = re.compile(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}")
_PHONE_RE = re.compile(r"(\+?\d[\d\s().-]{7,}\d)")
_ADDRESS_RE = re.compile(r"\b\d{1,5}\s+[A-Za-z0-9\s]{2,20}\s+(Street|St|Avenue|Ave|Road|Rd|Lane|Ln|Drive|Dr|Boulevard|Blvd)\b", re.IGNORECASE)
_SCHOOL_RE = re.compile(r"\b[A-Z][A-Za-z0-9\s]{1,30}\s+(Elementary|Middle|High|Primary|Secondary)\s+School\b", re.IGNORECASE)
_CITY_RE = re.compile(r"\b(?:in|at|from)\s+[A-Z][a-z]+(?:\s+[A-Z][a-z]+)?\b")


def _redact_text(text: str) -> str:
    text = _EMAIL_RE.sub("[REDACTED_EMAIL]", text)
    text = _PHONE_RE.sub("[REDACTED_PHONE]", text)
    text = _ADDRESS_RE.sub("[REDACTED_ADDRESS]", text)
    text = _SCHOOL_RE.sub("[REDACTED_SCHOOL]", text)
    text = _CITY_RE.sub("[REDACTED_LOCATION]", text)
    return text


def _hash_text(text: str) -> str:
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


@dataclass
class RetentionPolicy:
    days: int = 7

    def expires_at(self) -> datetime:
        return datetime.utcnow() + timedelta(days=self.days)


class PersistenceService:
    def __init__(self, db: AsyncIOMotorDatabase):
        self.db = db
        # In-memory cache for frequently accessed data
        self._child_cache: Dict[str, Tuple[datetime, Dict[str, Any]]] = {}
        self._session_cache: Dict[str, Tuple[datetime, Dict[str, Any]]] = {}
        self._cache_ttl = timedelta(minutes=5)

    async def ensure_child(self, child_id: str) -> Dict[str, Any]:
        child_id = str(child_id)
        now = datetime.utcnow()
        doc = await self.db.children.find_one({"child_id": child_id})
        if doc:
            return doc

        child = {
            "child_id": child_id,
            "age": None,
            "created_at": now,
            "updated_at": now,
            "retention_days": 7,
            "pii_redaction_version": 1,
            "interest_graph": {
                "core_obsessions": [],
                "current_hooks": [],
                "entry_points": [],
            },
            "module_affinities": {
                "favorite_modules": [],
                "module_success_history": [],
            },
            "skill_ledger": {
                "active_skills": [],
                "recent_attempts": [],
                "success_rate": {},
            },
            "relationship_history": {
                "nicknames": [],
                "shared_memories": [],
                "energy_preference": None,
            },
        }
        await self.db.children.insert_one(child)
        return child

    async def get_child(self, child_id: str) -> Optional[Dict[str, Any]]:
        child_id = str(child_id)

        # Check cache first
        if child_id in self._child_cache:
            cached_time, cached_data = self._child_cache[child_id]
            if datetime.utcnow() - cached_time < self._cache_ttl:
                return cached_data

        # Cache miss - fetch from DB
        doc = await self.db.children.find_one({"child_id": child_id})
        if doc:
            self._child_cache[child_id] = (datetime.utcnow(), doc)
        return doc

    async def update_child(self, child_id: str, update: Dict[str, Any]) -> Optional[Dict[str, Any]]:
        child_id = str(child_id)
        update["updated_at"] = datetime.utcnow()
        await self.db.children.update_one({"child_id": child_id}, {"$set": update})
        # Invalidate cache on update
        self._child_cache.pop(child_id, None)
        return await self.get_child(child_id)

    async def update_memory_policy(
        self,
        child_id: str,
        retention_days: Optional[int] = None,
        pii_redaction_version: Optional[int] = None,
    ) -> Optional[Dict[str, Any]]:
        update: Dict[str, Any] = {}
        if retention_days is not None:
            update["retention_days"] = retention_days
        if pii_redaction_version is not None:
            update["pii_redaction_version"] = pii_redaction_version
        if not update:
            return await self.get_child(child_id)
        return await self.update_child(str(child_id), update)

    async def ensure_session(self, session_id: str, child_id: str, character_id: str = None) -> Dict[str, Any]:
        session_id = str(session_id)
        child_id = str(child_id)
        now = datetime.utcnow()
        existing = await self.db.sessions.find_one({"session_id": session_id})
        if existing:
            return existing

        session = {
            "session_id": session_id,
            "child_id": child_id,
            "character_id": character_id,
            "created_at": now,
            "last_message_at": now,
            "status": "active",
            "summary": None,
            "active_skills_snapshot": [],
            "module_context": None,
        }
        await self.db.sessions.insert_one(session)
        return session

    async def get_session(self, session_id: str) -> Optional[Dict[str, Any]]:
        session_id = str(session_id)

        # Check cache first
        if session_id in self._session_cache:
            cached_time, cached_data = self._session_cache[session_id]
            if datetime.utcnow() - cached_time < self._cache_ttl:
                return cached_data

        # Cache miss - fetch from DB
        doc = await self.db.sessions.find_one({"session_id": session_id})
        if doc:
            self._session_cache[session_id] = (datetime.utcnow(), doc)
        return doc

    async def list_sessions_for_child(self, child_id: str, limit: int = 20) -> list[Dict[str, Any]]:
        cursor = (
            self.db.sessions.find({"child_id": str(child_id)})
            .sort("last_message_at", -1)
            .limit(limit)
        )
        return await cursor.to_list(length=limit)

    async def create_turn(
        self,
        session_id: str,
        child_id: str,
        message_id: str,
        user_text: str,
    ) -> Dict[str, Any]:
        session_id = str(session_id)
        child_id = str(child_id)
        message_id = str(message_id)
        child = await self.ensure_child(child_id)
        retention = RetentionPolicy(days=int(child.get("retention_days", 7)))
        now = datetime.utcnow()

        redacted = _redact_text(user_text)
        doc = {
            "message_id": message_id,
            "session_id": session_id,
            "child_id": child_id,
            "created_at": now,
            "input": {
                "text_redacted": redacted,
                "text_hash": _hash_text(user_text),
            },
            "output": None,
            "final": False,
            "timestamps": {
                "input_received": now,
                "first_token_at": None,
                "completed_at": None,
            },
            "meta": {},
            "redaction_version": int(child.get("pii_redaction_version", 1)),
            "expires_at": retention.expires_at(),
        }
        await self.db.turns.insert_one(doc)
        await self.db.sessions.update_one(
            {"session_id": session_id},
            {"$set": {"last_message_at": now}},
        )
        # Invalidate session cache
        self._session_cache.pop(session_id, None)
        return doc

    async def mark_first_token(self, message_id: str) -> None:
        now = datetime.utcnow()
        await self.db.turns.update_one(
            {"message_id": str(message_id)},
            {"$set": {"timestamps.first_token_at": now}},
        )

    async def complete_turn(
        self,
        message_id: str,
        response_text: str,
        meta: Optional[Dict[str, Any]] = None,
    ) -> None:
        message_id = str(message_id)
        now = datetime.utcnow()
        turn = await self.db.turns.find_one({"message_id": message_id})
        child_id = turn.get("child_id") if turn else None
        if child_id:
            await self.ensure_child(child_id)
        redacted = _redact_text(response_text)
        update = {
            "$set": {
                "output": {
                    "text_redacted": redacted,
                    "text_hash": _hash_text(response_text),
                },
                "final": True,
                "timestamps.completed_at": now,
            }
        }
        if meta:
            update["$set"]["meta"] = meta
        await self.db.turns.update_one({"message_id": message_id}, update)

    async def create_assessment(
        self,
        child_id: str,
        session_id: str,
        message_id: str,
        skill_attempted: Dict[str, Any],
        label: str = "pending",
    ) -> None:
        now = datetime.utcnow()
        doc = {
            "child_id": str(child_id),
            "session_id": str(session_id),
            "message_id": str(message_id),
            "skill_id": str(skill_attempted.get("skill_id")),
            "skill_name": skill_attempted.get("skill_name"),
            "confidence": skill_attempted.get("confidence", 0.0),
            "context": skill_attempted.get("context"),
            "label": label,
            "created_at": now,
        }
        await self.db.assessments.insert_one(doc)

    async def record_skill_attempt(
        self,
        child_id: str,
        skill_id: str,
        confidence: float,
        evidence: Optional[str] = None,
    ) -> None:
        child_id = str(child_id)
        skill_id = str(skill_id)
        child = await self.ensure_child(child_id)
        ledger = child.get("skill_ledger", {})
        success_rate = ledger.get("success_rate", {})
        stats = success_rate.get(skill_id, {"attempts": 0, "successes": 0})
        stats["attempts"] += 1
        if confidence >= 0.7:
            stats["successes"] += 1
        success_rate[skill_id] = stats

        recent_attempts = ledger.get("recent_attempts", [])
        recent_attempts.append({
            "skill_id": skill_id,
            "confidence": confidence,
            "evidence": evidence,
            "timestamp": datetime.utcnow(),
        })
        if len(recent_attempts) > 5:
            recent_attempts = recent_attempts[-5:]

        active_skills = ledger.get("active_skills", [])
        if skill_id and skill_id not in active_skills:
            active_skills.append(skill_id)
        
        # Enforce max 3 active skills by taking the most recent ones if needed
        if len(active_skills) > 3:
            active_skills = active_skills[-3:]

        await self.update_child(child_id, {
            "skill_ledger": {
                "active_skills": active_skills,
                "recent_attempts": recent_attempts,
                "success_rate": success_rate,
            }
        })

    async def list_turns(self, session_id: str, limit: int = 200) -> list[Dict[str, Any]]:
        """Get turns for a session, sorted chronologically (oldest first)."""
        cursor = (
            self.db.turns.find({"session_id": str(session_id)})
            .sort("created_at", 1)  # 1 = ascending (oldest first)
            .limit(limit)
        )
        return await cursor.to_list(length=limit)

    async def update_session_summary(self, session_id: str, summary: str) -> None:
        session_id = str(session_id)
        await self.db.sessions.update_one(
            {"session_id": session_id},
            {"$set": {"summary": summary, "updated_at": datetime.utcnow()}},
        )
        # Invalidate session cache
        self._session_cache.pop(session_id, None)

    def build_simple_summary(self, turns: list[Dict[str, Any]], limit_chars: int = 1000) -> str:
        parts: list[str] = []
        for turn in turns:
            input_data = turn.get("input") or {}
            output_data = turn.get("output") or {}
            if input_data.get("text_redacted"):
                parts.append(f"U: {input_data['text_redacted']}")
            if output_data and output_data.get("text_redacted"):
                parts.append(f"A: {output_data['text_redacted']}")
        summary = " | ".join(parts)
        if len(summary) > limit_chars:
            summary = summary[-limit_chars:]
        return summary

    async def get_recent_conversation_history(
        self,
        session_id: str,
        limit: int = 10,
    ) -> list[Dict[str, str]]:
        # Fetch the latest turns
        cursor = (
            self.db.turns.find({"session_id": str(session_id)})
            .sort("created_at", -1)
            .limit(limit)
        )
        turns = await cursor.to_list(length=limit)
        # Reverse to get chronological order
        turns.reverse()
        
        history: list[Dict[str, str]] = []
        for turn in turns:
            input_data = turn.get("input") or {}
            output_data = turn.get("output") or {}
            if input_data.get("text_redacted"):
                history.append({"role": "user", "content": input_data["text_redacted"]})
            if output_data.get("text_redacted"):
                history.append({"role": "assistant", "content": output_data["text_redacted"]})
        return history
