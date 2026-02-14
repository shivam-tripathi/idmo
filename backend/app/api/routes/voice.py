"""Voice interaction API routes."""
from __future__ import annotations

import base64
import uuid
from fastapi import APIRouter, Depends, File, Form, HTTPException, UploadFile

from app.config import get_settings
from app.logger import get_logger
from app.services.audio_factory import get_stt_service, get_tts_service
from app.services.dependencies import get_claude_service, get_persistence_service
from app.api.deps import get_current_parent, verify_child_ownership

logger = get_logger(__name__)

router = APIRouter(prefix="/api/v1/voice", tags=["voice"])


@router.post("/turn")
async def voice_turn(
    child_id: str = Form(...),
    session_id: str = Form(...),
    audio: UploadFile = File(...),
    parent: dict = Depends(get_current_parent),
) -> dict:
    verify_child_ownership(parent, child_id)

    settings = get_settings()

    audio_bytes = await audio.read()
    if not audio_bytes:
        raise HTTPException(status_code=400, detail="Empty audio file")

    mime_type = audio.content_type or "audio/wav"
    message_id = str(uuid.uuid4())

    persistence = get_persistence_service()
    character_id = None
    if persistence is not None:
        # Verify session actually belongs to the claimed child
        session_doc = await persistence.get_session(session_id)
        if session_doc and session_doc.get("child_id") != child_id:
            raise HTTPException(status_code=403, detail="Session does not belong to this child")

        await persistence.ensure_child(child_id)
        await persistence.ensure_session(session_id, child_id, None)

        if session_doc is None:
            session_doc = await persistence.get_session(session_id)
        character_id = session_doc.get("character_id") if session_doc else None

    # Transcribe
    try:
        stt = get_stt_service()
    except RuntimeError as exc:
        raise HTTPException(status_code=400, detail=str(exc))
    transcript = stt.transcribe(
        audio_bytes,
        mime_type=mime_type,
        filename=audio.filename or "audio",
    )
    if not transcript:
        raise HTTPException(status_code=422, detail="Failed to transcribe audio")

    if persistence is not None:
        await persistence.create_turn(
            session_id=session_id,
            child_id=child_id,
            message_id=message_id,
            user_text=transcript,
        )

    # Claude response
    claude_service = get_claude_service()
    history = []
    if persistence is not None:
        history = await persistence.get_recent_conversation_history(session_id=session_id, limit=10)
    response = await claude_service.get_conversation_response(
        child_id=child_id,
        user_message=transcript,
        conversation_history=history,
        child_profile=None,
        character_id=character_id,
    )
    response_text = response.get("response_text", "")

    # Persist turn completion + assessment
    if persistence is not None:
        await persistence.complete_turn(
            message_id=message_id,
            response_text=response_text,
            meta={
                "mode": response.get("mode"),
                "energy_level": response.get("energy_level"),
                "should_assess": response.get("should_assess"),
                "safety_flags": response.get("safety_flags"),
                "module_id": response.get("module_id"),
                "skill_attempted": response.get("skill_attempted"),
            },
        )

        if response.get("should_assess") and response.get("skill_attempted"):
            await persistence.create_assessment(
                child_id=child_id,
                session_id=session_id,
                message_id=message_id,
                skill_attempted=response.get("skill_attempted"),
            )
            await persistence.record_skill_attempt(
                child_id=child_id,
                skill_id=response.get("skill_attempted", {}).get("skill_id"),
                confidence=float(response.get("skill_attempted", {}).get("confidence", 0.0) or 0.0),
                evidence=response.get("skill_attempted", {}).get("context"),
            )

    # TTS
    audio_b64 = None
    sample_rate = settings.kokoro_sample_rate
    if settings.tts_enabled:
        try:
            tts = get_tts_service()
        except RuntimeError as exc:
            raise HTTPException(status_code=400, detail=str(exc))
        wav_bytes, sample_rate = tts.synthesize(response_text)
        audio_b64 = base64.b64encode(wav_bytes).decode("ascii")

    return {
        "message_id": message_id,
        "transcript": transcript,
        "response_text": response_text,
        "audio_base64": audio_b64,
        "sample_rate": sample_rate,
    }
