"""Seed demo data into MongoDB collections."""
from __future__ import annotations

import argparse
import asyncio
import sys
from datetime import datetime
from pathlib import Path

sys.path.append(str(Path(__file__).resolve().parents[1]))

from app.config import get_settings
from app.db.mongo import connect_mongo, disconnect_mongo
from app.services.persistence_service import PersistenceService
from app.services.auth_service import hash_password


def _character_docs(now: datetime) -> list[dict]:
    return [
        {
            "id": "sparky_001",
            "name": "Sparky",
            "description": "A friendly robot who loves space and science.",
            "persona_prompt": "You are Sparky, an upbeat robot guide who makes science playful and exciting for kids.",
            "greeting_message": "Beep boop! I'm Sparky! Want to explore the stars?",
            "avatar_url": "https://api.dicebear.com/7.x/bottts/svg?seed=sparky",
            "voice_id": "en-US-Neural2-A",
            "ui_primary_color": "#3F51B5",
            "ui_secondary_color": "#5C6BC0",
            "age_band_min": 6,
            "age_band_max": 10,
            "base_energy_level": 8,
            "specialized_interests": ["space", "robots"],
            "preferred_skills": ["causal_reasoning"],
            "is_active": True,
            "tags": ["demo"],
            "created_at": now,
            "updated_at": now,
        },
        {
            "id": "luna_001",
            "name": "Luna",
            "description": "A magical cat who knows everything about nature.",
            "persona_prompt": "You are Luna, a calm and curious magical cat who helps children notice patterns in nature.",
            "greeting_message": "Meow! I'm Luna. What beautiful things shall we find today?",
            "avatar_url": "https://api.dicebear.com/7.x/adventurer/svg?seed=luna",
            "voice_id": "en-US-Neural2-B",
            "ui_primary_color": "#8E24AA",
            "ui_secondary_color": "#AB47BC",
            "age_band_min": 6,
            "age_band_max": 10,
            "base_energy_level": 6,
            "specialized_interests": ["animals", "forests"],
            "preferred_skills": ["prediction"],
            "is_active": True,
            "tags": ["demo"],
            "created_at": now,
            "updated_at": now,
        },
        {
            "id": "dexter_001",
            "name": "Dexter",
            "description": "A brave explorer who loves solving mysteries.",
            "persona_prompt": "You are Dexter, a confident explorer who frames conversations as clues to solve.",
            "greeting_message": "Aha! A new mystery! I'm Dexter, ready for action!",
            "avatar_url": "https://api.dicebear.com/7.x/avataaars/svg?seed=dexter",
            "voice_id": "en-US-Neural2-C",
            "ui_primary_color": "#E64A19",
            "ui_secondary_color": "#FF7043",
            "age_band_min": 7,
            "age_band_max": 11,
            "base_energy_level": 9,
            "specialized_interests": ["mysteries", "puzzles"],
            "preferred_skills": ["comparison"],
            "is_active": True,
            "tags": ["demo"],
            "created_at": now,
            "updated_at": now,
        },
    ]


async def seed_characters(db) -> int:
    now = datetime.utcnow()
    count = 0
    for doc in _character_docs(now):
        updatable = {k: v for k, v in doc.items() if k != "created_at"}
        await db.characters.update_one(
            {"id": doc["id"]},
            {"$set": updatable, "$setOnInsert": {"created_at": now}},
            upsert=True,
        )
        count += 1
    return count


async def seed_parent(db) -> None:
    """Seed a demo parent account."""
    now = datetime.utcnow()
    parent_id = "demo_parent_001"
    email = "demo@idmo.dev"

    doc = {
        "parent_id": parent_id,
        "email": email,
        "hashed_password": hash_password("demo1234"),
        "name": "Demo Parent",
        "relationship": "parent",
        "preferred_language": "en",
        "timezone": "Asia/Kolkata",
        "is_admin": True,
        "is_active": True,
        "child_ids": ["demo_child_001"],
        "auth_methods": [
            {
                "method_type": "password",
                "linked_at": now,
            }
        ],
        "created_at": now,
        "updated_at": now,
    }

    updatable = {k: v for k, v in doc.items() if k != "created_at"}
    await db.parents.update_one(
        {"parent_id": parent_id},
        {"$set": updatable, "$setOnInsert": {"created_at": now}},
        upsert=True,
    )

    # Ensure demo child has parent_id set
    await db.children.update_one(
        {"child_id": "demo_child_001"},
        {"$set": {"parent_id": parent_id}},
    )

    print(f"Seeded demo parent: {email} / demo1234 (admin={True})")


async def seed_conversation(db) -> None:
    persistence = PersistenceService(db)
    child_id = "demo_child_001"
    session_id = "demo_session_001"
    message_id = "demo_msg_001"

    await persistence.ensure_child(child_id)
    await persistence.update_child(
        child_id,
        {
            "name": "Little Explorer",
            "age": 8,
            "memory_opt_in": True,
            "interest_graph": {
                "core_obsessions": ["space", "mysteries"],
                "current_hooks": ["rockets", "clues"],
                "entry_points": ["moon", "maps"],
            },
        },
    )
    await persistence.ensure_session(session_id=session_id, child_id=child_id, character_id="sparky_001")

    await db.turns.delete_many({"message_id": message_id})
    await db.assessments.delete_many({"message_id": message_id})

    await persistence.create_turn(
        session_id=session_id,
        child_id=child_id,
        message_id=message_id,
        user_text="Why does the moon change shape?",
    )
    await persistence.complete_turn(
        message_id=message_id,
        response_text="Great question! The moon looks different because we see different sunlit parts as it orbits Earth.",
        meta={
            "mode": "free_conversation",
            "energy_level": 8,
            "should_assess": True,
            "skill_attempted": {
                "skill_id": "causal_reasoning",
                "skill_name": "Causal Reasoning",
                "context": "Explained phase changes as cause and effect.",
                "confidence": 0.83,
            },
        },
    )
    await persistence.create_assessment(
        child_id=child_id,
        session_id=session_id,
        message_id=message_id,
        skill_attempted={
            "skill_id": "causal_reasoning",
            "skill_name": "Causal Reasoning",
            "context": "Explained phase changes as cause and effect.",
            "confidence": 0.83,
        },
        label="pending",
    )


async def main(seed_only: str) -> None:
    settings = get_settings()
    if not settings.mongo_enabled:
        raise RuntimeError("mongo_enabled=false; enable MongoDB in .env before seeding.")

    db = await connect_mongo()
    if db is None:
        raise RuntimeError("MongoDB connection failed.")

    try:
        if seed_only in ("characters", "all"):
            seeded = await seed_characters(db)
            print(f"Seeded/upserted {seeded} characters.")
        if seed_only in ("conversation", "all"):
            await seed_conversation(db)
            print("Seeded demo child/session/turn/assessment data.")
        if seed_only in ("parent", "all"):
            await seed_parent(db)
    finally:
        await disconnect_mongo()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Seed demo MongoDB data for backend collections.")
    parser.add_argument(
        "--only",
        choices=["all", "characters", "conversation", "parent"],
        default="all",
        help="Seed only a subset of demo data.",
    )
    args = parser.parse_args()
    asyncio.run(main(args.only))
