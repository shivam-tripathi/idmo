"""Conversation API routes."""

from typing import List, Optional
from datetime import datetime, timezone
import hashlib
from fastapi import APIRouter, HTTPException, Depends, Request
from pydantic import BaseModel, Field

from app.services.orchestration import OrchestrationService
from app.limiter import limiter
from app.schemas import (
    AgentResponse,
    ChildProfile,
    SessionDocument,
    TurnsResponse,
    TurnDocument,
    AssessmentDocument,
    MessageResponse,
)
from app.db.mongo import get_db
from app.services.dependencies import get_persistence_service
from app.services.dependencies import get_orchestration_service as get_shared_orchestration_service
from app.api.deps import get_current_parent, verify_child_ownership, verify_session_child
from app.utils.mongo_docs import clean_mongo_doc, clean_mongo_docs
from app.logger import get_logger

logger = get_logger(__name__)

router = APIRouter(prefix="/api/v1/conversation", tags=["conversation"])


# Request/Response Models
class MessageRequest(BaseModel):
    """Request to send a message."""
    child_id: str = Field(..., description="Unique child identifier")
    session_id: str = Field(..., description="Conversation session ID")
    message: str = Field(..., min_length=1, description="User message content")


class ConversationHistoryRequest(BaseModel):
    """Request conversation history."""
    child_id: str
    session_id: str
    limit: int = Field(default=50, ge=1, le=200, description="Number of messages to return")


class ConversationHistoryResponse(BaseModel):
    """Conversation history response."""
    session_id: str
    messages: List[dict]
    total_count: int


# Dependency injection (to be configured in main.py)
async def get_orchestration_service() -> OrchestrationService:
    """Get orchestration service instance."""
    return get_shared_orchestration_service()



@router.post("/message", response_model=AgentResponse)
@limiter.limit("60/minute")
async def send_message(
    http_request: Request,
    request: MessageRequest,
    parent: dict = Depends(get_current_parent),
    orchestration_service: OrchestrationService = Depends(get_orchestration_service),
) -> AgentResponse:
    """Send a message and get response (non-streaming)."""
    # Verify parent owns the child AND the session belongs to that child
    await verify_session_child(
        request.session_id, parent, expected_child_id=request.child_id,
    )

    message_len = len(request.message)
    message_hash = hashlib.sha256(request.message.encode("utf-8")).hexdigest()[:12]
    logger.info(
        f"Received non-streaming message request for child_id={request.child_id}, "
        f"len={message_len}, hash={message_hash}"
    )
    try:
        # Load conversation history from database
        persistence = get_persistence_service()
        conversation_history = await persistence.get_recent_conversation_history(
            session_id=request.session_id, limit=10
        )

        # Get character_id from session
        session_doc = await persistence.get_session(request.session_id)
        character_id = session_doc.get("character_id") if session_doc else None

        child_profile = None
        child_doc = await persistence.get_child(request.child_id)
        if child_doc:
            interests = child_doc.get("interest_graph", {}).get("core_obsessions", [])
            skill_ledger = child_doc.get("skill_ledger", {})
            child_profile = ChildProfile(
                child_id=request.child_id,
                age=child_doc.get("age") or 8,
                interests=interests,
                skill_ledger=skill_ledger,
                relationships={},
                active_skills=skill_ledger.get("active_skills", []),
                energy_history=[],
            )

        # Get response (accumulate stream into single response)
        response_data = None

        async for chunk in orchestration_service.stream_conversation(
            session_id=request.session_id,
            child_id=request.child_id,
            user_message=request.message,
            conversation_history=conversation_history,
            child_profile=child_profile,
            character_id=character_id,
        ):
            chunk_json = __import__('json').loads(chunk)

            if chunk_json.get("type") == "complete":
                response_data = chunk_json.get("response")
                break

        if not response_data:
            logger.error(f"Failed to get response from Claude for child_id: {request.child_id}")
            raise HTTPException(status_code=500, detail="Failed to get response from Claude")

        response_text = response_data.get("response_text", "")
        response_len = len(response_text)
        response_hash = (
            hashlib.sha256(response_text.encode("utf-8")).hexdigest()[:12]
            if response_text
            else "empty"
        )
        logger.info(
            f"Completed non-streaming response for child_id={request.child_id}, "
            f"len={response_len}, hash={response_hash}"
        )
        return AgentResponse(**response_data)

    except HTTPException:
        raise
    except Exception as e:
        logger.exception(f"Unexpected error in send_message for child_id: {request.child_id}")
        raise HTTPException(status_code=500, detail="Internal server error")


@router.get("/history/{session_id}", response_model=ConversationHistoryResponse)
async def get_conversation_history(
    session_id: str,
    child_id: str,
    limit: int = 200,  # Increased default limit
    parent: dict = Depends(get_current_parent),
) -> ConversationHistoryResponse:
    """Get conversation history for a session."""
    await verify_session_child(session_id, parent, expected_child_id=child_id)

    logger.debug(f"Getting conversation history for session_id: {session_id}, limit: {limit}")
    persistence = get_persistence_service()
    turns = await persistence.list_turns(session_id=session_id, limit=limit)
    messages = []
    for turn in turns:
        input_data = turn.get("input") or {}
        output_data = turn.get("output") or {}
        input_text = input_data.get("text_redacted")
        output_text = output_data.get("text_redacted")
        turn_timestamp = turn.get("timestamp")
        message_id = turn.get("message_id")

        if input_text:
            messages.append({
                "id": f"{message_id}_user" if message_id else str(hash(input_text)),
                "message_id": f"{message_id}_user" if message_id else str(hash(input_text)),
                "session_id": session_id,
                "role": "user",
                "content": input_text,
                "timestamp": turn_timestamp.isoformat() if turn_timestamp else datetime.utcnow().isoformat(),
            })
        if output_text:
            messages.append({
                "id": f"{message_id}_assistant" if message_id else str(hash(output_text)),
                "message_id": f"{message_id}_assistant" if message_id else str(hash(output_text)),
                "session_id": session_id,
                "role": "assistant",
                "content": output_text,
                "timestamp": turn_timestamp.isoformat() if turn_timestamp else datetime.utcnow().isoformat(),
            })
    return ConversationHistoryResponse(
        session_id=session_id,
        messages=messages,
        total_count=len(messages),
    )


@router.post("/session/create")
async def create_session(
    child_id: str,
    character_id: str = None,
    track_id: str = None,
    parent: dict = Depends(get_current_parent),
) -> dict:
    """Create a new conversation session with optional learning track."""
    verify_child_ownership(parent, child_id)

    logger.info(f"Creating new session for child_id: {child_id}, track_id: {track_id}")
    import uuid
    session_id = str(uuid.uuid4())

    db = get_db()
    if db is not None:
        persistence = get_persistence_service()
        await persistence.ensure_child(child_id)
        await persistence.ensure_session(session_id, child_id, character_id)

        # If track_id provided, ensure track assignment exists
        if track_id:
            from app.services.learning_track_service import learning_track_service

            # Check if assignment already exists
            existing = await db.track_assignments.find_one({
                "child_id": child_id,
                "track_id": track_id,
                "status": {"$in": ["active", "paused"]}
            })

            if not existing:
                # Create new assignment
                parent_id = parent.get("parent_id")
                logger.info(f"Creating track assignment: child={child_id}, track={track_id}")
                try:
                    await learning_track_service.assign_track(child_id, track_id, parent_id)
                except ValueError as e:
                    detail = str(e)
                    status_code = 404 if "Track not found" in detail else 400
                    raise HTTPException(status_code=status_code, detail=detail) from e

    return {
        "session_id": session_id,
        "child_id": child_id,
        "created_at": datetime.now(timezone.utc).isoformat()
    }


@router.get("/session/{session_id}", response_model=SessionDocument)
async def get_session(
    session_id: str,
    parent: dict = Depends(get_current_parent),
) -> SessionDocument:
    """Get session details."""
    doc = await verify_session_child(session_id, parent)
    return SessionDocument(**clean_mongo_doc(doc))


@router.get("/session/{session_id}/summary")
async def get_session_summary(
    session_id: str,
    parent: dict = Depends(get_current_parent),
) -> dict:
    """Get session summary (redacted)."""
    doc = await verify_session_child(session_id, parent)
    return {
        "session_id": session_id,
        "summary": doc.get("summary"),
    }


@router.get("/session/{session_id}/turns", response_model=TurnsResponse)
async def get_turns(
    session_id: str,
    limit: int = 50,
    parent: dict = Depends(get_current_parent),
) -> TurnsResponse:
    """Get turns for a session."""
    await verify_session_child(session_id, parent)

    db = get_db()
    if db is None:
        raise HTTPException(status_code=503, detail="MongoDB not configured")
    persistence = get_persistence_service()
    turns = await persistence.list_turns(session_id=session_id, limit=limit)
    cleaned = [TurnDocument(**turn) for turn in clean_mongo_docs(turns)]
    return TurnsResponse(session_id=session_id, turns=cleaned)


@router.get("/child/{child_id}/sessions")
async def list_sessions(
    child_id: str,
    limit: int = 20,
    parent: dict = Depends(get_current_parent),
) -> dict:
    """List recent sessions for a child."""
    verify_child_ownership(parent, child_id)

    db = get_db()
    if db is None:
        raise HTTPException(status_code=503, detail="MongoDB not configured")
    persistence = get_persistence_service()
    sessions = await persistence.list_sessions_for_child(child_id, limit=limit)
    return {"child_id": child_id, "sessions": clean_mongo_docs(sessions)}


@router.get("/child/{child_id}/assessments")
async def list_assessments(
    child_id: str,
    limit: int = 50,
    skill_id: Optional[str] = None,
    before: Optional[str] = None,
    parent: dict = Depends(get_current_parent),
) -> dict:
    """List assessments for a child."""
    verify_child_ownership(parent, child_id)

    db = get_db()
    if db is None:
        raise HTTPException(status_code=503, detail="MongoDB not configured")
    query: dict = {"child_id": str(child_id)}
    if skill_id:
        query["skill_id"] = str(skill_id)
    if before:
        try:
            query["created_at"] = {"$lt": datetime.fromisoformat(str(before))}
        except ValueError:
            raise HTTPException(status_code=400, detail="Invalid before timestamp")

    cursor = db.assessments.find(query).sort("created_at", -1).limit(limit)
    docs = await cursor.to_list(length=limit)
    cleaned = [AssessmentDocument(**doc) for doc in clean_mongo_docs(docs)]
    return {"child_id": child_id, "assessments": cleaned, "next_before": cleaned[-1].created_at if cleaned else None}


@router.get("/session/{session_id}/assessments")
async def list_session_assessments(
    session_id: str,
    limit: int = 50,
    skill_id: Optional[str] = None,
    before: Optional[str] = None,
    parent: dict = Depends(get_current_parent),
) -> dict:
    """List assessments for a session."""
    await verify_session_child(session_id, parent)

    db = get_db()
    if db is None:
        raise HTTPException(status_code=503, detail="MongoDB not configured")
    query: dict = {"session_id": str(session_id)}
    if skill_id:
        query["skill_id"] = str(skill_id)
    if before:
        try:
            query["created_at"] = {"$lt": datetime.fromisoformat(str(before))}
        except ValueError:
            raise HTTPException(status_code=400, detail="Invalid before timestamp")

    cursor = db.assessments.find(query).sort("created_at", -1).limit(limit)
    docs = await cursor.to_list(length=limit)
    cleaned = [AssessmentDocument(**doc) for doc in clean_mongo_docs(docs)]
    return {"session_id": session_id, "assessments": cleaned, "next_before": cleaned[-1].created_at if cleaned else None}


@router.delete("/session/{session_id}", response_model=MessageResponse)
async def delete_session(
    session_id: str,
    child_id: str,
    parent: dict = Depends(get_current_parent),
) -> MessageResponse:
    """Delete a conversation session."""
    await verify_session_child(session_id, parent, expected_child_id=child_id)
    db = get_db()
    if db is None:
        raise HTTPException(status_code=503, detail="MongoDB not configured")
    await db.sessions.delete_one({"session_id": session_id, "child_id": child_id})
    await db.turns.delete_many({"session_id": session_id, "child_id": child_id})
    await db.assessments.delete_many({"session_id": session_id, "child_id": child_id})
    return MessageResponse(message=f"Session {session_id} deleted")
