"""Voice interaction API routes."""
from __future__ import annotations

import base64
import uuid
from fastapi import APIRouter, File, Form, HTTPException, UploadFile

from app.config import get_settings
from app.db.mongo import get_db
from app.logger import get_logger
from app.services.claude_service import ClaudeService
from app.services.gemini_audio_service import GeminiAudioService
from app.services.openai_audio_service import (
    OpenAISpeechToTextService,
    OpenAITextToSpeechService,
)
from app.services.persistence_service import PersistenceService
from app.services.safety_service import SafetyService
from app.services.tts_service import KokoroTTSService

logger = get_logger(__name__)

router = APIRouter(prefix="/api/v1/voice", tags=["voice"])


@router.post("/turn")
async def voice_turn(
    child_id: str = Form(...),
    session_id: str = Form(...),
    audio: UploadFile = File(...),
) -> dict:
    settings = get_settings()

    audio_bytes = await audio.read()
    if not audio_bytes:
        raise HTTPException(status_code=400, detail="Empty audio file")

    mime_type = audio.content_type or "audio/wav"
    message_id = str(uuid.uuid4())

    db = get_db()
    persistence = PersistenceService(db) if db is not None else None
    if persistence is not None:
        await persistence.ensure_child(child_id)
        await persistence.ensure_session(session_id, child_id)

    # Transcribe
    transcript = ""
    if settings.stt_provider == "gemini":
        gemini = GeminiAudioService(settings)
        transcript = gemini.transcribe(audio_bytes, mime_type=mime_type)
    elif settings.stt_provider == "openai":
        openai_stt = OpenAISpeechToTextService(settings)
        transcript = openai_stt.transcribe(
            audio_bytes,
            mime_type=mime_type,
            filename=audio.filename or "audio",
        )
    else:
        raise HTTPException(status_code=400, detail="Unsupported STT provider")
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
    safety_service = SafetyService()
    claude_service = ClaudeService(settings, safety_service)
    history = []
    if persistence is not None:
        history = await persistence.get_recent_conversation_history(session_id=session_id, limit=10)
    response = await claude_service.get_conversation_response(
        child_id=child_id,
        user_message=transcript,
        conversation_history=history,
        child_profile=None,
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
        if settings.tts_provider == "kokoro":
            tts = KokoroTTSService(settings)
            wav_bytes, sample_rate = tts.synthesize(response_text)
        elif settings.tts_provider == "openai":
            tts = OpenAITextToSpeechService(settings)
            wav_bytes, sample_rate = tts.synthesize(response_text)
        else:
            raise HTTPException(status_code=400, detail="Unsupported TTS provider")
        audio_b64 = base64.b64encode(wav_bytes).decode("ascii")

    return {
        "message_id": message_id,
        "transcript": transcript,
        "response_text": response_text,
        "audio_base64": audio_b64,
        "sample_rate": sample_rate,
    }
