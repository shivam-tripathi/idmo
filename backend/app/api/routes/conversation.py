"""Conversation API routes."""

from typing import List, Optional
from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel, Field

from app.services.claude_service import ClaudeService
from app.services.safety_service import SafetyService
from app.schemas import AgentResponse, ChildProfile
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
async def get_claude_service() -> ClaudeService:
    """Get Claude service instance."""
    # TODO: Implement proper DI
    from app.config import get_settings
    settings = get_settings()
    safety_service = SafetyService()
    return ClaudeService(settings, safety_service)


@router.post("/message", response_model=AgentResponse)
async def send_message(
    request: MessageRequest,
    claude_service: ClaudeService = Depends(get_claude_service)
) -> AgentResponse:
    """Send a message and get response (non-streaming).
    
    For real-time streaming, use WebSocket endpoint instead.
    """
    logger.info(f"Received non-streaming message request for child_id: {request.child_id}")
    try:
        # TODO: Load conversation history from database
        conversation_history = []
        
        # TODO: Load child profile from database
        child_profile = None
        
        # Get response (accumulate stream into single response)
        response_data = None
        
        async for chunk in claude_service.stream_conversation(
            child_id=request.child_id,
            user_message=request.message,
            conversation_history=conversation_history,
            child_profile=child_profile
        ):
            chunk_json = __import__('json').loads(chunk)
            
            if chunk_json.get("type") == "complete":
                response_data = chunk_json.get("response")
                break
        
        if not response_data:
            logger.error(f"Failed to get response from Claude for child_id: {request.child_id}")
            raise HTTPException(status_code=500, detail="Failed to get response from Claude")
        
        return AgentResponse(**response_data)
    
    except Exception as e:
        logger.exception(f"Error in send_message for child_id: {request.child_id}")
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/history/{session_id}", response_model=ConversationHistoryResponse)
async def get_conversation_history(
    session_id: str,
    child_id: str,
    limit: int = 50
) -> ConversationHistoryResponse:
    """Get conversation history for a session."""
    logger.debug(f"Getting conversation history for session_id: {session_id}")
    # TODO: Load from database
    return ConversationHistoryResponse(
        session_id=session_id,
        messages=[],
        total_count=0
    )


@router.post("/session/create")
async def create_session(child_id: str) -> dict:
    """Create a new conversation session."""
    logger.info(f"Creating new session for child_id: {child_id}")
    import uuid
    session_id = str(uuid.uuid4())
    
    # TODO: Store in database
    
    return {
        "session_id": session_id,
        "child_id": child_id,
        "created_at": __import__('datetime').datetime.utcnow().isoformat()
    }


@router.delete("/session/{session_id}")
async def delete_session(session_id: str, child_id: str) -> dict:
    """Delete a conversation session."""
    # TODO: Implement database deletion
    return {
        "success": True,
        "message": f"Session {session_id} deleted"
    }
