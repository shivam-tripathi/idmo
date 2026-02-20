"""Unit tests for Anthropic orchestration behavior."""

import json
from unittest.mock import AsyncMock, MagicMock

import pytest

from app.services.orchestration import AnthropicOrchestrationService
from app.schemas import ChildProfile


def _build_cursor(result):
    cursor = MagicMock()
    cursor.sort.return_value = cursor
    cursor.limit.return_value = cursor
    cursor.to_list = AsyncMock(return_value=result)
    return cursor


def _build_service():
    settings = MagicMock()
    settings.client_api_key = "test-key"
    settings.model_name = "test-model"
    settings.max_tokens = 300
    settings.temperature = 0.0

    safety_service = MagicMock()
    module_router = MagicMock()
    skill_injector = MagicMock()
    persistence = MagicMock()
    persistence.db = MagicMock()
    persistence.db.turns = MagicMock()
    persistence.db.sessions = MagicMock()
    persistence.db.sessions.update_one = AsyncMock()

    service = AnthropicOrchestrationService(
        settings=settings,
        safety_service=safety_service,
        module_router=module_router,
        skill_injector=skill_injector,
        persistence_service=persistence,
    )

    async def _delegate_stream(**kwargs):
        yield json.dumps({"type": "complete", "response": {"response_text": "ok"}})

    service._delegate = MagicMock()
    service._delegate.build_system_prompt = AsyncMock(return_value="BASE_PROMPT")
    service._delegate.stream_conversation = _delegate_stream

    return service, module_router, skill_injector, persistence


@pytest.fixture
def child_profile():
    return ChildProfile(
        child_id="child-1",
        age=8,
        interests=["space"],
        skill_ledger={},
        relationships={},
        active_skills=["causal_reasoning"],
        energy_history=[],
    )


class TestAnthropicOrchestrationService:
    @pytest.mark.asyncio
    async def test_routes_and_persists_module_context_from_id_field(self, child_profile):
        service, module_router, skill_injector, persistence = _build_service()
        module_router.route_to_module = AsyncMock(
            return_value={
                "selected_module": {"id": "mystery_box_01", "title": "Mystery Box", "match_score": 0.92},
                "bridge_text": "Let's open a mystery box!",
            }
        )
        skill_injector.select_injection = AsyncMock(return_value=None)

        persistence.db.turns.find.side_effect = [
            _build_cursor([{"meta": {"energy_level": 4}}]),
            _build_cursor([{"meta": {"skill_attempted": {"skill_id": "causal_reasoning"}}}]),
        ]

        chunks = []
        async for chunk in service.stream_conversation(
            session_id="s1",
            child_id="child-1",
            user_message="ok",
            conversation_history=[{"role": "user", "content": "ok"}],
            child_profile=child_profile,
        ):
            chunks.append(chunk)

        assert len(chunks) == 1
        module_router.route_to_module.assert_called_once()
        persistence.db.sessions.update_one.assert_awaited_once()
        persisted_module = persistence.db.sessions.update_one.await_args.args[1]["$set"]["module_context"]
        assert persisted_module["module_id"] == "mystery_box_01"

    @pytest.mark.asyncio
    async def test_does_not_inject_when_recent_injection_exists(self, child_profile):
        service, module_router, skill_injector, persistence = _build_service()
        module_router.route_to_module = AsyncMock(return_value=None)
        skill_injector.select_injection = AsyncMock(return_value={"skill_id": "causal_reasoning"})

        persistence.db.turns.find.side_effect = [
            _build_cursor([{"meta": {"energy_level": 8}}]),
            _build_cursor([{"meta": {"skill_attempted": {"skill_id": "causal_reasoning"}}}]),
        ]

        async for _ in service.stream_conversation(
            session_id="s2",
            child_id="child-1",
            user_message="I built a huge rocket with cardboard and tape today",
            conversation_history=[
                {"role": "user", "content": "I built a huge rocket with cardboard and tape today"}
            ],
            child_profile=child_profile,
        ):
            pass

        skill_injector.select_injection.assert_not_called()

    @pytest.mark.asyncio
    async def test_low_substance_turn_routes_even_with_high_energy(self, child_profile):
        service, module_router, skill_injector, persistence = _build_service()
        module_router.route_to_module = AsyncMock(return_value=None)
        skill_injector.select_injection = AsyncMock(return_value=None)

        persistence.db.turns.find.side_effect = [
            _build_cursor([{"meta": {"energy_level": 8}}]),
            _build_cursor([{"meta": {}}]),
        ]

        async for _ in service.stream_conversation(
            session_id="s3",
            child_id="child-1",
            user_message="ok",
            conversation_history=[{"role": "user", "content": "ok"}],
            child_profile=child_profile,
        ):
            pass

        module_router.route_to_module.assert_called_once()
