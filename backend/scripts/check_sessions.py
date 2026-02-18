#!/usr/bin/env python3
"""Check sessions and turns for debug."""
import asyncio
import sys
from pathlib import Path
from datetime import datetime

sys.path.append(str(Path(__file__).resolve().parents[1]))

from app.db.mongo import connect_mongo, disconnect_mongo
from app.logger import get_logger

logger = get_logger(__name__)

CHILD_ID = "demo_child_001"


async def check_data():
    """Check sessions and turns."""
    print("Starting database check...")
    db = await connect_mongo()
    print("Connected to database")

    try:
        # Check sessions
        print(f"Checking sessions for child: {CHILD_ID}")
        sessions = await db.sessions.find(
            {"child_id": CHILD_ID}
        ).sort("created_at", -1).limit(5).to_list(length=5)

        print(f"Found {len(sessions)} sessions")
        for session in sessions:
            print(f"  Session: {session.get('session_id')}")
            print(f"    Created: {session.get('created_at')}")
            print(f"    Character: {session.get('character_id')}")
            print(f"    Turn count: {session.get('turn_count', 0)}")

        # Check turns
        print(f"\nChecking turns for child: {CHILD_ID}")
        turns = await db.turns.find(
            {"child_id": CHILD_ID}
        ).sort("timestamp", -1).limit(5).to_list(length=5)

        print(f"Found {len(turns)} turns")
        for turn in turns:
            print(f"  Turn: {turn.get('message_id')}")
            print(f"    Session: {turn.get('session_id')}")
            print(f"    Timestamp: {turn.get('timestamp')}")
            print(f"    User text: {turn.get('input', {}).get('text_redacted', 'N/A')[:50]}")
            print(f"    Response: {turn.get('output', {}).get('text_redacted', 'N/A')[:50]}")

        # Check today's date range
        today = datetime.now().replace(hour=0, minute=0, second=0, microsecond=0)
        print(f"\nChecking sessions created today ({today.date()})")
        today_sessions = await db.sessions.find({
            "child_id": CHILD_ID,
            "created_at": {"$gte": today}
        }).to_list(length=100)

        print(f"Found {len(today_sessions)} sessions created today")
        for session in today_sessions:
            print(f"  Session: {session.get('session_id')} at {session.get('created_at')}")

        # Check last hour
        from datetime import timedelta
        last_hour = datetime.now() - timedelta(hours=1)
        print(f"\nChecking sessions in last hour (since {last_hour})")
        recent_sessions = await db.sessions.find({
            "child_id": CHILD_ID,
            "created_at": {"$gte": last_hour}
        }).to_list(length=100)

        print(f"Found {len(recent_sessions)} sessions in last hour")
        for session in recent_sessions:
            print(f"  Session: {session.get('session_id')} at {session.get('created_at')}")

    except Exception as e:
        print(f"Error checking data: {e}")
        import traceback
        traceback.print_exc()
    finally:
        print("Disconnecting from database")
        await disconnect_mongo()
        print("Done")


if __name__ == "__main__":
    asyncio.run(check_data())
