"""Tests for the conversation API routes."""
from __future__ import annotations

import json

import pytest
from fastapi import HTTPException
from types import SimpleNamespace
from unittest.mock import AsyncMock, MagicMock, patch

from app.api.routes.conversation import MessageRequest, send_message


class FakePersistence:
    def __init__(self):
        self.history_requested = False
        self.limit_requested = None
        self.session_id = None

    async def get_recent_conversation_history(self, *, session_id: str, limit: int) -> list[dict]:
        self.history_requested = True
        self.limit_requested = limit
        self.session_id = session_id
        return [{"mock": "history"}]

    async def get_session(self, session_id: str) -> dict | None:
        return {"character_id": "sparky"}

    async def get_child(self, child_id: str) -> dict | None:
        return {
            "interest_graph": {"core_obsessions": ["math"]},
            "skill_ledger": {"active_skills": ["compare-sets"]},
            "age": 8,
        }


class FakeOrchestration:
    def __init__(self, chunks: list[dict]):
        self._chunks = chunks
        self.stream_calls = []

    async def stream_conversation(
        self,
        *,
        session_id: str,
        child_id: str,
        user_message: str,
        conversation_history: list[dict],
        child_profile,
        character_id: str | None,
    ):
        self.stream_calls.append(
            {
                "session_id": session_id,
                "child_id": child_id,
                "user_message": user_message,
                "character_id": character_id,
            }
        )
        for chunk in self._chunks:
            yield json.dumps(chunk)


@pytest.mark.asyncio
async def test_send_message_returns_response():
    fake_persistence = FakePersistence()
    response_payload = {"response_text": "Hello", "mode": "free_conversation", "energy_level": 3}
    orchestration = FakeOrchestration(
        [
            {"type": "progress"},
            {"type": "complete", "response": response_payload},
        ]
    )

    with patch("app.api.routes.conversation.get_persistence_service", return_value=fake_persistence), patch(
        "app.api.routes.conversation.get_orchestration_service",
        return_value=MagicMock(stream_conversation=orchestration.stream_conversation),
    ), patch(
        "app.api.routes.conversation.verify_session_child",
        AsyncMock(return_value={"session_id": "sess", "child_id": "child"}),
    ), patch(
        "app.api.routes.conversation.get_current_parent",
        return_value={"parent_id": "parent"},
    ):
        request = MessageRequest(child_id="child", session_id="sess", message="Hello world")
        result = await send_message(
            request=request,
            parent={"parent_id": "parent"},
            orchestration_service=orchestration,
        )

    assert result.response_text == "Hello"
    assert fake_persistence.history_requested is True
    assert fake_persistence.limit_requested == 10
    assert orchestration.stream_calls[0]["child_id"] == "child"


@pytest.mark.asyncio
async def test_send_message_raises_when_no_complete_chunk():
    fake_persistence = FakePersistence()
    orchestration = FakeOrchestration([{"type": "progress"}])

    with patch("app.api.routes.conversation.get_persistence_service", return_value=fake_persistence), patch(
        "app.api.routes.conversation.get_orchestration_service",
        return_value=MagicMock(stream_conversation=orchestration.stream_conversation),
    ), patch(
        "app.api.routes.conversation.verify_session_child",
        AsyncMock(return_value={"session_id": "sess", "child_id": "child"}),
    ), patch(
        "app.api.routes.conversation.get_current_parent",
        return_value={"parent_id": "parent"},
    ):
        request = MessageRequest(child_id="child", session_id="sess", message="Hello world")
        with pytest.raises(HTTPException):
            await send_message(
                request=request,
                parent={"parent_id": "parent"},
                orchestration_service=orchestration,
            )
