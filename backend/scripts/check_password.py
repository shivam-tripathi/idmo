#!/usr/bin/env python3
"""Check password for test user."""
import asyncio
import sys
from pathlib import Path

sys.path.append(str(Path(__file__).resolve().parents[1]))

from app.db.mongo import connect_mongo, disconnect_mongo
from app.services.auth_service import verify_password

TEST_EMAIL = "shivam@idmo.dev"
TEST_PASSWORD = "Shivam123@password"


async def check_password():
    """Check password for test user."""
    db = await connect_mongo()

    try:
        # Find the user
        parent = await db.parents.find_one({"email": TEST_EMAIL})
        if not parent:
            print(f"User {TEST_EMAIL} not found")
            return

        print(f"User found: {TEST_EMAIL}")
        print(f"Parent ID: {parent.get('parent_id')}")

        # Check password
        hashed = parent.get("hashed_password")
        if hashed:
            is_valid = verify_password(TEST_PASSWORD, hashed)
            print(f"Password '{TEST_PASSWORD}' is valid: {is_valid}")
        else:
            print("No hashed_password field found")

    except Exception as e:
        print(f"Error: {e}")
        import traceback
        traceback.print_exc()
    finally:
        await disconnect_mongo()


if __name__ == "__main__":
    asyncio.run(check_password())
