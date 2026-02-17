"""Seed rich demo data into MongoDB collections."""
from __future__ import annotations

import argparse
import asyncio
import sys
from datetime import date, datetime, time, timedelta
from pathlib import Path

sys.path.append(str(Path(__file__).resolve().parents[1]))

from app.config import get_settings
from app.db.mongo import connect_mongo, disconnect_mongo
from app.services.auth_service import hash_password


def _dt(days_ago: int = 0, hours_ago: int = 0) -> datetime:
    return datetime.utcnow() - timedelta(days=days_ago, hours=hours_ago)


def _iso_week_start_end(days_ago: int = 0) -> tuple[str, date, date]:
    today = (datetime.utcnow() - timedelta(days=days_ago)).date()
    iso = today.isocalendar()
    week_start = today - timedelta(days=today.weekday())
    week_end = week_start + timedelta(days=6)
    return f"{iso.year}-W{iso.week:02d}", week_start, week_end


async def seed_characters(db) -> int:
    now = datetime.utcnow()
    docs = [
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

    for doc in docs:
        await db.characters.update_one(
            {"id": doc["id"]},
            {"$set": {k: v for k, v in doc.items() if k != "created_at"}, "$setOnInsert": {"created_at": now}},
            upsert=True,
        )
    return len(docs)


def _parent_id_from_email(email: str) -> str:
    local = email.split("@")[0].strip().lower().replace(".", "_")
    return f"{local}_parent_001"


async def _resolve_parent_id(db, parent_email: str) -> str:
    existing = await db.parents.find_one({"email": parent_email})
    if existing and existing.get("parent_id"):
        return str(existing["parent_id"])
    return _parent_id_from_email(parent_email)


async def seed_parent_children(db, parent_email: str) -> str:
    now = datetime.utcnow()
    parent_id = await _resolve_parent_id(db, parent_email)
    existing_parent = await db.parents.find_one({"parent_id": parent_id})
    existing_child_ids = []
    if existing_parent:
        existing_child_ids = [str(cid) for cid in existing_parent.get("child_ids", [])]

    child_ids = ["demo_child_001", "demo_child_002"]
    merged_child_ids = list(dict.fromkeys([*child_ids, *existing_child_ids]))
    parent_doc = {
        "parent_id": parent_id,
        "email": parent_email,
        "name": (existing_parent or {}).get("name", "Demo Parent"),
        "relationship": (existing_parent or {}).get("relationship", "parent"),
        "preferred_language": (existing_parent or {}).get("preferred_language", "en"),
        "timezone": (existing_parent or {}).get("timezone", "Asia/Kolkata"),
        "is_admin": bool((existing_parent or {}).get("is_admin", False)),
        "is_active": True,
        "child_ids": merged_child_ids,
        "auth_methods": (existing_parent or {}).get("auth_methods") or [{"method_type": "password", "linked_at": now}],
        "updated_at": now,
    }
    update_doc = {"$set": parent_doc, "$setOnInsert": {"created_at": now}}
    
    # Always set/update password for the target demo account to ensure it's known
    update_doc["$set"]["hashed_password"] = hash_password("Shivam123@password")
    
    await db.parents.update_one({"parent_id": parent_id}, update_doc, upsert=True)

    children = [
        {
            "child_id": "demo_child_001",
            "name": "Aarav",
            "parent_id": parent_id,
            "age": 8,
            "memory_opt_in": True,
            "retention_days": 30,
            "pii_redaction_version": 1,
            "interest_graph": {
                "core_obsessions": ["space", "mysteries"],
                "current_hooks": ["rockets", "maps"],
                "entry_points": ["moon phases", "detective stories"],
            },
            "module_affinities": {
                "favorite_modules": ["why_chain", "story_builder"],
                "module_success_history": [{"module_id": "why_chain", "score": 0.86, "at": _dt(days_ago=2)}],
            },
            "skill_ledger": {
                "active_skills": ["causal_reasoning", "pattern_recognition", "comparison", "prediction"],
                "recent_attempts": [
                    {"skill_id": "causal_reasoning", "confidence": 0.88, "label": "independent", "timestamp": _dt(days_ago=1, hours_ago=3)},
                    {"skill_id": "comparison", "confidence": 0.71, "label": "scaffolded", "timestamp": _dt(days_ago=1, hours_ago=1)},
                ],
                "success_rate": {
                    "causal_reasoning": {"attempts": 22, "successes": 17},
                    "pattern_recognition": {"attempts": 5, "successes": 3},
                    "comparison": {"attempts": 8, "successes": 5},
                    "prediction": {"attempts": 6, "successes": 4},
                },
            },
            "relationship_history": {
                "nicknames": ["Captain Curious"],
                "shared_memories": ["Loved solving the moon mystery with Sparky."],
                "energy_preference": "high",
            },
            "active_track_ids": ["demo_assign_frac_001"],
            "updated_at": now,
        },
        {
            "child_id": "demo_child_002",
            "name": "Mira",
            "parent_id": parent_id,
            "age": 7,
            "memory_opt_in": True,
            "retention_days": 21,
            "pii_redaction_version": 1,
            "interest_graph": {
                "core_obsessions": ["animals", "stories"],
                "current_hooks": ["forest tales", "word games"],
                "entry_points": ["cat stories", "nature facts"],
            },
            "module_affinities": {
                "favorite_modules": ["guided_reflection"],
                "module_success_history": [{"module_id": "guided_reflection", "score": 0.8, "at": _dt(days_ago=3)}],
            },
            "skill_ledger": {
                "active_skills": ["causal_reasoning", "prediction", "memory"],
                "recent_attempts": [
                    {"skill_id": "causal_reasoning", "confidence": 0.82, "label": "independent", "timestamp": _dt(days_ago=1)},
                    {"skill_id": "prediction", "confidence": 0.77, "label": "independent", "timestamp": _dt(days_ago=2)}
                ],
                "success_rate": {
                    "causal_reasoning": {"attempts": 7, "successes": 5},
                    "prediction": {"attempts": 10, "successes": 7},
                    "memory": {"attempts": 5, "successes": 3},
                },
            },
            "relationship_history": {
                "nicknames": ["Nature Detective"],
                "shared_memories": ["Luna helped identify trees in a backyard adventure."],
                "energy_preference": "medium",
            },
            "active_track_ids": ["demo_assign_read_001"],
            "updated_at": now,
        },
    ]

    for child in children:
        await db.children.update_one(
            {"child_id": child["child_id"]},
            {"$set": child, "$setOnInsert": {"created_at": now}},
            upsert=True,
        )

    if existing_parent is None:
        print(f"Seeded demo parent: {parent_email} / Password123! (admin=False)")
    else:
        print(f"Updated existing parent seed context for: {parent_email}")
    return parent_id


async def seed_tracks(db) -> int:
    now = datetime.utcnow()
    tracks = [
        {
            "track_id": "demo_track_frac_001",
            "slug": "class-4-math-fractions-cbse",
            "title": "Fractions — Class 4 (CBSE)",
            "description": "Master fraction basics with visuals and real-world problems.",
            "subject": "math",
            "board": "CBSE",
            "grade_level": "Class 4",
            "age_range": [8, 10],
            "objectives": [
                {
                    "objective_id": "frac-what-01",
                    "title": "What is a Fraction",
                    "concept": "Fractions as equal parts of a whole",
                    "order": 1,
                    "prerequisites": [],
                    "assessment_criteria": "Explains numerator and denominator with an example.",
                    "difficulty": 1,
                    "estimated_turns": 8,
                    "hints": ["Use pizza slices", "Color visual parts"],
                    "tags": ["basics"],
                },
                {
                    "objective_id": "frac-equiv-02",
                    "title": "Equivalent Fractions",
                    "concept": "Different-looking fractions can be equal",
                    "order": 2,
                    "prerequisites": ["frac-what-01"],
                    "assessment_criteria": "Finds at least 2 equivalent forms for 1/2.",
                    "difficulty": 2,
                    "estimated_turns": 10,
                    "hints": ["Fraction bars", "Multiply top and bottom by same number"],
                    "tags": ["equivalence"],
                },
                {
                    "objective_id": "frac-compare-03",
                    "title": "Compare Fractions",
                    "concept": "Greater than/less than with like and unlike denominators",
                    "order": 3,
                    "prerequisites": ["frac-equiv-02"],
                    "assessment_criteria": "Correctly compares 4/6 vs 3/5 and similar pairs.",
                    "difficulty": 3,
                    "estimated_turns": 12,
                    "hints": ["Make common denominators", "Use number line"],
                    "tags": ["comparison"],
                },
            ],
            "total_objectives": 3,
            "estimated_hours": 3.5,
            "tags": ["math", "fractions", "demo"],
            "is_active": True,
            "created_by": "system",
            "updated_at": now,
            "deleted_at": None,
        },
        {
            "track_id": "demo_track_read_001",
            "slug": "reading-comprehension-age-7-8",
            "title": "Reading Comprehension (Age 7-8)",
            "description": "Practice finding main idea, character intent, and predictions.",
            "subject": "english",
            "board": None,
            "grade_level": "Age 7-8",
            "age_range": [7, 8],
            "objectives": [
                {
                    "objective_id": "read-main-01",
                    "title": "Find the Main Idea",
                    "concept": "Identify what the paragraph is mostly about",
                    "order": 1,
                    "prerequisites": [],
                    "assessment_criteria": "States main idea in one clear sentence.",
                    "difficulty": 2,
                    "estimated_turns": 10,
                    "hints": ["Ignore tiny details", "Ask: what repeats?"],
                    "tags": ["main-idea"],
                },
                {
                    "objective_id": "read-pred-02",
                    "title": "Make Predictions",
                    "concept": "Use clues to predict what happens next",
                    "order": 2,
                    "prerequisites": ["read-main-01"],
                    "assessment_criteria": "Gives prediction with textual clue.",
                    "difficulty": 3,
                    "estimated_turns": 11,
                    "hints": ["Find clue words", "Explain why"],
                    "tags": ["prediction"],
                },
            ],
            "total_objectives": 2,
            "estimated_hours": 2.5,
            "tags": ["reading", "english", "demo"],
            "is_active": True,
            "created_by": "system",
            "updated_at": now,
            "deleted_at": None,
        },
    ]

    for track in tracks:
        await db.learning_tracks.update_one(
            {"track_id": track["track_id"]},
            {"$set": {k: v for k, v in track.items() if k != "created_at"}, "$setOnInsert": {"created_at": now}},
            upsert=True,
        )
    return len(tracks)


async def seed_assignments(db, parent_id: str) -> int:
    now = datetime.utcnow()
    assignments = [
        {
            "assignment_id": "demo_assign_frac_001",
            "child_id": "demo_child_001",
            "track_id": "demo_track_frac_001",
            "assigned_by": parent_id,
            "status": "active",
            "current_objective_id": "frac-equiv-02",
            "objective_progress": [
                {
                    "objective_id": "frac-what-01",
                    "status": "mastered",
                    "attempts": 5,
                    "correct_attempts": 4,
                    "last_attempted_at": _dt(days_ago=4),
                    "mastered_at": _dt(days_ago=4),
                    "notes": ["Strong visual understanding."],
                },
                {
                    "objective_id": "frac-equiv-02",
                    "status": "in_progress",
                    "attempts": 4,
                    "correct_attempts": 2,
                    "last_attempted_at": _dt(days_ago=1),
                    "mastered_at": None,
                    "notes": ["Needs reminders to scale both numerator and denominator."],
                },
                {
                    "objective_id": "frac-compare-03",
                    "status": "not_started",
                    "attempts": 0,
                    "correct_attempts": 0,
                    "last_attempted_at": None,
                    "mastered_at": None,
                    "notes": [],
                },
            ],
            "started_at": _dt(days_ago=7),
            "paused_at": None,
            "completed_at": None,
            "updated_at": now,
        },
        {
            "assignment_id": "demo_assign_read_001",
            "child_id": "demo_child_002",
            "track_id": "demo_track_read_001",
            "assigned_by": parent_id,
            "status": "active",
            "current_objective_id": "read-pred-02",
            "objective_progress": [
                {
                    "objective_id": "read-main-01",
                    "status": "practiced",
                    "attempts": 4,
                    "correct_attempts": 3,
                    "last_attempted_at": _dt(days_ago=2),
                    "mastered_at": None,
                    "notes": ["Gets main idea with one prompt."],
                },
                {
                    "objective_id": "read-pred-02",
                    "status": "in_progress",
                    "attempts": 2,
                    "correct_attempts": 1,
                    "last_attempted_at": _dt(days_ago=1),
                    "mastered_at": None,
                    "notes": ["Good intuition, still needs evidence."],
                },
            ],
            "started_at": _dt(days_ago=5),
            "paused_at": None,
            "completed_at": None,
            "updated_at": now,
        },
    ]

    for assignment in assignments:
        await db.track_assignments.update_one(
            {"assignment_id": assignment["assignment_id"]},
            {"$set": assignment, "$setOnInsert": {"created_at": now}},
            upsert=True,
        )
    return len(assignments)


async def seed_sessions(db) -> int:
    now = datetime.utcnow()
    sessions = [
        {
            "session_id": "demo_session_001",
            "child_id": "demo_child_001",
            "character_id": "sparky_001",
            "created_at": _dt(days_ago=1, hours_ago=3),
            "last_message_at": _dt(days_ago=1, hours_ago=2),
            "status": "active",
            "summary": "Explored moon phases and practiced cause-effect reasoning.",
            "active_skills_snapshot": ["causal_reasoning", "comparison"],
            "module_context": {"module": "why_chain"},
            "academic_context_snapshot": {
                "assignment_id": "demo_assign_frac_001",
                "track_id": "demo_track_frac_001",
                "objective_id": "frac-equiv-02",
                "objective_title": "Equivalent Fractions",
            },
        },
        {
            "session_id": "demo_session_002",
            "child_id": "demo_child_001",
            "character_id": "dexter_001",
            "created_at": _dt(days_ago=3, hours_ago=1),
            "last_message_at": _dt(days_ago=3),
            "status": "active",
            "summary": "Solved a map puzzle by comparing distances and clues.",
            "active_skills_snapshot": ["comparison", "prediction"],
            "module_context": {"module": "story_builder"},
            "academic_context_snapshot": None,
        },
        {
            "session_id": "demo_session_003",
            "child_id": "demo_child_002",
            "character_id": "luna_001",
            "created_at": _dt(days_ago=2, hours_ago=2),
            "last_message_at": _dt(days_ago=2, hours_ago=1),
            "status": "active",
            "summary": "Read a short forest story and made evidence-based predictions.",
            "active_skills_snapshot": ["prediction"],
            "module_context": {"module": "guided_reflection"},
            "academic_context_snapshot": {
                "assignment_id": "demo_assign_read_001",
                "track_id": "demo_track_read_001",
                "objective_id": "read-pred-02",
                "objective_title": "Make Predictions",
            },
        },
    ]
    for session in sessions:
        await db.sessions.update_one({"session_id": session["session_id"]}, {"$set": session}, upsert=True)

    turns = [
        {
            "message_id": "demo_msg_001",
            "session_id": "demo_session_001",
            "child_id": "demo_child_001",
            "created_at": _dt(days_ago=1, hours_ago=3),
            "input": {"text_redacted": "Why does the moon look different each night?", "text_hash": "hash_demo_msg_001_in"},
            "output": {"text_redacted": "Because we see different sunlit parts as the moon moves around Earth.", "text_hash": "hash_demo_msg_001_out"},
            "final": True,
            "timestamps": {
                "input_received": _dt(days_ago=1, hours_ago=3),
                "first_token_at": _dt(days_ago=1, hours_ago=3),
                "completed_at": _dt(days_ago=1, hours_ago=3),
            },
            "meta": {
                "mode": "learning_track",
                "energy_level": 8,
                "skill_attempted": {
                    "skill_id": "causal_reasoning",
                    "skill_name": "Causal Reasoning",
                    "context": "Connected orbit and sunlight to moon phases.",
                    "confidence": 0.84,
                },
            },
            "redaction_version": 1,
        },
        {
            "message_id": "demo_msg_002",
            "session_id": "demo_session_001",
            "child_id": "demo_child_001",
            "created_at": _dt(days_ago=1, hours_ago=2),
            "input": {"text_redacted": "Is 1/2 same as 2/4?", "text_hash": "hash_demo_msg_002_in"},
            "output": {"text_redacted": "Yes! If you double top and bottom, the value stays the same.", "text_hash": "hash_demo_msg_002_out"},
            "final": True,
            "timestamps": {
                "input_received": _dt(days_ago=1, hours_ago=2),
                "first_token_at": _dt(days_ago=1, hours_ago=2),
                "completed_at": _dt(days_ago=1, hours_ago=2),
            },
            "meta": {
                "mode": "learning_track",
                "energy_level": 7,
                "skill_attempted": {
                    "skill_id": "comparison",
                    "skill_name": "Comparison",
                    "context": "Compared equivalent fractions.",
                    "confidence": 0.72,
                },
            },
            "redaction_version": 1,
        },
        {
            "message_id": "demo_msg_003",
            "session_id": "demo_session_003",
            "child_id": "demo_child_002",
            "created_at": _dt(days_ago=2, hours_ago=2),
            "input": {"text_redacted": "I think the rabbit will hide in the cave because it got dark.", "text_hash": "hash_demo_msg_003_in"},
            "output": {"text_redacted": "Great prediction! You used the clue that it got dark.", "text_hash": "hash_demo_msg_003_out"},
            "final": True,
            "timestamps": {
                "input_received": _dt(days_ago=2, hours_ago=2),
                "first_token_at": _dt(days_ago=2, hours_ago=2),
                "completed_at": _dt(days_ago=2, hours_ago=2),
            },
            "meta": {
                "mode": "learning_track",
                "energy_level": 6,
                "skill_attempted": {
                    "skill_id": "prediction",
                    "skill_name": "Prediction",
                    "context": "Prediction supported by context clues.",
                    "confidence": 0.77,
                },
            },
            "redaction_version": 1,
        },
    ]
    for turn in turns:
        await db.turns.update_one({"message_id": turn["message_id"]}, {"$set": turn}, upsert=True)

    assessments = [
        {
            "child_id": "demo_child_001",
            "session_id": "demo_session_001",
            "message_id": "demo_msg_001",
            "skill_id": "causal_reasoning",
            "skill_name": "Causal Reasoning",
            "confidence": 0.84,
            "context": "Explained why moon phases happen.",
            "label": "independent",
            "created_at": _dt(days_ago=1, hours_ago=3),
        },
        {
            "child_id": "demo_child_001",
            "session_id": "demo_session_001",
            "message_id": "demo_msg_002",
            "skill_id": "comparison",
            "skill_name": "Comparison",
            "confidence": 0.72,
            "context": "Compared equivalent fractions with mild support.",
            "label": "scaffolded",
            "created_at": _dt(days_ago=1, hours_ago=2),
        },
        {
            "child_id": "demo_child_002",
            "session_id": "demo_session_003",
            "message_id": "demo_msg_003",
            "skill_id": "prediction",
            "skill_name": "Prediction",
            "confidence": 0.77,
            "context": "Made prediction from narrative clue.",
            "label": "independent",
            "created_at": _dt(days_ago=2, hours_ago=2),
        },
    ]
    for item in assessments:
        await db.assessments.update_one({"message_id": item["message_id"]}, {"$set": item}, upsert=True)

    academic_assessments = [
        {
            "id": "demo_acad_001",
            "child_id": "demo_child_001",
            "session_id": "demo_session_001",
            "message_id": "demo_msg_002",
            "track_id": "demo_track_frac_001",
            "objective_id": "frac-equiv-02",
            "is_correct": True,
            "partial_credit": 1.0,
            "confidence": 0.86,
            "evidence": "Child identified 1/2 and 2/4 as equivalent.",
            "reasoning": "Correct equivalence understanding demonstrated.",
            "misconception_detected": None,
            "created_at": _dt(days_ago=1, hours_ago=2),
        },
        {
            "id": "demo_acad_002",
            "child_id": "demo_child_001",
            "session_id": "demo_session_002",
            "message_id": "demo_msg_004",
            "track_id": "demo_track_frac_001",
            "objective_id": "frac-equiv-02",
            "is_correct": False,
            "partial_credit": 0.5,
            "confidence": 0.79,
            "evidence": "Scaled numerator but forgot denominator once.",
            "reasoning": "Partial grasp; consistency issue remains.",
            "misconception_detected": "Thinks multiplying only numerator preserves value.",
            "created_at": _dt(days_ago=3, hours_ago=1),
        },
        {
            "id": "demo_acad_003",
            "child_id": "demo_child_002",
            "session_id": "demo_session_003",
            "message_id": "demo_msg_003",
            "track_id": "demo_track_read_001",
            "objective_id": "read-pred-02",
            "is_correct": True,
            "partial_credit": 1.0,
            "confidence": 0.82,
            "evidence": "Prediction included a supporting clue.",
            "reasoning": "Demonstrated objective criteria.",
            "misconception_detected": None,
            "created_at": _dt(days_ago=2, hours_ago=2),
        },
    ]
    for item in academic_assessments:
        await db.academic_assessments.update_one({"id": item["id"]}, {"$set": item}, upsert=True)

    return len(sessions)


async def seed_analytics(db) -> int:
    now = datetime.utcnow()
    session_summaries = [
        {
            "session_id": "demo_session_001",
            "child_id": "demo_child_001",
            "character_id": "sparky_001",
            "started_at": _dt(days_ago=1, hours_ago=3),
            "ended_at": _dt(days_ago=1, hours_ago=2),
            "duration_minutes": 22.0,
            "message_count": 4,
            "conversation_summary": "Discussed moon phases and equivalent fractions with strong engagement.",
            "key_moments": [
                {
                    "timestamp": _dt(days_ago=1, hours_ago=3),
                    "type": "insight",
                    "description": "Connected sunlight and moon orbit",
                    "evidence": "We only see the lit part that faces us.",
                    "context": "science",
                }
            ],
            "skills_practiced": [
                {
                    "skill_id": "causal_reasoning",
                    "skill_name": "Causal Reasoning",
                    "demonstrations": 5,
                    "trend": "up",
                    "examples": [
                        "Connected events logically during the session.",
                        "Explained moon phases using cause-effect."
                    ],
                }
            ],
            "academic_snapshot": {
                "track_id": "demo_track_frac_001",
                "track_title": "Fractions — Class 4 (CBSE)",
                "objective_id": "frac-equiv-02",
                "objective_title": "Equivalent Fractions",
                "progress_before": 1,
                "progress_after": 2,
                "mastered_in_session": False,
            },
            "energy_trend": [7, 8, 8, 7],
            "generated_at": now,
            "summary_version": 1,
        },
        {
            "session_id": "demo_session_003",
            "child_id": "demo_child_002",
            "character_id": "luna_001",
            "started_at": _dt(days_ago=2, hours_ago=2),
            "ended_at": _dt(days_ago=2, hours_ago=1),
            "duration_minutes": 18.0,
            "message_count": 2,
            "conversation_summary": "Practiced story prediction with evidence from text cues.",
            "key_moments": [],
            "skills_practiced": [
                {
                    "skill_id": "prediction",
                    "skill_name": "Prediction",
                    "demonstrations": 1,
                    "trend": "stable",
                    "examples": ["Predicted ending with clue support."],
                }
            ],
            "academic_snapshot": {
                "track_id": "demo_track_read_001",
                "track_title": "Reading Comprehension (Age 7-8)",
                "objective_id": "read-pred-02",
                "objective_title": "Make Predictions",
                "progress_before": 0,
                "progress_after": 1,
                "mastered_in_session": False,
            },
            "energy_trend": [6, 6, 7],
            "generated_at": now,
            "summary_version": 1,
        },
    ]
    for summary in session_summaries:
        await db.session_summaries.update_one(
            {"session_id": summary["session_id"]},
            {"$set": summary},
            upsert=True,
        )

    misconceptions = [
        {
            "id": "demo_misc_001",
            "child_id": "demo_child_001",
            "track_id": "demo_track_frac_001",
            "objective_id": "frac-equiv-02",
            "detected_at": _dt(days_ago=3, hours_ago=1),
            "description": "Child scales numerator but not denominator when creating equivalent fractions.",
            "evidence": {
                "session_id": "demo_session_002",
                "turns": [
                    {"role": "user", "content": "1/2 becomes 2/2", "timestamp": _dt(days_ago=3, hours_ago=1)},
                    {"role": "assistant", "content": "Let's try multiplying both numbers together.", "timestamp": _dt(days_ago=3, hours_ago=1)},
                ],
                "context": "Equivalent fractions practice",
            },
            "agent_correction": {
                "approach": "scaffolding",
                "explanation": "Used fraction bars to show both parts must scale equally.",
                "effectiveness": 0.7,
            },
            "status": "unreviewed",
            "parent_notes": None,
            "reviewed_at": None,
            "resolution_date": None,
        },
        {
            "id": "demo_misc_002",
            "child_id": "demo_child_002",
            "track_id": "demo_track_read_001",
            "objective_id": "read-pred-02",
            "detected_at": _dt(days_ago=4),
            "description": "Prediction made without citing textual clue.",
            "evidence": {
                "session_id": "demo_session_003",
                "turns": [
                    {"role": "user", "content": "I think it rains because maybe.", "timestamp": _dt(days_ago=4)},
                    {"role": "assistant", "content": "What clue in the story tells us that?", "timestamp": _dt(days_ago=4)},
                ],
                "context": "Reading prediction",
            },
            "agent_correction": {
                "approach": "alternative_explanation",
                "explanation": "Prompted for evidence words from passage.",
                "effectiveness": 0.8,
            },
            "status": "reviewed",
            "parent_notes": "Will practice clue spotting at bedtime reading.",
            "reviewed_at": _dt(days_ago=3),
            "resolution_date": None,
        },
    ]
    for item in misconceptions:
        await db.misconceptions.update_one({"id": item["id"]}, {"$set": item}, upsert=True)

    week, week_start, week_end = _iso_week_start_end()
    weekly_reports = [
        {
            "report_id": f"demo_child_001-{week}",
            "child_id": "demo_child_001",
            "week": week,
            "week_start": datetime.combine(week_start, time.min),
            "week_end": datetime.combine(week_end, time.min),
            "wins": [
                {
                    "type": "objective_mastered",
                    "title": "Great momentum in fractions",
                    "description": "Mastered fraction basics and progressing in equivalence.",
                    "icon": "🎯",
                    "date": _dt(days_ago=2),
                }
            ],
            "activity_summary": {
                "total_sessions": 3,
                "total_minutes": 58.0,
                "skills_practiced": 3,
                "objectives_completed": 1,
                "avg_energy_level": 7.3,
                "daily_breakdown": [
                    {"session_count": 1, "total_minutes": 22.0, "skills_practiced": 2, "objectives_mastered": 0, "avg_energy_level": 7.5},
                    {"session_count": 1, "total_minutes": 19.0, "skills_practiced": 1, "objectives_mastered": 1, "avg_energy_level": 7.0},
                    {"session_count": 1, "total_minutes": 17.0, "skills_practiced": 1, "objectives_mastered": 0, "avg_energy_level": 7.4},
                ],
            },
            "whats_next": [
                {
                    "type": "objective",
                    "title": "Compare fractions",
                    "description": "Start objective frac-compare-03.",
                    "estimated_date": datetime.combine(week_end, time.min),
                    "eta_sessions": 2,
                }
            ],
            "needs_attention": [
                {
                    "type": "misconception",
                    "title": "Equivalent fraction consistency",
                    "description": "Remind to scale numerator and denominator together.",
                    "severity": "medium",
                    "related_id": "demo_misc_001",
                    "action_url": "/misconceptions/demo_misc_001",
                }
            ],
            "detailed_breakdown": {"sessions": [], "skill_breakdown": {}, "track_progress": {}},
            "export_url": None,
            "generated_at": now,
        }
    ]
    for report in weekly_reports:
        await db.weekly_reports.update_one({"report_id": report["report_id"]}, {"$set": report}, upsert=True)
    return len(session_summaries) + len(misconceptions) + len(weekly_reports)


async def seed_notifications(db, parent_id: str) -> int:
    now = datetime.utcnow()
    prefs = {
        "parent_id": parent_id,
        "daily_summary": True,
        "weekly_digest": True,
        "milestone_alerts": True,
        "misconception_alerts": True,
        "email_enabled": True,
        "push_enabled": False,
        "quiet_hours_start": 22,
        "quiet_hours_end": 7,
    }
    await db.notification_preferences.update_one({"parent_id": parent_id}, {"$set": prefs}, upsert=True)

    notifications = [
        {
            "notification_id": "demo_notif_001",
            "parent_id": parent_id,
            "child_id": "demo_child_001",
            "type": "daily_summary",
            "title": "Today's learning summary",
            "body": "Aarav completed 1 focused session and practiced causal reasoning.",
            "data": {"session_count": 1},
            "sent_at": _dt(hours_ago=8),
            "read_at": None,
            "action_url": "/children/demo_child_001/daily-summary",
        },
        {
            "notification_id": "demo_notif_002",
            "parent_id": parent_id,
            "child_id": "demo_child_001",
            "type": "misconception",
            "title": "Learning challenge detected",
            "body": "Equivalent fractions need a quick recap.",
            "data": {"misconception_id": "demo_misc_001"},
            "sent_at": _dt(days_ago=1),
            "read_at": None,
            "action_url": "/children/demo_child_001/misconceptions/demo_misc_001",
        },
        {
            "notification_id": "demo_notif_003",
            "parent_id": parent_id,
            "child_id": "demo_child_002",
            "type": "weekly_digest",
            "title": "Weekly learning report",
            "body": "Mira had 2 learning wins this week.",
            "data": {"week": _iso_week_start_end()[0], "wins_count": 2},
            "sent_at": _dt(days_ago=2),
            "read_at": now,
            "action_url": "/children/demo_child_002/weekly-report",
        },
    ]
    for item in notifications:
        await db.notifications.update_one({"notification_id": item["notification_id"]}, {"$set": item}, upsert=True)
    return len(notifications) + 1


async def main(seed_only: str, parent_email: str) -> None:
    settings = get_settings()
    if not settings.mongo_enabled:
        raise RuntimeError("mongo_enabled=false; enable MongoDB in .env before seeding.")

    db = await connect_mongo()
    if db is None:
        raise RuntimeError("MongoDB connection failed.")

    try:
        resolved_parent_id = await _resolve_parent_id(db, parent_email)
        if seed_only in ("characters", "all"):
            count = await seed_characters(db)
            print(f"Seeded/upserted {count} characters.")
        if seed_only in ("parent", "profiles", "all"):
            resolved_parent_id = await seed_parent_children(db, parent_email)
            print("Seeded/upserted parent + child profiles.")
        if seed_only in ("tracks", "all"):
            count = await seed_tracks(db)
            print(f"Seeded/upserted {count} learning tracks.")
        if seed_only in ("assignments", "all"):
            count = await seed_assignments(db, resolved_parent_id)
            print(f"Seeded/upserted {count} track assignments.")
        if seed_only in ("conversation", "sessions", "all"):
            count = await seed_sessions(db)
            print(f"Seeded/upserted {count} sessions and linked turn/assessment data.")
        if seed_only in ("analytics", "all"):
            count = await seed_analytics(db)
            print(f"Seeded/upserted {count} analytics docs (summaries/misconceptions/reports).")
        if seed_only in ("notifications", "all"):
            count = await seed_notifications(db, resolved_parent_id)
            print(f"Seeded/upserted {count} notification docs.")
    finally:
        await disconnect_mongo()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Seed rich demo MongoDB data for backend collections.")
    parser.add_argument(
        "--only",
        choices=[
            "all",
            "characters",
            "parent",
            "profiles",
            "tracks",
            "assignments",
            "conversation",
            "sessions",
            "analytics",
            "notifications",
        ],
        default="all",
        help="Seed only a subset of demo data.",
    )
    parser.add_argument(
        "--parent-email",
        default="demo@idmo.dev",
        help="Parent email to associate seeded parent-scoped data with.",
    )
    args = parser.parse_args()
    asyncio.run(main(args.only, args.parent_email))
