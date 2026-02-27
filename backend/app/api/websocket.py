"""WebSocket handler for streaming conversations."""

import json
import hashlib
import uuid
from typing import Dict, Optional
from fastapi import WebSocket, WebSocketDisconnect
from datetime import datetime, timezone

from app.services.orchestration import OrchestrationService
from app.services.safety_service import SafetyService
from app.services.persistence_service import PersistenceService
from app.services.academic_assessment_service import academic_assessment_service
from app.schemas import ChildProfile, AcademicAttempt
from app.logger import get_logger

logger = get_logger(__name__)


class ConnectionManager:
    """Manage WebSocket connections for real-time streaming."""
    
    def __init__(self):
        self.active_connections: Dict[str, WebSocket] = {}
    
    async def connect(self, session_id: str, websocket: WebSocket):
        """Accept new WebSocket connection."""
        await websocket.accept()
        self.active_connections[session_id] = websocket
        logger.info(f"WebSocket client connected: session_id={session_id}")
    
    def disconnect(self, session_id: str):
        """Remove connection."""
        if session_id in self.active_connections:
            del self.active_connections[session_id]
            logger.info(f"WebSocket client disconnected: session_id={session_id}")
    
    async def send_json(self, session_id: str, data: dict):
        """Send JSON data to specific session."""
        if session_id in self.active_connections:
            # Don't log every content delta to keep logs clean
            if data.get("type") != "content_delta":
                logger.debug(f"Sending WS message to {session_id}: type={data.get('type')}")
            
            websocket = self.active_connections[session_id]
            await websocket.send_json(data)
    
    async def broadcast(self, data: dict):
        """Broadcast to all connected clients."""
        logger.debug(f"Broadcasting message to {len(self.active_connections)} clients")
        for websocket in self.active_connections.values():
            await websocket.send_json(data)


class ConversationWebSocketHandler:
    """Handle streaming conversation via WebSocket."""
    
    def __init__(
        self,
        orchestration_service: OrchestrationService,
        safety_service: SafetyService,
        connection_manager: ConnectionManager,
        persistence_service: Optional[PersistenceService] = None
    ):
        self.orchestration_service = orchestration_service
        self.safety_service = safety_service
        self.connection_manager = connection_manager
        self.persistence_service = persistence_service
        
        # In-memory session storage only when persistence is disabled
        self.sessions: Optional[Dict[str, dict]] = None
    
    async def handle_connection(
        self,
        websocket: WebSocket,
        session_id: str,
        child_id: str,
        character_id: Optional[str] = None
    ):
        """Handle WebSocket connection lifecycle."""
        await self.connection_manager.connect(session_id, websocket)

        if self.persistence_service is not None:
            await self.persistence_service.ensure_child(child_id)
            await self.persistence_service.ensure_session(session_id, child_id, character_id)
        
        # Initialize in-memory session only when persistence is disabled
        if self.persistence_service is None:
            if self.sessions is None:
                self.sessions = {}
            if session_id not in self.sessions:
                self.sessions[session_id] = {
                    "child_id": child_id,
                    "character_id": character_id,
                    "conversation_history": [],
                    "created_at": datetime.now(timezone.utc).isoformat(),
                }
            else:
                # Update character_id if provided
                if character_id:
                    self.sessions[session_id]["character_id"] = character_id
        
        try:
            while True:
                # Receive message from client
                data = await websocket.receive_json()
                
                message_type = data.get("type")
                logger.debug(f"Received message from session_id={session_id}, type={message_type}")
                
                if message_type == "message":
                    # Handle incoming message
                    await self._handle_message(session_id, child_id, data)
                
                elif message_type == "ping":
                    # Keep-alive
                    await websocket.send_json({"type": "pong"})
                
                else:
                    logger.warning(f"Unknown message type received: {message_type} from session_id={session_id}")
                    await websocket.send_json({
                        "type": "error",
                        "message": f"Unknown message type: {message_type}"
                    })
        
        except WebSocketDisconnect:
            self.connection_manager.disconnect(session_id)
        except Exception as e:
            logger.exception(f"Unexpected error in handle_connection for session_id={session_id}")
            await websocket.send_json({
                "type": "error",
                "message": f"Unexpected error: {str(e)}",
                "error_type": "internal_error"
            })
            self.connection_manager.disconnect(session_id)
    
    async def _handle_message(
        self,
        session_id: str,
        child_id: str,
        data: dict
    ):
        """Process incoming message and stream response."""
        user_message = data.get("content", "")
        message_id = data.get("message_id") or str(uuid.uuid4())
        
        if not user_message.strip():
            logger.warning(f"Empty message received from session_id={session_id}")
            await self.connection_manager.send_json(session_id, {
                "type": "error",
                "message": "Empty message"
            })
            return
        
        message_len = len(user_message)
        message_hash = hashlib.sha256(user_message.encode("utf-8")).hexdigest()[:12]
        logger.info(
            f"Processing message for session_id={session_id}, child_id={child_id}, "
            f"message_id={message_id}, len={message_len}, hash={message_hash}"
        )

        if self.persistence_service is not None:
            await self.persistence_service.create_turn(
                session_id=session_id,
                child_id=child_id,
                message_id=message_id,
                user_text=user_message,
            )
        
        # Get session state
        character_id = None
        if self.persistence_service is not None:
            conversation_history = await self.persistence_service.get_recent_conversation_history(
                session_id=session_id,
                limit=10,
            )
            session_doc = await self.persistence_service.get_session(session_id)
            character_id = session_doc.get("character_id") if session_doc else None
        else:
            session = (self.sessions or {}).get(session_id, {})
            conversation_history = session.get("conversation_history", [])
            character_id = session.get("character_id")
        
        child_profile = None
        if self.persistence_service is not None:
            child_doc = await self.persistence_service.get_child(child_id)
            if child_doc:
                age = child_doc.get("age") or 8
                interests = (
                    child_doc.get("interest_graph", {}).get("core_obsessions", [])
                )
                skill_ledger = child_doc.get("skill_ledger", {})
                active_skills = skill_ledger.get("active_skills", [])
                if len(active_skills) > 3:
                    logger.warning(f"Child {child_id} has {len(active_skills)} active skills; truncating to 3")
                    active_skills = active_skills[:3]
                
                child_profile = ChildProfile(
                    child_id=child_id,
                    age=age,
                    interests=interests,
                    skill_ledger=skill_ledger,
                    relationships={},
                    active_skills=active_skills,
                    energy_history=[],
                )
        
        # Add user message to history (in-memory only)
        if self.persistence_service is None:
            conversation_history.append({
                "role": "user",
                "content": user_message
            })
        
        # Stream response from Claude
        logger.debug(f"Requesting stream from OrchestrationService for session_id={session_id}, character_id={character_id}")
        chunk_count = 0
        first_token_marked = False
        stream_start_time = datetime.utcnow()
        first_token_time = None
        async for chunk in self.orchestration_service.stream_conversation(
            session_id=session_id,
            child_id=child_id,
            user_message=user_message,
            conversation_history=conversation_history,
            child_profile=child_profile,
            character_id=character_id
        ):
            # Parse chunk
            chunk_data = json.loads(chunk)
            chunk_data["message_id"] = message_id
            chunk_count += 1
            
            # Log every 10 chunks to avoid spam
            if chunk_count % 10 == 1:
                logger.debug(f"Sending chunk #{chunk_count} type={chunk_data.get('type')} to session_id={session_id}")
            
            # Mark first token timestamp on first delta.
            if chunk_data.get("type") == "content_delta" and not first_token_marked:
                first_token_marked = True
                first_token_time = datetime.utcnow()
                ttft_ms = int((first_token_time - stream_start_time).total_seconds() * 1000)
                logger.info(
                    f"⚡ Time to First Token: {ttft_ms}ms | "
                    f"session={session_id}, message_id={message_id}"
                )
                if self.persistence_service is not None:
                    await self.persistence_service.mark_first_token(message_id)

            # Mark final before sending so the client can finalize immediately.
            if chunk_data.get("type") == "complete":
                chunk_data["final"] = True

            # Send to client
            await self.connection_manager.send_json(session_id, chunk_data)
            
            # If complete message, update conversation history
            if chunk_data.get("type") == "complete":
                response = chunk_data.get("response", {})
                response_text = response.get("response_text", "")
                response_len = len(response_text)
                response_hash = (
                    hashlib.sha256(response_text.encode("utf-8")).hexdigest()[:12]
                    if response_text
                    else "empty"
                )

                # Log performance metrics
                stream_end_time = datetime.utcnow()
                total_time_ms = int((stream_end_time - stream_start_time).total_seconds() * 1000)
                if first_token_time:
                    generation_time_ms = int((stream_end_time - first_token_time).total_seconds() * 1000)
                    tokens_per_sec = (response_len / max(generation_time_ms / 1000, 0.001)) if generation_time_ms > 0 else 0
                else:
                    generation_time_ms = total_time_ms
                    tokens_per_sec = 0

                logger.info(
                    f"✅ Stream Complete | session={session_id}, child_id={child_id}, "
                    f"message_id={message_id} | "
                    f"total_time={total_time_ms}ms, gen_time={generation_time_ms}ms | "
                    f"response_len={response_len} chars, chunks={chunk_count} | "
                    f"throughput={tokens_per_sec:.1f} chars/s | hash={response_hash}"
                )

                if self.persistence_service is not None:
                    meta = {
                        "mode": response.get("mode"),
                        "energy_level": response.get("energy_level"),
                        "should_assess": response.get("should_assess"),
                        "safety_flags": response.get("safety_flags"),
                        "module_id": response.get("module_id"),
                        "skill_attempted": response.get("skill_attempted"),
                        "active_skills": response.get("active_skills", []),
                    }
                    await self.persistence_service.complete_turn(
                        message_id=message_id,
                        response_text=response_text,
                        meta=meta,
                    )
                    turns = await self.persistence_service.list_turns(session_id=session_id, limit=6)
                    summary = self.persistence_service.build_simple_summary(turns)
                    if summary:
                        await self.persistence_service.update_session_summary(
                            session_id=session_id,
                            summary=summary,
                        )
                
                if self.persistence_service is None:
                    conversation_history.append({
                        "role": "assistant",
                        "content": response_text
                    })
                    
                    # Update session
                    session["conversation_history"] = conversation_history
                    session["last_message_at"] = datetime.now(timezone.utc).isoformat()
                
                # Trigger cognitive assessment if needed (Layer 1)
                if response.get("should_assess"):
                    skill_attempted = response.get("skill_attempted")
                    skill_id = (skill_attempted or {}).get("skill_id")
                    skill_name = (skill_attempted or {}).get("skill_name")
                    if skill_attempted and skill_id and skill_name:
                        logger.info(
                            f"Triggering rubric assessment for skill={skill_id}, session_id={session_id}, message_id={message_id}"
                        )
                        if self.persistence_service is not None:
                            assessment_context = [
                                *conversation_history[-8:],
                                {"role": "user", "content": user_message},
                                {"role": "assistant", "content": response_text},
                            ]
                            assessment_result = await self.orchestration_service.run_assessment(
                                child_id=child_id,
                                skill_id=str(skill_id),
                                skill_name=str(skill_name),
                                conversation_context=assessment_context,
                            )
                            assessed_confidence = float(assessment_result.get("confidence", 0.0) or 0.0)
                            assessed_label = str(
                                assessment_result.get("assessment_category", "uncertain")
                            )
                            assessed_evidence = (
                                assessment_result.get("evidence")
                                or skill_attempted.get("context")
                            )
                            should_update_ledger = bool(
                                assessment_result.get("should_update_ledger", False)
                            )

                            await self.persistence_service.create_assessment(
                                child_id=child_id,
                                session_id=session_id,
                                message_id=message_id,
                                skill_attempted={
                                    "skill_id": skill_id,
                                    "skill_name": skill_name,
                                    "context": assessed_evidence,
                                    "confidence": assessed_confidence,
                                },
                                label=assessed_label,
                            )

                            if should_update_ledger and assessed_confidence >= 0.7:
                                await self.persistence_service.record_skill_attempt(
                                    child_id=child_id,
                                    skill_id=str(skill_id),
                                    confidence=assessed_confidence,
                                    evidence=assessed_evidence,
                                )
                            else:
                                logger.info(
                                    "Skipping ledger update due to low-confidence/uncertain assessment "
                                    f"(skill_id={skill_id}, category={assessed_label}, confidence={assessed_confidence:.2f})"
                                )

                # Process academic assessment if present (Layer 2)
                academic_assessment = response.get("academic_assessment")
                if academic_assessment:
                    logger.info(
                        f"Processing academic assessment: track={academic_assessment.get('track_id')}, "
                        f"objective={academic_assessment.get('objective_id')}, "
                        f"correct={academic_assessment.get('is_correct')}"
                    )
                    if self.persistence_service is not None:
                        try:
                            academic_attempt = AcademicAttempt(**academic_assessment)
                            await academic_assessment_service.process_academic_assessment(
                                child_id=child_id,
                                session_id=session_id,
                                message_id=message_id,
                                academic_attempt=academic_attempt,
                            )
                        except Exception as e:
                            logger.error(f"Error processing academic assessment: {str(e)}")
