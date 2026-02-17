#!/usr/bin/env python3
"""Reset password for test user."""
import asyncio
import sys
from pathlib import Path

sys.path.append(str(Path(__file__).resolve().parents[1]))

from app.db.mongo import connect_mongo, disconnect_mongo
from app.services.auth_service import hash_password
from app.logger import get_logger

logger = get_logger(__name__)

TEST_EMAIL = "shivam@idmo.dev"
TEST_PASSWORD = "Shivam123@password"


async def reset_password():
    """Reset password for test user."""
    print("Connecting to database...")
    db = await connect_mongo()

    try:
        # Find the user
        print(f"Looking for user: {TEST_EMAIL}")
        parent = await db.parents.find_one({"email": TEST_EMAIL})
        if not parent:
            print(f"❌ User {TEST_EMAIL} not found")
            return False

        print(f"Found user: {parent.get('parent_id')}")

        # Update password
        print(f"Hashing password: {TEST_PASSWORD}")
        hashed = hash_password(TEST_PASSWORD)
        print(f"Updating database...")
        result = await db.parents.update_one(
            {"email": TEST_EMAIL},
            {"$set": {"hashed_password": hashed}}
        )

        if result.modified_count > 0:
            print(f"✅ Password reset successful for {TEST_EMAIL}")
            print(f"   Email: {TEST_EMAIL}")
            print(f"   Password: {TEST_PASSWORD}")
            return True
        else:
            print("⚠️  No changes made - password might already be set to this value")
            return True

    except Exception as e:
        print(f"❌ Error resetting password: {e}")
        import traceback
        traceback.print_exc()
        return False
    finally:
        await disconnect_mongo()
        print("Done")


if __name__ == "__main__":
    success = asyncio.run(reset_password())
    sys.exit(0 if success else 1)
