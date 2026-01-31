"""WebSocket handler for streaming conversations."""

import json
from typing import Dict, Optional
from fastapi import WebSocket, WebSocketDisconnect
from datetime import datetime

from app.services.claude_service import ClaudeService
from app.services.safety_service import SafetyService
from app.schemas import ChildProfile


class ConnectionManager:
    """Manage WebSocket connections for real-time streaming."""
    
    def __init__(self):
        self.active_connections: Dict[str, WebSocket] = {}
    
    async def connect(self, session_id: str, websocket: WebSocket):
        """Accept new WebSocket connection."""
        await websocket.accept()
        self.active_connections[session_id] = websocket
        print(f"[WS] Client connected: {session_id}")
    
    def disconnect(self, session_id: str):
        """Remove connection."""
        if session_id in self.active_connections:
            del self.active_connections[session_id]
            print(f"[WS] Client disconnected: {session_id}")
    
    async def send_json(self, session_id: str, data: dict):
        """Send JSON data to specific session."""
        if session_id in self.active_connections:
            websocket = self.active_connections[session_id]
            await websocket.send_json(data)
    
    async def broadcast(self, data: dict):
        """Broadcast to all connected clients."""
        for websocket in self.active_connections.values():
            await websocket.send_json(data)


class ConversationWebSocketHandler:
    """Handle streaming conversation via WebSocket."""
    
    def __init__(
        self,
        claude_service: ClaudeService,
        safety_service: SafetyService,
        connection_manager: ConnectionManager
    ):
        self.claude_service = claude_service
        self.safety_service = safety_service
        self.connection_manager = connection_manager
        
        # In-memory session storage (replace with Redis in production)
        self.sessions: Dict[str, dict] = {}
    
    async def handle_connection(
        self,
        websocket: WebSocket,
        session_id: str,
        child_id: str
    ):
        """Handle WebSocket connection lifecycle."""
        await self.connection_manager.connect(session_id, websocket)
        
        # Initialize session
        if session_id not in self.sessions:
            self.sessions[session_id] = {
                "child_id": child_id,
                "conversation_history": [],
                "created_at": datetime.utcnow().isoformat(),
            }
        
        try:
            while True:
                # Receive message from client
                data = await websocket.receive_json()
                
                message_type = data.get("type")
                
                if message_type == "message":
                    # Handle incoming message
                    await self._handle_message(session_id, child_id, data)
                
                elif message_type == "ping":
                    # Keep-alive
                    await websocket.send_json({"type": "pong"})
                
                else:
                    await websocket.send_json({
                        "type": "error",
                        "message": f"Unknown message type: {message_type}"
                    })
        
        except WebSocketDisconnect:
            self.connection_manager.disconnect(session_id)
        except Exception as e:
            print(f"[WS ERROR] {str(e)}")
            await websocket.send_json({
                "type": "error",
                "message": f"Internal error: {str(e)}"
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
        
        if not user_message.strip():
            await self.connection_manager.send_json(session_id, {
                "type": "error",
                "message": "Empty message"
            })
            return
        
        # Get session state
        session = self.sessions.get(session_id, {})
        conversation_history = session.get("conversation_history", [])
        
        # TODO: Load child profile from database
        child_profile = None  # Replace with actual DB call
        
        # Add user message to history
        conversation_history.append({
            "role": "user",
            "content": user_message
        })
        
        # Stream response from Claude
        async for chunk in self.claude_service.stream_conversation(
            child_id=child_id,
            user_message=user_message,
            conversation_history=conversation_history,
            child_profile=child_profile
        ):
            # Parse chunk
            chunk_data = json.loads(chunk)
            
            # Send to client
            await self.connection_manager.send_json(session_id, chunk_data)
            
            # If complete message, update conversation history
            if chunk_data.get("type") == "complete":
                response = chunk_data.get("response", {})
                response_text = response.get("response_text", "")
                
                conversation_history.append({
                    "role": "assistant",
                    "content": response_text
                })
                
                # Update session
                session["conversation_history"] = conversation_history
                session["last_message_at"] = datetime.utcnow().isoformat()
                
                # Trigger assessment if needed
                if response.get("should_assess"):
                    skill_attempted = response.get("skill_attempted")
                    if skill_attempted:
                        # Run assessment asynchronously (don't await)
                        # In production, use background task queue
                        print(f"[ASSESSMENT] Triggering for skill: {skill_attempted.get('skill_id')}")
