# Quick Reference: IDMO Engine v1 Architecture

## System Overview

```
┌──────────────────────────────────────────────────────────────┐
│                     Flutter Mobile App                        │
│                    (iOS/Android/Web)                          │
│  ┌────────────────────────────────────────────────────────┐  │
│  │  Presentation Layer (flutter_bloc)                     │  │
│  │  • Conversation Screen (streaming messages)            │  │
│  │  • Child Profile Screen                                │  │
│  │  • Parent Dashboard                                    │  │
│  └─────────────────────┬──────────────────────────────────┘  │
│                        │                                      │
│  ┌─────────────────────▼──────────────────────────────────┐  │
│  │  Domain Layer (Business Logic)                         │  │
│  │  • Entities (Child, Conversation, Skill, Module)       │  │
│  │  • Use Cases (SendMessage, UpdateProfile, etc.)        │  │
│  │  • Repository Interfaces                               │  │
│  └─────────────────────┬──────────────────────────────────┘  │
│                        │                                      │
│  ┌─────────────────────▼──────────────────────────────────┐  │
│  │  Data Layer (Persistence)                              │  │
│  │  • Repository Implementations                          │  │
│  │  • Local Data Source (SharedPreferences)               │  │
│  │  • Remote Data Source (HTTP/WebSocket)                 │  │
│  └─────────────────────┬──────────────────────────────────┘  │
└────────────────────────┼──────────────────────────────────────┘
                         │ REST API / WebSocket
                         │ (Streaming JSON)
                         ▼
┌──────────────────────────────────────────────────────────────┐
│              Python FastAPI Backend Service                   │
│  ┌────────────────────────────────────────────────────────┐  │
│  │  API Layer                                             │  │
│  │  • REST Endpoints (profiles, sessions, skills)        │  │
│  │  • WebSocket Handler (real-time streaming)            │  │
│  └─────────────────────┬──────────────────────────────────┘  │
│                        │                                      │
│  ┌─────────────────────▼──────────────────────────────────┐  │
│  │  Claude Agent SDK Integration                          │  │
│  │  • Streaming Session Client                            │  │
│  │  • Structured Output Parser (JSON Schema)              │  │
│  │  • Safety Hooks (PreToolUse/PostToolUse)              │  │
│  │  • System Prompt Manager (CLAUDE.md + context)        │  │
│  └─────────────────────┬──────────────────────────────────┘  │
│                        │                                      │
│  ┌─────────────────────▼──────────────────────────────────┐  │
│  │  Subagents (Specialized Claude Instances)             │  │
│  │  ┌──────────────────────────────────────────────────┐  │  │
│  │  │ 1. Orchestrator Agent                            │  │  │
│  │  │    • Main conversation router                    │  │  │
│  │  │    • Context assembly                            │  │  │
│  │  │    • Response generation                         │  │  │
│  │  └──────────────────────────────────────────────────┘  │  │
│  │  ┌──────────────────────────────────────────────────┐  │  │
│  │  │ 2. Module Router Subagent                        │  │  │
│  │  │    • Initiator depth check                       │  │  │
│  │  │    • Module selection                            │  │  │
│  │  │    • Bridge generation                           │  │  │
│  │  └──────────────────────────────────────────────────┘  │  │
│  │  ┌──────────────────────────────────────────────────┐  │  │
│  │  │ 3. Skill Injector Subagent                       │  │  │
│  │  │    • Skill template selection                    │  │  │
│  │  │    • Fatigue/novelty checks                      │  │  │
│  │  │    • Natural prompt generation                   │  │  │
│  │  └──────────────────────────────────────────────────┘  │  │
│  │  ┌──────────────────────────────────────────────────┐  │  │
│  │  │ 4. Assessment Subagent (Async)                   │  │  │
│  │  │    • Response categorization                     │  │  │
│  │  │    • Confidence scoring                          │  │  │
│  │  │    • Ledger update decisions                     │  │  │
│  │  └──────────────────────────────────────────────────┘  │  │
│  │  ┌──────────────────────────────────────────────────┐  │  │
│  │  │ 5. Safety Monitor Subagent                       │  │  │
│  │  │    • Content filtering                           │  │  │
│  │  │    • Unsafe topic detection                      │  │  │
│  │  │    • Redirect suggestions                        │  │  │
│  │  └──────────────────────────────────────────────────┘  │  │
│  └────────────────────────────────────────────────────────┘  │
│                        │                                      │
│  ┌─────────────────────▼──────────────────────────────────┐  │
│  │  Custom MCP Tools                                      │  │
│  │  • UpdateChildProfile                                  │  │
│  │  • SelectPreparedModule                                │  │
│  │  • NotifyParent                                        │  │
│  │  • LogInteraction                                      │  │
│  └────────────────────────────────────────────────────────┘  │
└────────────────────────┬──────────────────────────────────────┘
                         │ HTTPS API Calls
                         ▼
              ┌──────────────────────┐
              │   Claude API         │
              │   (Anthropic)        │
              └──────────────────────┘
```

## Key Technologies

### Frontend (Flutter)
- **Language:** Dart 3.0+
- **Framework:** Flutter (iOS, Android, Web)
- **Architecture:** Clean Architecture (feature-first)
- **State Management:** flutter_bloc + Freezed
- **DI:** GetIt
- **Networking:** Dio + WebSocket
- **Functional:** Dartz (Either)
- **Storage:** SharedPreferences (local), REST (remote)

### Backend (Python)
- **Language:** Python 3.10+
- **Framework:** FastAPI (async)
- **AI SDK:** Claude Agent SDK (@anthropic-ai)
- **Validation:** Pydantic v2
- **WebSocket:** python-websockets
- **Deployment:** Docker containers

## Data Flow: Child Sends Message

```
1. User Input (Flutter)
   ↓
2. SendMessage Use Case (Domain)
   ↓
3. Conversation Repository (Data)
   ↓
4. WebSocket Send (Remote Data Source)
   ↓
5. FastAPI WebSocket Handler (Backend)
   ↓
6. Streaming Service (Backend)
   ↓
7. Claude Service (Backend)
   • Load child context
   • Build system prompt (CLAUDE.md + dynamic context)
   • Call Claude API with structured output schema
   ↓
8. PreToolUse Hooks (Safety)
   • Validate content before processing
   ↓
9. Orchestrator Agent (Claude)
   • Generate response with metadata
   ↓
10. Streaming Chunks (Backend → Flutter)
    • content_delta (multiple chunks)
    • complete (final + structured data)
    ↓
11. Conversation Bloc (Flutter)
    • Update state with streaming text
    ↓
12. UI Update (Flutter)
    • Display message incrementally
    ↓
13. Assessment Subagent (Async, Backend)
    • Analyze response
    • Update skill ledger if confident
    ↓
14. PostToolUse Hooks (Audit)
    • Log interaction metadata
```

## Core Entities

### Child
```dart
Child {
  id, nickname, ageYears,
  InterestGraph { coreObsessions, currentHooks, moduleAffinities },
  SkillLedger { activeSkills[max 3], skillHistories },
  RelationshipHistory { sharedMemories, energyPreference },
  MemorySettings { memoryOptIn, retentionDays }
}
```

### Conversation
```dart
ConversationSession {
  sessionId, childId,
  messages: [ConversationMessage],
  metadata: { tokensIn, tokensOut, safetyAlerts }
}
```

### Skill
```dart
MicroSkill {
  id, name, description, category,
  promptTemplates,
  recommendedAgeMin, recommendedAgeMax
}

SkillAttempt {
  id, skillId, sessionId,
  promptUsed, childResponse,
  assessment: AssessmentResult
}
```

### Module
```dart
PreparedModule {
  id, name, type,
  entryText, skillHooks, interestTags,
  content: ModuleContent
}
```

## API Endpoints Quick Reference

### REST
- `GET /health` - Health check
- `GET /api/v1/profile/{child_id}` - Get child profile
- `PATCH /api/v1/profile/{child_id}/interests` - Update interests
- `POST /api/v1/conversation/session` - Create session
- `GET /api/v1/conversation/session/{session_id}` - Get session
- `POST /api/v1/conversation/session/{session_id}/end` - End session
- `GET /api/v1/skills` - List skills
- `GET /api/v1/modules` - List modules

### WebSocket
- `WS /ws/conversation/{session_id}` - Streaming conversation

## Message Types (WebSocket)

### Client → Server
```json
{
  "type": "user_message",
  "message": "...",
  "child_context": { ... }
}
```

### Server → Client
```json
// Streaming
{ "type": "content_delta", "text": "...", "accumulated": "..." }
{ "type": "complete", "final_text": "...", "structured_data": { ... } }

// Events
{ "type": "assessment_complete", "assessment": { ... } }
{ "type": "safety_alert", "concern_type": "...", ... }
{ "type": "error", "error_code": "...", "message": "..." }
```

## Structured Output Schema

All agent responses include:
```json
{
  "response_text": "string",
  "skill_attempted": "skill_id | null",
  "energy_level": 1-10,
  "should_assess": boolean,
  "safety_flags": ["flag1", ...],
  "module_id": "module_id | null",
  "mode": "conversation|module|skill_injection",
  "confidence": 0.0-1.0
}
```

## Safety Layers

1. **PreToolUse Hooks** - Block unsafe operations before execution
2. **Safety Monitor Subagent** - Analyze content and suggest redirects
3. **PostToolUse Hooks** - Audit all operations
4. **PII Redaction** - Remove personal info from storage
5. **Parent Notifications** - Alert on safety concerns

## Custom MCP Tools

1. **UpdateChildProfile**
   - Updates interests, skill ledger, or relationships
   - Triggered when child expresses new interest or uses skill

2. **SelectPreparedModule**
   - Selects best matching module for thin initiators
   - Returns module content and entry strategy

3. **NotifyParent**
   - Sends notifications (skill promotion, safety alerts)
   - Priority levels: low, medium, high

4. **LogInteraction**
   - Logs metadata for audit trail
   - Does not store raw content by default

## File Structure

### Flutter App
```
lib/
├── core/              # Shared utilities
│   ├── error/
│   ├── network/
│   ├── utils/
│   └── widgets/
├── features/          # Feature modules
│   ├── child_profile/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── conversation/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   └── ...
├── injection_container.dart
└── main.dart
```

### Python Backend
```
backend/
├── app/
│   ├── api/           # REST + WebSocket
│   ├── services/      # Claude, Safety, Streaming
│   ├── tools/         # MCP tools
│   ├── skills/        # SKILL.md files
│   ├── prompts/       # CLAUDE.md
│   └── models/        # Pydantic schemas
├── tests/
├── requirements.txt
└── Dockerfile
```

## Performance Targets

- **First Token Latency:** <2 seconds
- **Streaming Frequency:** 10-20 chunks/second
- **WebSocket Reconnect:** <1 second
- **Concurrent Sessions:** 100+
- **Assessment Async:** Never blocks child response

## Success Metrics

- ✅ **Engagement:** >6 turns per session
- ✅ **Latency:** <2s first token
- ✅ **Assessment Confidence:** >70% for ledger updates
- ✅ **Safety:** Zero unsafe incidents
- ✅ **Parent Satisfaction:** ≥4/5

## Development Workflow

1. **Phase 2:** Python backend + Claude SDK
2. **Phase 3:** Flutter domain entities + use cases
3. **Phase 4:** Flutter data layer (repositories)
4. **Phase 5:** Subagents + MCP tools
5. **Phase 6:** Flutter UI + blocs
6. **Phase 7:** Advanced features (cost tracking, plugins)
7. **Phase 8:** Testing
8. **Phase 9:** Safety compliance
9. **Phase 10:** Deployment

## Testing Strategy

### Unit Tests
- Domain entities and use cases (mocked repos)
- Backend services (mocked Claude API)
- Safety hooks (all scenarios)

### Integration Tests
- End-to-end conversation flow
- Module routing logic
- Skill injection scenarios
- WebSocket stability

### Widget Tests
- Chat screen with streaming
- Profile screens
- Error handling UI

## Security Checklist

- [ ] API keys encrypted at rest
- [ ] HTTPS/WSS only in production
- [ ] Rate limiting per child
- [ ] Input validation all endpoints
- [ ] PII redaction automated
- [ ] Audit logging all operations
- [ ] Parent consent flows
- [ ] COPPA compliance

## Deployment

### Development
```bash
# Backend
cd backend && uvicorn app.main:app --reload

# Flutter
cd app && flutter run -d <device>
```

### Production
```bash
# Docker build
docker build -t idmo-backend:v1 backend/
docker run -p 8000:8000 idmo-backend:v1

# Flutter build
flutter build apk --release
flutter build ios --release
```

### Hosting Options
- **Backend:** Modal, Fly.io, Google Cloud Run, AWS ECS
- **Database:** PostgreSQL (managed service)
- **CDN:** Cloudflare (for Flutter web)

## Cost Tracking

Every API call includes:
```json
{
  "cost_data": {
    "tokens_in": 150,
    "tokens_out": 320,
    "estimated_cost_usd": 0.012,
    "session_total_tokens": 5280
  }
}
```

Tracked per:
- Session
- Child (daily/weekly totals)
- Parent account

## Monitoring

### Key Metrics
- API latency (p50, p95, p99)
- Error rates by endpoint
- WebSocket connection stability
- Claude API usage and costs
- Safety alert frequency
- Session engagement (turns, duration)

### Alerts
- High latency (>2s first token)
- Error rate spike (>5%)
- Safety violation
- Cost threshold exceeded

## Resources

- **Flutter Docs:** https://flutter.dev/docs
- **Claude API:** https://docs.anthropic.com
- **Claude Agent SDK:** https://github.com/anthropics/claude-agent-sdk-python
- **FastAPI:** https://fastapi.tiangolo.com
- **Clean Architecture:** https://blog.cleancoder.com

---

**Last Updated:** 2026-01-31  
**Version:** 1.0  
**Status:** Planning Phase Complete
