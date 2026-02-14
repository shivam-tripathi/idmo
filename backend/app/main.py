"""
FastAPI Application Entry Point
"""
from fastapi import FastAPI, WebSocket
from fastapi.middleware.cors import CORSMiddleware
from app.config import settings
from app.api.routes import health, conversation, profile, admin, voice
from app.api.websocket import ConnectionManager, ConversationWebSocketHandler
from app.services.claude_service import ClaudeService
from app.services.safety_service import SafetyService
from app.services.persistence_service import PersistenceService
from app.services.character_service import character_service
from app.db.mongo import connect_mongo, disconnect_mongo
from app.logger import setup_logging, get_logger

# Initialize logging
setup_logging()
logger = get_logger(__name__)

app = FastAPI(
    title="IDMO Backend API",
    description="Interest-Driven Microskill Orchestration Engine",
    version="1.0.0",
)

# CORS configuration
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Configure for production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include routers
app.include_router(health.router)
app.include_router(conversation.router)
app.include_router(profile.router)
app.include_router(voice.router)
app.include_router(admin.router)

# WebSocket connection manager
connection_manager = ConnectionManager()
ws_handler = None


@app.on_event("startup")
async def startup_event():
    """Initialize services on startup"""
    global ws_handler
    
    logger.info(f"Starting IDMO Backend on {settings.api_host}:{settings.api_port}")
    if settings.use_ollama:
        logger.info(f"🦙 Using Ollama at {settings.ollama_base_url} with model {settings.ollama_model}")
    else:
        logger.info(f"🤖 Using Anthropic API with model {settings.anthropic_model}")
    
    # Initialize services
    safety_service = SafetyService()
    claude_service = ClaudeService(settings, safety_service)
    db = await connect_mongo()
    persistence_service = PersistenceService(db) if db is not None else None

    # Initialize character service with database connection
    if db is not None:
        character_service.db = db
        character_count = await db.characters.count_documents({"is_active": True})
        if character_count == 0:
            logger.warning(
                "No active characters found in MongoDB. Run `make seed-characters` to load initial character data."
            )

    # Initialize WebSocket handler
    ws_handler = ConversationWebSocketHandler(
        claude_service=claude_service,
        safety_service=safety_service,
        connection_manager=connection_manager,
        persistence_service=persistence_service,
    )

    logger.info("Services initialized")


@app.on_event("shutdown")
async def shutdown_event():
    """Cleanup on shutdown"""
    logger.info("Shutting down IDMO Backend")
    await disconnect_mongo()


from typing import Optional

@app.websocket("/ws/conversation/{session_id}")
async def websocket_conversation(
    websocket: WebSocket, 
    session_id: str, 
    child_id: str,
    character_id: Optional[str] = None
):
    """WebSocket endpoint for streaming conversations.
    
    Usage: ws://localhost:8000/ws/conversation/{session_id}?child_id={child_id}&character_id={character_id}
    """
    if ws_handler is None:
        await websocket.close(code=1011, reason="Service not initialized")
        return
    
    await ws_handler.handle_connection(websocket, session_id, child_id, character_id)


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        "app.main:app",
        host=settings.api_host,
        port=settings.api_port,
        reload=True,
    )
