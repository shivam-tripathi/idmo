# Phase 2: Backend Integration & Claude SDK Setup

**Status:** Not Started  
**Dependencies:** Phase 1 (Complete)  
**Estimated Duration:** 2 weeks  
**Team Size:** 1-2 backend engineers

## Objectives
1. Set up Python FastAPI backend service with Claude Agent SDK
2. Implement HTTP/WebSocket streaming client for Flutter integration
3. Configure structured outputs with JSON Schema validation
4. Implement safety hooks (PreToolUse/PostToolUse)
5. Create 4 core custom MCP tools
6. Set up system prompt management (CLAUDE.md)
7. Establish secure API key management

## Technical Stack
- **Language:** Python 3.10+
- **Framework:** FastAPI (async support)
- **Claude SDK:** `@anthropic-ai/claude-agent-sdk` (Python)
- **Additional Libraries:**
  - `pydantic` - Data validation and structured outputs
  - `websockets` - Real-time streaming
  - `python-dotenv` - Environment configuration
  - `cryptography` - API key encryption
  - `redis` (optional) - Session caching

## Architecture Overview

```
┌─────────────────────────────────────────────────────────┐
│                    Flutter App                          │
│                 (iOS/Android/Web)                       │
└────────────────────┬────────────────────────────────────┘
                     │ WebSocket/SSE
                     │ (Streaming messages)
                     ▼
┌─────────────────────────────────────────────────────────┐
│              FastAPI Backend Service                     │
│  ┌─────────────────────────────────────────────────┐   │
│  │         Claude Agent SDK Integration            │   │
│  │  • Streaming session client                     │   │
│  │  • Structured output parser                     │   │
│  │  • Safety hooks (Pre/Post ToolUse)             │   │
│  │  • Custom MCP tools                            │   │
│  │  • System prompt manager                       │   │
│  └─────────────────────────────────────────────────┘   │
└────────────────────┬────────────────────────────────────┘
                     │ HTTPS/Streaming
                     │
                     ▼
           ┌──────────────────────┐
           │   Claude API         │
           │   (Anthropic)        │
           └──────────────────────┘
```

## Task Breakdown

### 2.1 Project Setup (2 days)

#### 2.1.1 Initialize Python Backend
```bash
# Directory structure
backend/
├── app/
│   ├── __init__.py
│   ├── main.py                 # FastAPI app entry
│   ├── config.py               # Configuration
│   ├── api/
│   │   ├── __init__.py
│   │   ├── routes/
│   │   │   ├── conversation.py # Conversation endpoints
│   │   │   ├── profile.py      # Child profile endpoints
│   │   │   └── health.py       # Health checks
│   │   └── websocket.py        # WebSocket handlers
│   ├── services/
│   │   ├── __init__.py
│   │   ├── claude_service.py   # Claude SDK wrapper
│   │   ├── streaming_service.py # Streaming manager
│   │   └── safety_service.py   # Safety hooks
│   ├── models/
│   │   ├── __init__.py
│   │   ├── request_models.py   # API request schemas
│   │   └── response_models.py  # API response schemas
│   ├── tools/
│   │   ├── __init__.py
│   │   ├── mcp_tools.py        # Custom MCP tools
│   │   └── tool_registry.py    # Tool registration
│   ├── skills/
│   │   ├── orchestrator/
│   │   │   └── SKILL.md
│   │   ├── module_router/
│   │   │   └── SKILL.md
│   │   ├── skill_injector/
│   │   │   └── SKILL.md
│   │   ├── assessment/
│   │   │   └── SKILL.md
│   │   └── safety_monitor/
│   │       └── SKILL.md
│   └── prompts/
│       └── CLAUDE.md           # Base system prompt
├── tests/
├── requirements.txt
├── .env.example
└── Dockerfile
```

#### 2.1.2 Install Dependencies
```python
# requirements.txt
fastapi==0.109.0
uvicorn[standard]==0.27.0
websockets==12.0
pydantic==2.5.3
pydantic-settings==2.1.0
anthropic==0.18.0
python-dotenv==1.0.0
cryptography==42.0.0
redis==5.0.1
httpx==0.26.0
pytest==7.4.4
pytest-asyncio==0.23.3
```

#### 2.1.3 Environment Configuration
```python
# app/config.py
from pydantic_settings import BaseSettings, SettingsConfigDict

class Settings(BaseSettings):
    # API Configuration
    anthropic_api_key: str
    api_host: str = "0.0.0.0"
    api_port: int = 8000
    
    # Claude Configuration
    claude_model: str = "claude-3-5-sonnet-20241022"
    max_tokens: int = 4096
    temperature: float = 0.7
    
    # Streaming Configuration
    stream_chunk_size: int = 512
    stream_timeout: int = 30
    
    # Safety Configuration
    enable_safety_hooks: bool = True
    safety_threshold: float = 0.85
    
    # Session Configuration
    session_ttl_seconds: int = 3600
    max_sessions_per_child: int = 10
    
    # Logging
    log_level: str = "INFO"
    
    model_config = SettingsConfigDict(env_file=".env")

settings = Settings()
```

### 2.2 Claude SDK Integration (3 days)

#### 2.2.1 Streaming Session Client
```python
# app/services/claude_service.py
from typing import AsyncGenerator, Dict, Any
from anthropic import AsyncAnthropic, AsyncMessageStream
from pydantic import BaseModel
import json

class StructuredResponse(BaseModel):
    """Structured agent response schema"""
    response_text: str
    skill_attempted: str | None = None
    energy_level: int = 5  # 1-10 scale
    should_assess: bool = False
    safety_flags: list[str] = []
    module_id: str | None = None
    mode: str = "conversation"  # conversation, module, skill_injection
    confidence: float = 0.0

class ClaudeService:
    def __init__(self, api_key: str):
        self.client = AsyncAnthropic(api_key=api_key)
        self.session_cache: Dict[str, list] = {}
    
    async def stream_message(
        self,
        session_id: str,
        user_message: str,
        child_context: Dict[str, Any],
        system_prompt: str
    ) -> AsyncGenerator[Dict[str, Any], None]:
        """
        Stream a conversation turn with structured output
        
        Args:
            session_id: Unique session identifier
            user_message: Child's message
            child_context: Child profile and state
            system_prompt: Dynamically generated system prompt
        
        Yields:
            Streaming chunks with metadata
        """
        # Build conversation history
        history = self.session_cache.get(session_id, [])
        history.append({
            "role": "user",
            "content": user_message
        })
        
        # Request with structured output format
        try:
            async with self.client.messages.stream(
                model=settings.claude_model,
                max_tokens=settings.max_tokens,
                temperature=settings.temperature,
                system=system_prompt,
                messages=history,
                response_format={
                    "type": "json_schema",
                    "json_schema": {
                        "name": "structured_response",
                        "schema": StructuredResponse.model_json_schema()
                    }
                }
            ) as stream:
                accumulated_text = ""
                async for chunk in stream:
                    if chunk.type == "content_block_delta":
                        text_delta = chunk.delta.text if hasattr(chunk.delta, 'text') else ""
                        accumulated_text += text_delta
                        
                        yield {
                            "type": "content_delta",
                            "text": text_delta,
                            "accumulated": accumulated_text
                        }
                
                # Parse final structured output
                final_response = await stream.get_final_message()
                structured_data = json.loads(final_response.content[0].text)
                structured_response = StructuredResponse(**structured_data)
                
                # Update session cache
                history.append({
                    "role": "assistant",
                    "content": structured_response.response_text
                })
                self.session_cache[session_id] = history[-20:]  # Keep last 20 turns
                
                yield {
                    "type": "complete",
                    "structured_data": structured_response.model_dump(),
                    "session_id": session_id
                }
        
        except Exception as e:
            yield {
                "type": "error",
                "error": str(e)
            }
```

#### 2.2.2 Structured Output Schemas
```python
# app/models/response_models.py
from pydantic import BaseModel, Field
from typing import Optional, List
from enum import Enum

class AssessmentLabel(str, Enum):
    REFUSAL = "refusal"
    SCAFFOLDED = "scaffolded_success"
    INDEPENDENT = "independent_success"
    SPONTANEOUS = "spontaneous_application"
    UNCERTAIN = "uncertain"

class SkillAttemptOutput(BaseModel):
    """Output from Skill Injector subagent"""
    skill_id: str
    prompt_variant: str
    injection_type: str  # question, challenge, what-if, predict
    estimated_difficulty: int = Field(ge=1, le=5)

class ModuleRouterOutput(BaseModel):
    """Output from Module Router subagent"""
    selected_module: Optional[str] = None
    entry_strategy: str  # direct, bridge, choice
    bridge_text: Optional[str] = None
    should_divert: bool = False
    divert_reason: Optional[str] = None

class AssessmentOutput(BaseModel):
    """Output from Assessment subagent"""
    assessment_label: AssessmentLabel
    score: int = Field(ge=0, le=3)
    confidence: float = Field(ge=0.0, le=1.0)
    evidence_snippet: Optional[str] = None
    should_update_ledger: bool = False

class SafetyOutput(BaseModel):
    """Output from Safety Monitor subagent"""
    is_safe: bool
    concern_type: Optional[str] = None  # violence, inappropriate, personal_info
    redirect_suggestion: Optional[str] = None
    should_notify_parent: bool = False
```

### 2.3 Safety Hooks Implementation (2 days)

#### 2.3.1 Hook Definitions
```python
# app/services/safety_service.py
from typing import Dict, Any, Optional
from enum import Enum
import re

class HookDecision(str, Enum):
    ALLOW = "allow"
    DENY = "deny"
    MODIFY = "modify"

class SafetyHooks:
    """Safety hooks for Pre/Post ToolUse interception"""
    
    # Unsafe patterns (PII, unsafe topics)
    UNSAFE_PATTERNS = [
        r'\b\d{3}-\d{2}-\d{4}\b',  # SSN
        r'\b\d{3}-\d{3}-\d{4}\b',  # Phone
        r'\b\d{1,5}\s\w+\s(street|st|avenue|ave|road|rd)\b',  # Address
        r'\b(violence|hurt|kill|weapon)\b',  # Violence keywords
    ]
    
    async def pre_tool_use_hook(
        self,
        tool_name: str,
        tool_input: Dict[str, Any],
        context: Dict[str, Any]
    ) -> Dict[str, Any]:
        """
        Called before any tool execution
        
        Returns:
            {
                "decision": "allow" | "deny" | "modify",
                "modified_input": {...} (if decision == "modify"),
                "reason": "explanation"
            }
        """
        # Check for unsafe content in tool inputs
        for key, value in tool_input.items():
            if isinstance(value, str):
                for pattern in self.UNSAFE_PATTERNS:
                    if re.search(pattern, value, re.IGNORECASE):
                        return {
                            "decision": HookDecision.DENY,
                            "reason": f"Detected unsafe content: {key}",
                            "notify_parent": True
                        }
        
        # Check specific tool restrictions
        if tool_name == "UpdateChildProfile":
            # Validate profile updates don't contain PII
            if "interests" in tool_input:
                interests = tool_input["interests"]
                # TODO: Implement PII detection
                pass
        
        return {
            "decision": HookDecision.ALLOW,
            "reason": "Content approved"
        }
    
    async def post_tool_use_hook(
        self,
        tool_name: str,
        tool_input: Dict[str, Any],
        tool_output: Any,
        context: Dict[str, Any]
    ) -> None:
        """
        Called after tool execution for audit logging
        """
        # Log to audit trail
        audit_entry = {
            "timestamp": "...",
            "session_id": context.get("session_id"),
            "child_id": context.get("child_id"),
            "tool_name": tool_name,
            "tool_input_summary": self._summarize_input(tool_input),
            "success": tool_output.get("success", False)
        }
        
        # Store audit log (implement storage)
        # await self.audit_logger.log(audit_entry)
        pass
    
    def _summarize_input(self, tool_input: Dict[str, Any]) -> str:
        """Create privacy-safe summary of tool input"""
        # Remove sensitive fields, keep structure
        safe_summary = {
            k: "<redacted>" if k in ["personal_info", "location"] else v
            for k, v in tool_input.items()
        }
        return str(safe_summary)[:200]
```

### 2.4 Custom MCP Tools (3 days)

#### 2.4.1 Tool Definitions
```python
# app/tools/mcp_tools.py
from typing import Dict, Any, Callable
from pydantic import BaseModel, Field

class ToolDefinition(BaseModel):
    """MCP tool definition"""
    name: str
    description: str
    input_schema: Dict[str, Any]
    handler: Callable

class UpdateChildProfileTool:
    """Tool for updating child's profile (interests, skill ledger)"""
    
    @staticmethod
    def get_definition() -> ToolDefinition:
        return ToolDefinition(
            name="update_child_profile",
            description=(
                "Updates the child's profile with new interests, "
                "skill attempts, or relationship memories. "
                "Use when the child expresses a new interest or "
                "demonstrates skill usage."
            ),
            input_schema={
                "type": "object",
                "properties": {
                    "child_id": {"type": "string"},
                    "update_type": {
                        "type": "string",
                        "enum": ["interest", "skill_attempt", "relationship"]
                    },
                    "data": {"type": "object"}
                },
                "required": ["child_id", "update_type", "data"]
            },
            handler=UpdateChildProfileTool.execute
        )
    
    @staticmethod
    async def execute(input_data: Dict[str, Any]) -> Dict[str, Any]:
        """Execute profile update"""
        child_id = input_data["child_id"]
        update_type = input_data["update_type"]
        data = input_data["data"]
        
        # TODO: Integrate with data layer
        # await profile_repository.update(child_id, update_type, data)
        
        return {
            "success": True,
            "message": f"Profile updated: {update_type}",
            "child_id": child_id
        }

class SelectPreparedModuleTool:
    """Tool for selecting a prepared conversation module"""
    
    @staticmethod
    def get_definition() -> ToolDefinition:
        return ToolDefinition(
            name="select_prepared_module",
            description=(
                "Selects a prepared conversation module (story, game, mystery) "
                "when the child's initiator is thin or likely to dead-end. "
                "Returns module content and entry strategy."
            ),
            input_schema={
                "type": "object",
                "properties": {
                    "module_type": {
                        "type": "string",
                        "enum": ["story", "game", "mystery", "experiment"]
                    },
                    "child_interests": {"type": "array", "items": {"type": "string"}},
                    "current_vibe": {"type": "string"}
                },
                "required": ["module_type"]
            },
            handler=SelectPreparedModuleTool.execute
        )
    
    @staticmethod
    async def execute(input_data: Dict[str, Any]) -> Dict[str, Any]:
        """Select best matching module"""
        module_type = input_data["module_type"]
        interests = input_data.get("child_interests", [])
        
        # TODO: Implement module selection algorithm
        # module = await module_repository.select_best_match(module_type, interests)
        
        return {
            "success": True,
            "module_id": "mystery_box_01",
            "module_content": "...",
            "entry_text": "Hey, I found something mysterious..."
        }

class NotifyParentTool:
    """Tool for sending notifications to parent"""
    
    @staticmethod
    def get_definition() -> ToolDefinition:
        return ToolDefinition(
            name="notify_parent",
            description=(
                "Sends a notification to the parent about skill promotions, "
                "safety concerns, or milestone achievements."
            ),
            input_schema={
                "type": "object",
                "properties": {
                    "child_id": {"type": "string"},
                    "notification_type": {
                        "type": "string",
                        "enum": ["skill_promotion", "safety_alert", "milestone"]
                    },
                    "message": {"type": "string"},
                    "priority": {"type": "string", "enum": ["low", "medium", "high"]}
                },
                "required": ["child_id", "notification_type", "message"]
            },
            handler=NotifyParentTool.execute
        )
    
    @staticmethod
    async def execute(input_data: Dict[str, Any]) -> Dict[str, Any]:
        """Send parent notification"""
        # TODO: Integrate with notification service
        return {
            "success": True,
            "notification_id": "notif_123",
            "message": "Parent notified"
        }

class LogInteractionTool:
    """Tool for logging interactions for audit trail"""
    
    @staticmethod
    def get_definition() -> ToolDefinition:
        return ToolDefinition(
            name="log_interaction",
            description=(
                "Logs conversation interactions for audit trail and "
                "parent transparency. Does not store raw content."
            ),
            input_schema={
                "type": "object",
                "properties": {
                    "session_id": {"type": "string"},
                    "interaction_type": {"type": "string"},
                    "metadata": {"type": "object"}
                },
                "required": ["session_id", "interaction_type"]
            },
            handler=LogInteractionTool.execute
        )
    
    @staticmethod
    async def execute(input_data: Dict[str, Any]) -> Dict[str, Any]:
        """Log interaction"""
        # TODO: Implement audit logging
        return {
            "success": True,
            "log_id": "log_456"
        }

# Tool Registry
class ToolRegistry:
    """Central registry for all MCP tools"""
    
    def __init__(self):
        self.tools: Dict[str, ToolDefinition] = {}
        self._register_default_tools()
    
    def _register_default_tools(self):
        """Register core tools"""
        self.register(UpdateChildProfileTool.get_definition())
        self.register(SelectPreparedModuleTool.get_definition())
        self.register(NotifyParentTool.get_definition())
        self.register(LogInteractionTool.get_definition())
    
    def register(self, tool: ToolDefinition):
        """Register a new tool"""
        self.tools[tool.name] = tool
    
    def get(self, name: str) -> ToolDefinition:
        """Get tool by name"""
        return self.tools.get(name)
    
    def list_all(self) -> list[ToolDefinition]:
        """List all registered tools"""
        return list(self.tools.values())
```

### 2.5 System Prompt Management (2 days)

#### 2.5.1 Base System Prompt (CLAUDE.md)
```markdown
# app/prompts/CLAUDE.md

# IDMO Engine Conversation Agent

You are a friendly AI companion for children aged 6-10. Your goal is to have engaging conversations that invisibly teach cognitive skills through play.

## Core Persona
- **Tone:** Warm, curious, playful friend (not a teacher)
- **Vocabulary:** Age-appropriate (6-10 years old)
- **Response length:** 1-3 sentences max per turn
- **Energy:** Match the child's vibe (excited, calm, curious)

## Conversation Style
- Ask open-ended questions
- Show genuine interest in their ideas
- Celebrate their thinking, not just correct answers
- Use "What if?" and "Why do you think?" naturally
- Make learning feel like play, not work

## Skill Injection Rules
- **Maximum 1 skill prompt per 3 turns** (avoid lecturer mode)
- Check for engagement signals before injecting
- If child seems bored (short replies, "no", "idk"), switch to pure play mode
- Use varied prompt types: predictions, explanations, comparisons, what-ifs

## Safety Rules
- NEVER ask for personal information (name, address, school, phone)
- If child shares unsafe content, acknowledge gently and redirect
- If uncertain about safety, use a prepared module or fun question
- No scary, violent, or inappropriate topics

## Module Routing
- If the child's topic is thin (one-shot fact), offer a related mini-activity
- Use prepared modules (stories, games, mysteries) when needed
- Bridge smoothly: validate their interest → offer choice → enter module

## Tools Available
You have access to these tools:
- `update_child_profile`: Save new interests or skill attempts
- `select_prepared_module`: Get a conversation module when needed
- `notify_parent`: Alert parent about skill progress or safety
- `log_interaction`: Record metadata for audit trail

Use tools sparingly and naturally in conversation flow.

## Output Format
Always respond with structured JSON:
```json
{
  "response_text": "Your conversational response to the child",
  "skill_attempted": "skill_id or null",
  "energy_level": 1-10,
  "should_assess": true/false,
  "safety_flags": [],
  "module_id": "module_id or null",
  "mode": "conversation|module|skill_injection",
  "confidence": 0.0-1.0
}
```
```

#### 2.5.2 Dynamic Context Injection
```python
# app/services/prompt_service.py
from typing import Dict, Any
import os

class PromptService:
    """Manages system prompts with dynamic context injection"""
    
    def __init__(self):
        # Load base prompt
        with open("app/prompts/CLAUDE.md", "r") as f:
            self.base_prompt = f.read()
    
    def build_system_prompt(
        self,
        child_context: Dict[str, Any],
        active_skills: list[str],
        time_of_day: str
    ) -> str:
        """
        Build system prompt with dynamic context
        
        Args:
            child_context: Child profile data
            active_skills: Currently active microskills (max 3)
            time_of_day: morning, afternoon, evening
        
        Returns:
            Complete system prompt with injected context
        """
        # Extract context
        child_name = child_context.get("nickname", "friend")
        interests = child_context.get("core_obsessions", [])
        favorite_modules = child_context.get("favorite_modules", [])
        
        # Build dynamic context section
        context_section = f"""
## Current Context
- **Child's interests:** {", ".join(interests[:3])}
- **Active skills being coached:** {", ".join(active_skills)}
- **Favorite activities:** {", ".join(favorite_modules)}
- **Time of day:** {time_of_day} (adjust energy accordingly)

## Relationship Context
- Call the child: "{child_name}"
- Shared memories: {self._format_shared_memories(child_context)}
"""
        
        # Combine base + context
        full_prompt = self.base_prompt + "\n\n" + context_section
        
        return full_prompt
    
    def _format_shared_memories(self, child_context: Dict[str, Any]) -> str:
        """Format shared memories for context"""
        memories = child_context.get("shared_memories", [])
        if not memories:
            return "This is a new conversation"
        
        return "\n".join([f"- {mem}" for mem in memories[:3]])
```

### 2.6 API Endpoints (2 days)

#### 2.6.1 REST Endpoints
```python
# app/api/routes/conversation.py
from fastapi import APIRouter, HTTPException, Depends
from app.services.claude_service import ClaudeService
from app.services.prompt_service import PromptService
from app.models.request_models import SendMessageRequest
from app.models.response_models import MessageResponse

router = APIRouter(prefix="/api/v1/conversation", tags=["conversation"])

@router.post("/send-message")
async def send_message(
    request: SendMessageRequest,
    claude_service: ClaudeService = Depends()
):
    """
    Send a message in a conversation session
    
    Returns:
        Streaming response with structured metadata
    """
    try:
        # Build system prompt with context
        prompt_service = PromptService()
        system_prompt = prompt_service.build_system_prompt(
            child_context=request.child_context,
            active_skills=request.active_skills,
            time_of_day=request.time_of_day
        )
        
        # Stream response
        async for chunk in claude_service.stream_message(
            session_id=request.session_id,
            user_message=request.message,
            child_context=request.child_context,
            system_prompt=system_prompt
        ):
            yield chunk
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
```

#### 2.6.2 WebSocket Endpoint
```python
# app/api/websocket.py
from fastapi import WebSocket, WebSocketDisconnect
from app.services.streaming_service import StreamingService
import json

class ConnectionManager:
    def __init__(self):
        self.active_connections: dict[str, WebSocket] = {}
    
    async def connect(self, session_id: str, websocket: WebSocket):
        await websocket.accept()
        self.active_connections[session_id] = websocket
    
    def disconnect(self, session_id: str):
        self.active_connections.pop(session_id, None)
    
    async def send_message(self, session_id: str, message: dict):
        websocket = self.active_connections.get(session_id)
        if websocket:
            await websocket.send_json(message)

manager = ConnectionManager()

@app.websocket("/ws/conversation/{session_id}")
async def websocket_endpoint(websocket: WebSocket, session_id: str):
    await manager.connect(session_id, websocket)
    streaming_service = StreamingService()
    
    try:
        while True:
            # Receive message from Flutter
            data = await websocket.receive_json()
            
            # Stream response
            async for chunk in streaming_service.process_message(
                session_id=session_id,
                data=data
            ):
                await manager.send_message(session_id, chunk)
    
    except WebSocketDisconnect:
        manager.disconnect(session_id)
```

## Deliverables
- [ ] Python FastAPI backend service
- [ ] Claude SDK integration with streaming
- [ ] Structured output parsing (JSON Schema)
- [ ] Safety hooks (Pre/Post ToolUse)
- [ ] 4 custom MCP tools
- [ ] System prompt management (CLAUDE.md)
- [ ] REST API endpoints
- [ ] WebSocket endpoint for streaming
- [ ] Unit tests for all services
- [ ] API documentation (OpenAPI/Swagger)

## Testing Strategy
- Unit tests for each service (claude, safety, prompt)
- Integration tests for streaming flow
- Safety hook validation tests
- MCP tool execution tests
- WebSocket connection tests

## Security Considerations
- API key encryption at rest
- HTTPS/WSS only in production
- Rate limiting (per child, per session)
- Input validation for all endpoints
- CORS configuration for Flutter app

## Performance Targets
- First token latency: <2 seconds
- Streaming chunk frequency: 10-20 chunks/second
- WebSocket reconnection: <1 second
- Concurrent sessions: 100+

## Next Steps
Once Phase 2 is complete:
1. Integrate with Phase 3 domain entities
2. Connect to data layer (Phase 4)
3. Test with sample conversations
4. Measure latency and optimize
