#!/usr/bin/env python3
"""Check learning tracks in database."""
import asyncio
import sys
from pathlib import Path

sys.path.append(str(Path(__file__).resolve().parents[1]))

from app.db.mongo import connect_mongo, disconnect_mongo

CHILD_ID = "demo_child_001"


async def check_tracks():
    """Check learning tracks."""
    db = await connect_mongo()

    try:
        # Check all tracks
        print("=== All Learning Tracks ===")
        tracks = await db.learning_tracks.find({"is_active": True}).to_list(length=100)
        print(f"Found {len(tracks)} active tracks")
        for track in tracks:
            print(f"\nTrack: {track.get('title')}")
            print(f"  ID: {track.get('track_id')}")
            print(f"  Subject: {track.get('subject')}")
            print(f"  Grade: {track.get('grade_level')}")
            print(f"  Objectives: {len(track.get('objectives', []))}")

        # Check track assignments for demo child
        print(f"\n=== Track Assignments for {CHILD_ID} ===")
        assignments = await db.track_assignments.find(
            {"child_id": CHILD_ID}
        ).to_list(length=100)
        print(f"Found {len(assignments)} assignments")
        for assignment in assignments:
            print(f"\nAssignment: {assignment.get('assignment_id')}")
            print(f"  Track: {assignment.get('track_id')}")
            print(f"  Status: {assignment.get('status')}")
            print(f"  Current objective: {assignment.get('current_objective_id')}")

    except Exception as e:
        print(f"Error: {e}")
        import traceback
        traceback.print_exc()
    finally:
        await disconnect_mongo()


if __name__ == "__main__":
    asyncio.run(check_tracks())
