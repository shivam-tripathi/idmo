"""Voice interaction API routes."""
from __future__ import annotations

import asyncio
import base64
import uuid
from typing import Any
from fastapi import APIRouter, Depends, File, Form, HTTPException, Request, UploadFile
from limits import RateLimitItemPerMinute
from starlette.concurrency import run_in_threadpool

from app.config import get_settings
from app.logger import get_logger
from app.services.audio_factory import get_stt_service, get_tts_service
from app.services.character_service import character_service
from app.services.persistence_service import PersistenceService
from app.services.orchestration import OrchestrationService
from app.services.dependencies import get_orchestration_service, get_persistence_service
from app.api.deps import get_current_parent, verify_session_child, verify_child_ownership
from app.limiter import limiter

logger = get_logger(__name__)

router = APIRouter(prefix="/api/v1/voice", tags=["voice"])
_SUPPORTED_STREAMING_TTS_OUTPUT_FORMATS = {
    "mp3_22050_32",
    "mp3_44100_32",
    "mp3_44100_64",
    "mp3_44100_96",
    "mp3_44100_128",
    "pcm_16000",
    "pcm_22050",
    "pcm_24000",
    "pcm_44100",
}
_STT_RATE_LIMIT = RateLimitItemPerMinute(30)


def _unpack_tts_result(result: tuple) -> tuple[bytes, int, dict | None]:
    """Support both legacy (audio, sample_rate) and new (audio, sample_rate, alignment) TTS outputs."""
    if len(result) == 3:
        wav_bytes, sample_rate, alignment = result
        return wav_bytes, sample_rate, alignment
    if len(result) == 2:
        wav_bytes, sample_rate = result
        return wav_bytes, sample_rate, None
    raise ValueError("Unexpected TTS result shape")


def _validated_streaming_output_format(value: str) -> str:
    if value not in _SUPPORTED_STREAMING_TTS_OUTPUT_FORMATS:
        raise HTTPException(
            status_code=500,
            detail=(
                "Invalid ELEVENLABS_STREAMING_TTS_OUTPUT_FORMAT; "
                f"got '{value}', supported: {sorted(_SUPPORTED_STREAMING_TTS_OUTPUT_FORMATS)}"
            ),
        )
    return value


def _enforce_stt_rate_limit(parent_id: str) -> None:
    limiter_key = f"voice-stt:{parent_id or 'unknown'}"
    allowed = limiter.limiter.hit(_STT_RATE_LIMIT, limiter_key)
    if not allowed:
        raise HTTPException(
            status_code=429,
            detail="STT rate limit exceeded (30 requests/minute)",
        )


def _voice_processing_mode(settings: Any) -> str:
    mode = getattr(settings, "voice_processing_mode", "transcript_first")
    if mode not in {"transcript_first", "llm_audio_passthrough"}:
        return "transcript_first"
    return mode


async def _transcribe_audio_bytes(
    audio_bytes: bytes,
    mime_type: str,
    filename: str,
) -> str:
    stt = get_stt_service()
    return await run_in_threadpool(
        stt.transcribe,
        audio_bytes,
        mime_type=mime_type,
        filename=filename,
    )


@router.get("/config")
async def get_voice_config(
    parent: dict = Depends(get_current_parent),
) -> dict:
    """Get voice configuration for the client.

    Returns audio provider settings so the client knows whether to use
    streaming STT or batch mode.
    """
    settings = get_settings()
    voice_processing_mode = _voice_processing_mode(settings)
    passthrough_supported = bool(getattr(settings, "orchestration_supports_audio_input", False))

    return {
        "stt_provider": settings.stt_provider,
        "tts_provider": settings.tts_provider,
        "streaming_stt_enabled": (
            voice_processing_mode == "transcript_first"
            and
            settings.elevenlabs_enable_streaming_stt
            and settings.stt_provider == "elevenlabs"
        ),
        "streaming_tts_enabled": (
            getattr(settings, "elevenlabs_enable_streaming_tts", False)
            and settings.tts_provider == "elevenlabs"
        ),
        "stt_model": (
            "scribe_v2_realtime"
            if settings.stt_provider == "elevenlabs" and settings.elevenlabs_enable_streaming_stt
            else settings.elevenlabs_stt_model if settings.stt_provider == "elevenlabs"
            else None
        ),
        # Toggle for client to use native ElevenLabs Flutter SDK when available
        "client_elevenlabs_sdk": bool(getattr(settings, "elevenlabs_client_sdk_enabled", False)),
        "voice_processing_mode": voice_processing_mode,
        "llm_audio_passthrough_enabled": (
            voice_processing_mode == "llm_audio_passthrough" and passthrough_supported
        ),
    }

@router.post("/turn", deprecated=True)
async def voice_turn(
    child_id: str = Form(...),
    session_id: str = Form(...),
    audio: UploadFile | None = File(None),
    transcript: str | None = Form(None),
    parent: dict = Depends(get_current_parent),
    persistence: PersistenceService = Depends(get_persistence_service),
    orchestration_service: OrchestrationService = Depends(get_orchestration_service),
) -> dict:
    """Voice turn endpoint - accepts either audio file OR transcript.

    DEPRECATED: Use WebSocket streaming + /tts/synthesize endpoint instead.
    This endpoint will be removed in v3.0.

    Supports two modes:
    1. Batch mode: Upload audio file, backend transcribes
    2. Streaming mode: Client streams to ElevenLabs, sends final transcript

    Args:
        audio: Audio file (batch mode)
        transcript: Pre-transcribed text (streaming mode)
    """
    # Child-scoped: verify session belongs to child AND parent owns that child
    session_doc = await verify_session_child(session_id, parent, expected_child_id=child_id)

    settings = get_settings()

    # Validate: must provide either audio OR transcript, not both
    if audio and transcript:
        raise HTTPException(
            status_code=400,
            detail="Provide either 'audio' or 'transcript', not both",
        )
    if not audio and not transcript:
        raise HTTPException(
            status_code=400,
            detail="Must provide either 'audio' file or 'transcript' text",
        )

    message_id = str(uuid.uuid4())
    character_id = session_doc.get("character_id") if session_doc else None
    # Parallelize independent DB operations for better performance
    await asyncio.gather(
        persistence.ensure_child(child_id),
        persistence.ensure_session(session_id, child_id, character_id),
    )

    voice_processing_mode = _voice_processing_mode(settings)
    response: dict[str, Any] | None = None

    # Get transcript (either from audio or directly provided)
    final_transcript: str = ""
    if transcript:
        # Streaming mode: transcript already provided by client
        final_transcript = transcript.strip()
        logger.info(f"Voice turn (streaming mode): transcript length={len(final_transcript)}")
    else:
        # Audio mode
        audio_bytes = await audio.read()
        if not audio_bytes:
            raise HTTPException(status_code=400, detail="Empty audio file")

        mime_type = audio.content_type or "audio/wav"
        filename = audio.filename or "audio"

        passthrough_supported = bool(getattr(settings, "orchestration_supports_audio_input", False))
        if voice_processing_mode == "llm_audio_passthrough" and passthrough_supported:
            from datetime import datetime
            history = await persistence.get_recent_conversation_history(session_id=session_id, limit=10)

            transcription_task: asyncio.Task[str] | None = None
            if getattr(settings, "voice_background_transcription", True):
                transcription_task = asyncio.create_task(
                    _transcribe_audio_bytes(
                        audio_bytes=audio_bytes,
                        mime_type=mime_type,
                        filename=filename,
                    )
                )

            audio_start = datetime.utcnow()
            try:
                response = await orchestration_service.get_conversation_response_from_audio(
                    session_id=session_id,
                    child_id=child_id,
                    audio_bytes=audio_bytes,
                    audio_mime_type=mime_type,
                    audio_filename=filename,
                    conversation_history=history,
                    child_profile=None,
                    character_id=character_id,
                )
                audio_elapsed_ms = int((datetime.utcnow() - audio_start).total_seconds() * 1000)
                logger.info(
                    f"🎤 Audio Passthrough Complete | "
                    f"elapsed={audio_elapsed_ms}ms, "
                    f"audio_bytes={len(audio_bytes)}, "
                    f"response_chars={len(response.get('response_text', ''))}"
                )
            except Exception:
                # Graceful degradation: if passthrough fails (e.g., provider quota),
                # fall back to transcript-first orchestration in the same request.
                logger.exception(
                    "Voice passthrough conversation failed; falling back to transcript-first mode"
                )
                response = None

            if transcription_task is not None:
                try:
                    final_transcript = (await transcription_task).strip()
                except Exception:
                    logger.exception("Background transcription failed in passthrough mode")

            if not final_transcript:
                # Keep turn logging consistent even when background transcription fails.
                final_transcript = "[audio_passthrough_untranscribed]"

            if response is None:
                # Passthrough failed; require a real transcript for transcript-first fallback.
                if final_transcript == "[audio_passthrough_untranscribed]":
                    try:
                        final_transcript = await _transcribe_audio_bytes(
                            audio_bytes=audio_bytes,
                            mime_type=mime_type,
                            filename=filename,
                        )
                    except Exception:
                        logger.exception(
                            "Fallback STT failed after passthrough error; returning upstream failure"
                        )
                        raise HTTPException(status_code=500, detail="Failed to process voice audio")
        else:
            # Transcript-first mode: transcribe before orchestration
            if voice_processing_mode == "llm_audio_passthrough" and not passthrough_supported:
                logger.warning(
                    "Voice passthrough requested but unsupported for backend=%s; "
                    "falling back to transcript_first mode",
                    getattr(settings, "orchestration_backend", "unknown"),
                )
            try:
                final_transcript = await _transcribe_audio_bytes(
                    audio_bytes=audio_bytes,
                    mime_type=mime_type,
                    filename=filename,
                )
                logger.info(f"Voice turn (batch mode): transcription successful")
            except Exception:
                logger.exception("STT Transcription failed")
                raise HTTPException(status_code=500, detail="Failed to process audio")

    if not final_transcript:
        # Tailor error message based on mode
        if transcript is not None:
            # Streaming mode: transcript was provided but empty
            raise HTTPException(status_code=422, detail="Empty transcript provided")
        else:
            # Batch mode: audio was provided but no speech detected
            raise HTTPException(status_code=422, detail="No speech detected in audio")

    await persistence.create_turn(
        session_id=session_id,
        child_id=child_id,
        message_id=message_id,
        user_text=final_transcript,
    )

    if response is None:
        # Transcript-based orchestration
        history = await persistence.get_recent_conversation_history(session_id=session_id, limit=10)
        response = await orchestration_service.get_conversation_response(
            session_id=session_id,
            child_id=child_id,
            user_message=final_transcript,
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
            "voice_processing_mode": voice_processing_mode,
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
    alignment = None
    audio_format = "wav"  # Always WAV (ElevenLabs enforces PCM→WAV, others output WAV)
    sample_rate = settings.kokoro_sample_rate
    if settings.tts_enabled:
        try:
            # Get character-specific voice settings
            char_voice_id = None
            if character_id:
                char = await character_service.get_by_id(character_id)
                if char:
                    char_voice_id = char.voice_id
                    if settings.log_level.upper() == "DEBUG":
                        logger.debug(f"Character {character_id} using voice_id: {char_voice_id}")

            tts = get_tts_service()
            # Run blocking TTS in threadpool to avoid blocking event loop
            tts_result = await run_in_threadpool(
                tts.synthesize,
                response_text,
                char_voice_id
            )
            wav_bytes, sample_rate, alignment = _unpack_tts_result(tts_result)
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
        "transcript": final_transcript,
        "response_text": response_text,
        "audio_base64": audio_b64,
        "audio_format": audio_format,  # Always "wav" (enforced server-side)
        "sample_rate": sample_rate,
        "alignment": alignment,
        "tts_error": tts_error,
        # Agent state (Bug #2 fix: propagate to Flutter)
        "mode": response.get("mode"),
        "energy_level": response.get("energy_level"),
        "should_assess": response.get("should_assess"),
        "active_skills": response.get("active_skills", []),
        "skill_attempted": response.get("skill_attempted"),
    }


@router.get("/streaming-stt-token")
async def get_streaming_stt_token(
    parent: dict = Depends(get_current_parent),
) -> dict:
    """Generate single-use token for client-side streaming STT.

    Returns a temporary token that expires in 15 minutes for secure
    client-side streaming to ElevenLabs WebSocket API.

    Only available when:
    - STT_PROVIDER=elevenlabs
    - ELEVENLABS_ENABLE_STREAMING_STT=true
    """
    settings = get_settings()

    # Check if streaming is enabled and ElevenLabs is configured
    if not settings.elevenlabs_enable_streaming_stt:
        raise HTTPException(
            status_code=400,
            detail="Streaming STT is not enabled. Set ELEVENLABS_ENABLE_STREAMING_STT=true",
        )

    if settings.stt_provider != "elevenlabs":
        raise HTTPException(
            status_code=400,
            detail=f"Streaming STT requires STT_PROVIDER=elevenlabs, got {settings.stt_provider}",
        )

    if not settings.elevenlabs_api_key:
        raise HTTPException(
            status_code=500,
            detail="ElevenLabs API key not configured",
        )

    try:
        from elevenlabs.client import ElevenLabs

        client = ElevenLabs(api_key=settings.elevenlabs_api_key)

        # Generate single-use token for realtime transcription
        # Token automatically expires after 15 minutes
        token_response = client.tokens.singleUse.create("realtime_scribe")

        # Extract the actual token string from the response object
        # The SDK returns an object, not a plain string
        if hasattr(token_response, "token"):
            token_str = token_response.token
        elif isinstance(token_response, str):
            token_str = token_response
        else:
            # Fallback: try to serialize or convert to string
            token_str = str(token_response)

        logger.info(f"Generated streaming STT token for parent {parent.get('parent_id')}")

        return {
            "token": token_str,
            "expires_in": 900,  # 15 minutes in seconds
            "model": "scribe_v2_realtime",
        }

    except Exception as e:
        logger.exception("Failed to generate streaming STT token")
        raise HTTPException(
            status_code=500,
            detail=f"Failed to generate token: {str(e)}",
        )


@router.get("/streaming-tts-token")
@limiter.limit("20/minute")
async def get_streaming_tts_token(
    request: Request,
    character_id: str | None = None,
    parent: dict = Depends(get_current_parent),
) -> dict:
    """Generate single-use token for client-side streaming TTS.

    Returns a temporary token that expires in 15 minutes for secure
    client-side streaming to ElevenLabs WebSocket TTS API.

    Also returns all TTS configuration so the client doesn't need
    any hardcoded voice settings.

    Only available when:
    - TTS_PROVIDER=elevenlabs
    - ELEVENLABS_ENABLE_STREAMING_TTS=true
    """
    settings = get_settings()
    logger.info(
        "[VOICE_TTS_TOKEN_V3] Request received parent=%s character_id=%s",
        parent.get("parent_id"),
        character_id,
    )

    if not getattr(settings, "elevenlabs_enable_streaming_tts", False):
        raise HTTPException(
            status_code=400,
            detail="Streaming TTS is not enabled. Set ELEVENLABS_ENABLE_STREAMING_TTS=true",
        )

    if settings.tts_provider != "elevenlabs":
        raise HTTPException(
            status_code=400,
            detail=f"Streaming TTS requires TTS_PROVIDER=elevenlabs, got {settings.tts_provider}",
        )

    if not settings.elevenlabs_api_key:
        raise HTTPException(
            status_code=500,
            detail="ElevenLabs API key not configured",
        )

    try:
        from elevenlabs.client import ElevenLabs

        # Determine desired voice_id: prefer character-specific if provided
        voice_id_source = "default"
        voice_id = settings.elevenlabs_tts_voice_id
        if character_id:
            char = await character_service.get_by_id(character_id)
            if char and char.voice_id:
                voice_id = char.voice_id
                voice_id_source = f"character:{character_id}"
                raw_voice_id = str(voice_id)
                trimmed_voice_id = raw_voice_id.strip()
                has_whitespace = raw_voice_id != trimmed_voice_id
                if has_whitespace:
                    voice_id = trimmed_voice_id
                logger.info(
                    "Using character-specific voice_id=%s for character=%s "
                    "(name=%s, len=%s, has_whitespace=%s)",
                    voice_id,
                    character_id,
                    getattr(char, "name", None),
                    len(str(voice_id)),
                    has_whitespace,
                )
                if has_whitespace:
                    logger.warning(
                        "Character voice_id contains leading/trailing whitespace. "
                        "raw=%r trimmed=%r",
                        raw_voice_id,
                        trimmed_voice_id,
                    )
            else:
                logger.warning(
                    "Character %s not found or has no voice_id; falling back to default voice_id=%s",
                    character_id,
                    voice_id,
                )

        client = ElevenLabs(api_key=settings.elevenlabs_api_key)

        # Do not call voices.get_all() here to avoid requiring voices_read permission.
        # We trust configured/seeded voice IDs and pass them through directly.

        # Generate single-use token for TTS WebSocket
        token_response = client.tokens.single_use.create("tts_websocket")

        if hasattr(token_response, "token"):
            token_str = token_response.token
        elif isinstance(token_response, str):
            token_str = token_response
        else:
            token_str = str(token_response)

        output_format = _validated_streaming_output_format(
            getattr(
                settings,
                "elevenlabs_streaming_tts_output_format",
                "mp3_44100_128",
            )
        )

        logger.info(
            "Generated streaming TTS token for parent=%s voice_id=%s source=%s "
            "(len=%s, output_format=%s, model=%s)",
            parent.get("parent_id"),
            voice_id,
            voice_id_source,
            len(str(voice_id)),
            output_format,
            settings.elevenlabs_tts_model,
        )

        return {
            "token": token_str,
            "expires_in": 900,
            "voice_id": voice_id,
            "model_id": settings.elevenlabs_tts_model,
            "output_format": output_format,
            "alignment_supported": output_format.startswith("pcm_"),
            "voice_settings": {
                "stability": settings.elevenlabs_tts_stability,
                "similarity_boost": settings.elevenlabs_tts_similarity_boost,
                "style": settings.elevenlabs_tts_style,
                "use_speaker_boost": settings.elevenlabs_tts_use_speaker_boost,
            },
        }

    except Exception as e:
        logger.exception("Failed to generate streaming TTS token")
        raise HTTPException(
            status_code=500,
            detail=f"Failed to generate token: {str(e)}",
        )


@router.post("/tts/synthesize", response_model=None)
@limiter.limit("20/minute")
async def synthesize_tts(
    request: Request,
    text: str = Form(...),
    voice: str | None = Form(None),
    parent: dict = Depends(get_current_parent),
) -> dict:
    """Synthesize text to speech (TTS-only endpoint).

    Auth: Requires valid parent JWT token
    Rate Limit: 20 requests/minute per parent

    Args:
        text: Text to synthesize
        voice: Optional voice ID

    Returns:
        dict: Audio data as base64-encoded string with format and sample rate

    Raises:
        HTTPException: 400 if text is too long, 500 if synthesis fails
    """
    settings = get_settings()

    # Validate text length
    if len(text) > 5000:
        raise HTTPException(
            status_code=400,
            detail="Text too long (max 5000 characters)"
        )

    if not settings.tts_enabled:
        raise HTTPException(
            status_code=503,
            detail="TTS is not enabled on this server"
        )

    try:
        tts = get_tts_service()
        # Run blocking TTS in threadpool to avoid blocking event loop
        tts_result = await run_in_threadpool(
            tts.synthesize,
            text,
            voice=voice,
        )
        wav_bytes, sample_rate, alignment = _unpack_tts_result(tts_result)
        audio_b64 = base64.b64encode(wav_bytes).decode("ascii")

        logger.info(
            f"TTS synthesis successful for parent {parent.get('parent_id')}: "
            f"{len(text)} chars -> {len(wav_bytes)} bytes, "
            f"alignment={'yes' if alignment else 'no'}"
        )

        return {
            "audio_base64": audio_b64,
            "audio_format": "wav",
            "sample_rate": sample_rate,
            "alignment": alignment,
        }
    except Exception as e:
        logger.exception("TTS synthesis error")
        # Detect 429 Resource Exhausted / Quota Exceeded
        if "429" in str(e) or "quota" in str(e).lower():
            raise HTTPException(
                status_code=429,
                detail="TTS quota exceeded, please try again later"
            )
        raise HTTPException(
            status_code=500,
            detail=f"TTS synthesis failed: {str(e)}"
        )


@router.post("/stt/transcribe", response_model=None)
async def transcribe_audio(
    child_id: str = Form(...),
    audio: UploadFile = File(...),
    parent: dict = Depends(get_current_parent),
) -> dict:
    """Transcribe audio to text (STT-only endpoint).

    Auth: Requires valid parent JWT token
    Ownership: Validates parent owns child_id
    Rate Limit: 30 requests/minute per parent

    Args:
        child_id: Child ID (parent must own this child)
        audio: Audio file to transcribe

    Returns:
        dict: Transcript as plain text

    Raises:
        HTTPException: 403 if parent doesn't own child, 400 if file too large,
                      422 if no speech detected, 500 if transcription fails
    """
    # Verify parent owns this child
    verify_child_ownership(parent, child_id)
    _enforce_stt_rate_limit(parent.get("parent_id", "unknown"))

    # Validate file size (max 10MB)
    audio_bytes = await audio.read()
    if len(audio_bytes) > 10 * 1024 * 1024:
        raise HTTPException(
            status_code=400,
            detail="Audio file too large (max 10MB)"
        )

    if not audio_bytes:
        raise HTTPException(
            status_code=400,
            detail="Empty audio file"
        )

    mime_type = audio.content_type or "audio/wav"

    try:
        stt = get_stt_service()
        # Run blocking STT in threadpool to avoid blocking event loop
        transcript = await run_in_threadpool(
            stt.transcribe,
            audio_bytes,
            mime_type=mime_type,
            filename=audio.filename or "audio",
        )

        if not transcript or not transcript.strip():
            raise HTTPException(
                status_code=422,
                detail="No speech detected in audio"
            )

        logger.info(
            f"STT transcription successful for parent {parent.get('parent_id')}, "
            f"child {child_id}: {len(audio_bytes)} bytes -> {len(transcript)} chars"
        )

        return {"transcript": transcript.strip()}

    except HTTPException:
        # Re-raise HTTP exceptions (like 422 no speech detected)
        raise
    except Exception as e:
        logger.exception("STT transcription error")
        raise HTTPException(
            status_code=500,
            detail=f"Transcription failed: {str(e)}"
        )
