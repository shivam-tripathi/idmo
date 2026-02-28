"""Tests for the voice API routes."""
from __future__ import annotations

from types import SimpleNamespace

import pytest
from fastapi import HTTPException
from unittest.mock import AsyncMock, MagicMock, patch

from app.api.routes.voice import (
    _enforce_stt_rate_limit,
    _validated_streaming_output_format,
    get_streaming_stt_token,
    get_voice_config,
    voice_turn,
)


class FakePersistence:
    def __init__(self):
        self.last_created_turn = {}
        self.complete_turn_meta = {}
        self.assessment = []

    async def ensure_child(self, child_id: str) -> None:
        self.child_id = child_id

    async def ensure_session(self, session_id: str, child_id: str, character_id: str | None) -> None:
        self.session_id = session_id
        self.character_id = character_id

    async def create_turn(self, **kwargs) -> None:
        self.last_created_turn = kwargs

    async def get_recent_conversation_history(self, *, session_id: str, limit: int) -> list[dict]:
        self.history_session = session_id
        return []

    async def complete_turn(self, *, message_id: str, response_text: str, meta: dict) -> None:
        self.complete_turn_meta = meta

    async def create_assessment(self, *, child_id: str, session_id: str, message_id: str, skill_attempted: dict) -> None:
        self.assessment.append((child_id, skill_attempted))

    async def record_skill_attempt(self, *, child_id: str, skill_id: str | None, confidence: float, evidence: str | None) -> None:
        self.skill_record = (child_id, skill_id, confidence, evidence)


class FakeOrchestration:
    async def get_conversation_response(
        self,
        *,
        session_id: str,
        child_id: str,
        user_message: str,
        conversation_history: list[dict],
        child_profile: dict | None,
        character_id: str | None,
    ) -> dict:
        return {
            "response_text": f"Echo: {user_message}",
            "mode": "guided",
            "energy_level": 5,
            "should_assess": True,
            "skill_attempted": {
                "skill_id": "compare-sets",
                "confidence": 0.7,
                "context": "sample context",
            },
            "active_skills": [{"skill_id": "compare-sets"}],
        }

    async def get_conversation_response_from_audio(
        self,
        *,
        session_id: str,
        child_id: str,
        audio_bytes: bytes,
        audio_mime_type: str,
        audio_filename: str | None,
        conversation_history: list[dict],
        child_profile: dict | None,
        character_id: str | None,
    ) -> dict:
        return {
            "response_text": "Echo from audio",
            "mode": "guided",
            "energy_level": 5,
            "should_assess": False,
            "skill_attempted": None,
            "active_skills": [],
        }


class FailingAudioOrchestration(FakeOrchestration):
    async def get_conversation_response_from_audio(
        self,
        *,
        session_id: str,
        child_id: str,
        audio_bytes: bytes,
        audio_mime_type: str,
        audio_filename: str | None,
        conversation_history: list[dict],
        child_profile: dict | None,
        character_id: str | None,
    ) -> dict:
        raise RuntimeError("429 RESOURCE_EXHAUSTED")


class FakeTTS:
    def __init__(self):
        self.calls: list[str] = []

    def synthesize(self, text: str) -> tuple[bytes, int]:
        self.calls.append(text)
        return b"\x00\x01", 24000


async def run_in_threadpool_sync(fn, *args, **kwargs):
    return fn(*args, **kwargs)


@pytest.fixture
def base_settings():
    return SimpleNamespace(
        stt_provider="elevenlabs",
        tts_provider="elevenlabs",
        elevenlabs_enable_streaming_stt=True,
        elevenlabs_stt_model="scribe_v2",
        tts_enabled=True,
        kokoro_sample_rate=24000,
        elevenlabs_api_key="eleven-key",
        voice_processing_mode="transcript_first",
        voice_background_transcription=True,
        orchestration_supports_audio_input=False,
    )


@pytest.mark.asyncio
async def test_get_voice_config_reflects_streaming_toggle(base_settings):
    with patch("app.api.routes.voice.get_settings", return_value=base_settings):
        config = await get_voice_config(parent={"parent_id": "p"})

    assert config["stt_provider"] == "elevenlabs"
    assert config["tts_provider"] == "elevenlabs"
    assert config["streaming_stt_enabled"] is True
    assert config["stt_model"] == "scribe_v2_realtime"


@pytest.mark.asyncio
async def test_get_voice_config_disables_streaming_when_off(base_settings):
    base_settings.elevenlabs_enable_streaming_stt = False
    base_settings.stt_provider = "openai"
    with patch("app.api.routes.voice.get_settings", return_value=base_settings):
        config = await get_voice_config(parent={"parent_id": "p"})

    assert config["streaming_stt_enabled"] is False
    assert config["stt_model"] is None


@pytest.mark.asyncio
async def test_get_voice_config_disables_streaming_in_audio_passthrough_mode(base_settings):
    base_settings.voice_processing_mode = "llm_audio_passthrough"
    base_settings.orchestration_supports_audio_input = True
    with patch("app.api.routes.voice.get_settings", return_value=base_settings):
        config = await get_voice_config(parent={"parent_id": "p"})

    assert config["streaming_stt_enabled"] is False
    assert config["llm_audio_passthrough_enabled"] is True
    assert config["voice_processing_mode"] == "llm_audio_passthrough"


@pytest.mark.asyncio
async def test_voice_turn_streaming_persists_metadata(base_settings):
    persistence = FakePersistence()
    orchestration = FakeOrchestration()
    tts = FakeTTS()

    verify_called = AsyncMock(return_value={"session_id": "sess", "child_id": "child", "character_id": "sparky"})
    with patch("app.api.routes.voice.get_settings", return_value=base_settings), patch(
        "app.api.routes.voice.verify_session_child",
        verify_called,
    ), patch(
        "app.api.routes.voice.get_persistence_service",
        return_value=persistence,
    ), patch(
        "app.api.routes.voice.get_orchestration_service",
        return_value=orchestration,
    ), patch(
        "app.api.routes.voice.get_tts_service",
        return_value=tts,
    ), patch(
        "app.api.routes.voice.run_in_threadpool",
        new=run_in_threadpool_sync,
    ):
        response = await voice_turn(
            child_id="child",
            session_id="sess",
            transcript="  hello voice  ",
            audio=None,
            parent={"parent_id": "p"},
            persistence=persistence,
            orchestration_service=orchestration,
        )

    assert response["transcript"] == "hello voice"
    assert response["response_text"] == "Echo: hello voice"
    assert response["mode"] == "guided"
    assert response["energy_level"] == 5
    assert response["active_skills"] == [{"skill_id": "compare-sets"}]
    assert persistence.last_created_turn["user_text"] == "hello voice"
    assert persistence.complete_turn_meta["mode"] == "guided"
    assert response["audio_base64"] is not None
    assert persistence.skill_record[1] == "compare-sets"
    assert tts.calls == ["Echo: hello voice"]


@pytest.mark.asyncio
async def test_voice_turn_audio_passthrough_logs_transcript_and_uses_audio_delegate(base_settings):
    base_settings.voice_processing_mode = "llm_audio_passthrough"
    base_settings.orchestration_supports_audio_input = True
    persistence = FakePersistence()
    orchestration = FakeOrchestration()
    tts = FakeTTS()
    mock_stt = MagicMock()
    mock_stt.transcribe.return_value = "background transcript"

    audio = SimpleNamespace(
        filename="sample.wav",
        content_type="audio/wav",
        read=AsyncMock(return_value=b"\x01\x02"),
    )

    verify_called = AsyncMock(
        return_value={"session_id": "sess", "child_id": "child", "character_id": "sparky"}
    )
    with patch("app.api.routes.voice.get_settings", return_value=base_settings), patch(
        "app.api.routes.voice.verify_session_child",
        verify_called,
    ), patch(
        "app.api.routes.voice.get_tts_service",
        return_value=tts,
    ), patch(
        "app.api.routes.voice.get_stt_service",
        return_value=mock_stt,
    ), patch(
        "app.api.routes.voice.run_in_threadpool",
        new=run_in_threadpool_sync,
    ):
        response = await voice_turn(
            child_id="child",
            session_id="sess",
            transcript=None,
            audio=audio,
            parent={"parent_id": "p"},
            persistence=persistence,
            orchestration_service=orchestration,
        )

    assert response["transcript"] == "background transcript"
    assert response["response_text"] == "Echo from audio"
    assert persistence.last_created_turn["user_text"] == "background transcript"
    assert persistence.complete_turn_meta["voice_processing_mode"] == "llm_audio_passthrough"


@pytest.mark.asyncio
async def test_voice_turn_passthrough_mode_falls_back_when_backend_unsupported(base_settings):
    base_settings.voice_processing_mode = "llm_audio_passthrough"
    base_settings.orchestration_supports_audio_input = False
    persistence = FakePersistence()
    orchestration = FakeOrchestration()
    tts = FakeTTS()
    mock_stt = MagicMock()
    mock_stt.transcribe.return_value = "fallback transcript"

    audio = SimpleNamespace(
        filename="sample.wav",
        content_type="audio/wav",
        read=AsyncMock(return_value=b"\x01\x02"),
    )

    verify_called = AsyncMock(
        return_value={"session_id": "sess", "child_id": "child", "character_id": "sparky"}
    )
    with patch("app.api.routes.voice.get_settings", return_value=base_settings), patch(
        "app.api.routes.voice.verify_session_child",
        verify_called,
    ), patch(
        "app.api.routes.voice.get_tts_service",
        return_value=tts,
    ), patch(
        "app.api.routes.voice.get_stt_service",
        return_value=mock_stt,
    ), patch(
        "app.api.routes.voice.run_in_threadpool",
        new=run_in_threadpool_sync,
    ):
        response = await voice_turn(
            child_id="child",
            session_id="sess",
            transcript=None,
            audio=audio,
            parent={"parent_id": "p"},
            persistence=persistence,
            orchestration_service=orchestration,
        )

    assert response["transcript"] == "fallback transcript"
    assert response["response_text"] == "Echo: fallback transcript"
    assert persistence.last_created_turn["user_text"] == "fallback transcript"


@pytest.mark.asyncio
async def test_voice_turn_passthrough_runtime_failure_falls_back_to_transcript_flow(base_settings):
    base_settings.voice_processing_mode = "llm_audio_passthrough"
    base_settings.orchestration_supports_audio_input = True
    persistence = FakePersistence()
    orchestration = FailingAudioOrchestration()
    tts = FakeTTS()
    mock_stt = MagicMock()
    mock_stt.transcribe.return_value = "fallback after 429"

    audio = SimpleNamespace(
        filename="sample.wav",
        content_type="audio/wav",
        read=AsyncMock(return_value=b"\x01\x02"),
    )

    verify_called = AsyncMock(
        return_value={"session_id": "sess", "child_id": "child", "character_id": "sparky"}
    )
    with patch("app.api.routes.voice.get_settings", return_value=base_settings), patch(
        "app.api.routes.voice.verify_session_child",
        verify_called,
    ), patch(
        "app.api.routes.voice.get_tts_service",
        return_value=tts,
    ), patch(
        "app.api.routes.voice.get_stt_service",
        return_value=mock_stt,
    ), patch(
        "app.api.routes.voice.run_in_threadpool",
        new=run_in_threadpool_sync,
    ):
        response = await voice_turn(
            child_id="child",
            session_id="sess",
            transcript=None,
            audio=audio,
            parent={"parent_id": "p"},
            persistence=persistence,
            orchestration_service=orchestration,
        )

    assert response["transcript"] == "fallback after 429"
    assert response["response_text"] == "Echo: fallback after 429"
    assert persistence.last_created_turn["user_text"] == "fallback after 429"


@pytest.mark.asyncio
async def test_get_streaming_stt_token_requires_configuration(base_settings):
    base_settings.elevenlabs_enable_streaming_stt = False
    base_settings.stt_provider = "openai"
    with patch("app.api.routes.voice.get_settings", return_value=base_settings):
        with pytest.raises(HTTPException):
            await get_streaming_stt_token(parent={"parent_id": "p"})


@pytest.mark.asyncio
async def test_get_streaming_stt_token_returns_token(base_settings):
    token_obj = SimpleNamespace(token="realtime-token")

    class DummyTokens:
        singleUse = SimpleNamespace(create=lambda name: token_obj)

    class DummyElevenLabs:
        def __init__(self, api_key: str):
            self.tokens = DummyTokens()

    with patch("app.api.routes.voice.get_settings", return_value=base_settings), patch(
        "elevenlabs.client.ElevenLabs",
        new=DummyElevenLabs,
    ):
        result = await get_streaming_stt_token(parent={"parent_id": "p"})

    assert result["token"] == "realtime-token"
    assert result["expires_in"] == 900


def test_streaming_tts_output_format_validation_rejects_unknown():
    with pytest.raises(HTTPException) as exc:
        _validated_streaming_output_format("bad_format")
    assert exc.value.status_code == 500


def test_streaming_tts_output_format_validation_rejects_ulaw():
    with pytest.raises(HTTPException) as exc:
        _validated_streaming_output_format("ulaw_8000")
    assert exc.value.status_code == 500


def test_stt_rate_limit_uses_shared_limiter():
    with patch("app.api.routes.voice.limiter.limiter.hit", return_value=False):
        with pytest.raises(HTTPException) as exc:
            _enforce_stt_rate_limit("parent-1")
    assert exc.value.status_code == 429
