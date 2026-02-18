"""Voice interaction API routes."""
from __future__ import annotations

import base64
import uuid
from fastapi import APIRouter, Depends, File, Form, HTTPException, UploadFile

from app.config import get_settings
from app.logger import get_logger
from app.services.audio_factory import get_stt_service, get_tts_service
from app.services.persistence_service import PersistenceService
from app.services.orchestration import OrchestrationService
from app.services.dependencies import get_orchestration_service, get_persistence_service
from app.api.deps import get_current_parent, verify_session_child

logger = get_logger(__name__)

router = APIRouter(prefix="/api/v1/voice", tags=["voice"])

@router.post("/turn")
async def voice_turn(
    child_id: str = Form(...),
    session_id: str = Form(...),
    audio: UploadFile = File(...),
    parent: dict = Depends(get_current_parent),
    persistence: PersistenceService = Depends(get_persistence_service),
    orchestration_service: OrchestrationService = Depends(get_orchestration_service),
) -> dict:
    # Child-scoped: verify session belongs to child AND parent owns that child
    session_doc = await verify_session_child(session_id, parent, expected_child_id=child_id)

    settings = get_settings()

    audio_bytes = await audio.read()
    if not audio_bytes:
        raise HTTPException(status_code=400, detail="Empty audio file")

    mime_type = audio.content_type or "audio/wav"
    message_id = str(uuid.uuid4())

    character_id = session_doc.get("character_id") if session_doc else None
    await persistence.ensure_child(child_id)
    await persistence.ensure_session(session_id, child_id, None)

    # Transcribe
    try:
        stt = get_stt_service()
        transcript = stt.transcribe(
            audio_bytes,
            mime_type=mime_type,
            filename=audio.filename or "audio",
        )
    except Exception as e:
        logger.exception("STT Transcription failed")
        raise HTTPException(status_code=500, detail="Failed to process audio")

    if not transcript:
        raise HTTPException(status_code=422, detail="No speech detected in audio")

    await persistence.create_turn(
        session_id=session_id,
        child_id=child_id,
        message_id=message_id,
        user_text=transcript,
    )

    # Claude response
    history = await persistence.get_recent_conversation_history(session_id=session_id, limit=10)
    response = await orchestration_service.get_conversation_response(
        session_id=session_id,
        child_id=child_id,
        user_message=transcript,
        conversation_history=history,
        child_profile=None,
        character_id=character_id,
    )
    response_text = response.get("response_text", "")

    # Persist turn completion + assessment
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
    tts_error = None
    sample_rate = settings.kokoro_sample_rate
    if settings.tts_enabled:
        try:
            tts = get_tts_service()
            wav_bytes, sample_rate = tts.synthesize(response_text)
            audio_b64 = base64.b64encode(wav_bytes).decode("ascii")
        except Exception as e:
            logger.exception("TTS Synthesis failed")
            # Detect 429 Resource Exhausted / Quota Exceeded
            if "429" in str(e) or "quota" in str(e).lower():
                tts_error = "quota_exceeded"
            else:
                tts_error = "synthesis_failed"

    return {
        "message_id": message_id,
        "transcript": transcript,
        "response_text": response_text,
        "audio_base64": audio_b64,
        "sample_rate": sample_rate,
        "tts_error": tts_error,
    }
