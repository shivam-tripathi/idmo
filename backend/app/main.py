"""
FastAPI Application Entry Point
"""
from typing import Optional

from fastapi import FastAPI, WebSocket, Query, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from fastapi.middleware.cors import CORSMiddleware
from slowapi import _rate_limit_exceeded_handler
from slowapi.errors import RateLimitExceeded
from app.config import settings
from app.limiter import limiter
from app.api.routes import health, conversation, profile, admin, voice, auth, children, admin_tracks, tracks, analytics
from app.api.websocket import ConnectionManager, ConversationWebSocketHandler
from app.services.dependencies import get_safety_service, get_orchestration_service, get_persistence_service
from app.services.character_service import character_service
from app.services.learning_track_service import learning_track_service
from app.services.academic_assessment_service import academic_assessment_service
from app.services.analytics_service import analytics_service
from app.services.misconception_service import misconception_service
from app.services.summary_service import summary_service
from app.services.notification_service import notification_service
from app.services.auth_service import decode_token
from app.db.mongo import connect_mongo, disconnect_mongo, get_db
from app.logger import setup_logging, get_logger

# Initialize logging
setup_logging()
logger = get_logger(__name__)

app = FastAPI(
    title="IDMO Backend API",
    description="Interest-Driven Microskill Orchestration Engine",
    version="1.0.0",
)

# Rate limiter setup
app.state.limiter = limiter
app.add_exception_handler(RateLimitExceeded, _rate_limit_exceeded_handler)

@app.exception_handler(RequestValidationError)
async def validation_exception_handler(request: Request, exc: RequestValidationError):
    """Log validation errors and return descriptive messages."""
    errors = exc.errors()
    # Find the first useful error message
    msg = "Validation error"
    if errors:
        error = errors[0]
        # Format the field location (e.g., "password" instead of ["body", "password"])
        field = ".".join(str(loc) for loc in error.get("loc", []) if loc != "body")
        error_msg = error.get("msg", "")
        # Remove "Value error, " prefix if present (added by Pydantic validators)
        if error_msg.startswith("Value error, "):
            error_msg = error_msg.replace("Value error, ", "")

        msg = f"{field}: {error_msg}" if field else error_msg

    logger.warning(f"Validation error on {request.method} {request.url}: {msg}")
    return JSONResponse(
        status_code=422,
        content={"detail": msg, "errors": errors},
    )

@app.exception_handler(Exception)
async def global_exception_handler(request: Request, exc: Exception):
    """Log full exception and return generic error message."""
    logger.exception(f"Unhandled exception in {request.method} {request.url}")
    return JSONResponse(
        status_code=500,
        content={"detail": "Internal server error"},
    )

# CORS configuration
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.allow_origins,
    allow_credentials=True if "*" not in settings.allow_origins else False,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include routers
app.include_router(health.router)
app.include_router(auth.router)
app.include_router(children.router)
app.include_router(conversation.router)
app.include_router(profile.router)
app.include_router(voice.router)
app.include_router(admin.router)
app.include_router(admin_tracks.router)
app.include_router(tracks.router)
app.include_router(analytics.router)

# WebSocket connection manager
connection_manager = ConnectionManager()
ws_handler = None


@app.on_event("startup")
async def startup_event():
    """Initialize services on startup"""
    global ws_handler

    logger.info(f"Starting IDMO Backend on {settings.api_host}:{settings.api_port}")
    logger.info(
        "🤖 %s model: %s (assessment: %s)",
        settings.orchestration_backend,
        settings.model_name,
        settings.assessment_model_name,
    )

    # Initialize services
    db = await connect_mongo()
    safety_service = get_safety_service()
    orchestration_service = get_orchestration_service()
    persistence_service = get_persistence_service() if db is not None else None

    # Initialize character service with database connection
    if db is not None:
        character_service.db = db
        character_count = await db.characters.count_documents({"is_active": True})
        if character_count == 0:
            logger.warning(
                "No active characters found in MongoDB. Run `make seed-characters` to load initial character data."
            )

        # Initialize learning track services
        learning_track_service.db = db
        academic_assessment_service.db = db
        track_count = await db.learning_tracks.count_documents({"is_active": True})
        if track_count == 0:
            logger.warning(
                "No active learning tracks found in MongoDB. Run seed script to load initial track data."
            )

        # Initialize analytics services
        analytics_service.db = db
        misconception_service.db = db
        summary_service.db = db
        notification_service.db = db

        # Connect summary service to analytics service
        analytics_service.summary_service = summary_service

    # Initialize WebSocket handler
    ws_handler = ConversationWebSocketHandler(
        orchestration_service=orchestration_service,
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


@app.websocket("/ws/conversation/{session_id}")
async def websocket_conversation(
    websocket: WebSocket,
    session_id: str,
    child_id: str,
    character_id: Optional[str] = None,
    token: Optional[str] = Query(default=None),
):
    """WebSocket endpoint for streaming conversations.

    Usage: ws://localhost:8000/ws/conversation/{session_id}?child_id={child_id}&character_id={character_id}&token={jwt}
    """
    if ws_handler is None:
        await websocket.close(code=1011, reason="Service not initialized")
        return

    # Authenticate via token query param
    if not token:
        await websocket.close(code=4001, reason="Missing token")
        return

    payload = decode_token(token)
    if payload is None or payload.get("type") != "access":
        await websocket.close(code=4001, reason="Invalid or expired token")
        return

    db = get_db()
    if db is None:
        await websocket.close(code=1011, reason="Database not configured")
        return

    parent = await db.parents.find_one({"parent_id": payload["sub"]})
    if parent is None or not parent.get("is_active", True):
        await websocket.close(code=4001, reason="Parent not found or inactive")
        return

    if child_id not in parent.get("child_ids", []):
        await websocket.close(code=4003, reason="Not authorized for this child")
        return

    # Verify session belongs to the claimed child
    session_doc = await db.sessions.find_one({"session_id": session_id})
    if session_doc and session_doc.get("child_id") != child_id:
        await websocket.close(code=4003, reason="Session does not belong to this child")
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
