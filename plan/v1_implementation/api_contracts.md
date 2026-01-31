# API Contracts: Flutter ↔ Python Backend

**Version:** 1.0  
**Protocol:** REST + WebSocket  
**Format:** JSON  
**Authentication:** API Key (future: OAuth2)

## Base URLs
- **Development:** `http://localhost:8000`
- **Production:** `https://api.idmo-app.com`
- **WebSocket:** `ws://localhost:8000/ws` (dev), `wss://api.idmo-app.com/ws` (prod)

---

## REST API Endpoints

### Health Check

#### `GET /health`
Check backend service health

**Response:**
```json
{
  "status": "healthy",
  "version": "1.0.0",
  "timestamp": "2026-01-31T12:00:00Z"
}
```

---

### Child Profile Management

#### `GET /api/v1/profile/{child_id}`
Retrieve child profile with full context

**Response:**
```json
{
  "child_id": "child_123",
  "nickname": "Alex",
  "age_years": 8,
  "interest_graph": {
    "core_obsessions": ["space", "dinosaurs", "robots"],
    "current_hooks": ["black holes", "T-Rex teeth"],
    "entry_points": ["storytelling", "mysteries"],
    "module_affinities": {
      "mystery_box_01": 8,
      "alien_lab_02": 6
    }
  },
  "skill_ledger": {
    "active_skills": [
      {
        "skill": {
          "id": "causal_reasoning_01",
          "name": "Causal Reasoning",
          "description": "Understanding cause and effect",
          "category": "causal_reasoning"
        },
        "proficiency_level": "production",
        "activated_at": "2026-01-20T10:00:00Z",
        "recent_attempts": [
          {
            "id": "attempt_456",
            "skill_id": "causal_reasoning_01",
            "session_id": "sess_789",
            "prompt_used": "What would happen if...",
            "child_response": "Then everything would...",
            "assessment": {
              "label": "independent_success",
              "score": 2,
              "confidence": 0.85,
              "evidence_snippet": "demonstrated clear reasoning"
            },
            "attempted_at": "2026-01-30T14:30:00Z"
          }
        ],
        "success_rate": 0.6
      }
    ]
  },
  "relationship_history": {
    "ai_nickname": "Buddy",
    "child_nickname": "Alex",
    "shared_memories": [
      {
        "id": "mem_001",
        "summary": "Talked about black holes being like vacuum cleaners",
        "created_at": "2026-01-29T15:00:00Z",
        "expires_at": "2026-02-05T15:00:00Z"
      }
    ],
    "energy_preference": "afternoon"
  },
  "memory_settings": {
    "memory_opt_in": true,
    "retention_days": 7,
    "raw_transcript_opt_in": false,
    "last_cleared_at": "2026-01-25T00:00:00Z"
  },
  "created_at": "2026-01-15T10:00:00Z",
  "last_active_at": "2026-01-30T14:35:00Z"
}
```

#### `PATCH /api/v1/profile/{child_id}/interests`
Update interest graph

**Request:**
```json
{
  "interests": ["space", "black holes", "gravity"]
}
```

**Response:**
```json
{
  "success": true,
  "child_id": "child_123",
  "updated_interests": ["space", "black holes", "gravity"]
}
```

#### `POST /api/v1/profile/{child_id}/memory/clear`
Clear all memory for a child (parent-initiated)

**Response:**
```json
{
  "success": true,
  "message": "All memories cleared",
  "cleared_at": "2026-01-31T12:00:00Z"
}
```

---

### Conversation Management

#### `POST /api/v1/conversation/session`
Create a new conversation session

**Request:**
```json
{
  "child_id": "child_123"
}
```

**Response:**
```json
{
  "session_id": "sess_abc123",
  "child_id": "child_123",
  "started_at": "2026-01-31T12:00:00Z",
  "websocket_url": "ws://localhost:8000/ws/conversation/sess_abc123"
}
```

#### `GET /api/v1/conversation/session/{session_id}`
Retrieve session details

**Response:**
```json
{
  "session_id": "sess_abc123",
  "child_id": "child_123",
  "messages": [
    {
      "id": "msg_001",
      "role": "user",
      "content": "Tell me about black holes!",
      "timestamp": "2026-01-31T12:01:00Z"
    },
    {
      "id": "msg_002",
      "role": "assistant",
      "content": "Black holes are like super powerful vacuum cleaners in space!",
      "metadata": {
        "skill_attempted": null,
        "energy_level": 7,
        "should_assess": false,
        "safety_flags": [],
        "module_id": null,
        "mode": "conversation",
        "confidence": 0.9
      },
      "timestamp": "2026-01-31T12:01:02Z"
    }
  ],
  "metadata": {
    "current_module_id": null,
    "topics_discussed": ["black holes", "space"],
    "engagement_signals": {
      "short_reply_count": 0,
      "long_pause_count": 0
    },
    "cost_tokens_in": 150,
    "cost_tokens_out": 320,
    "safety_alerts": []
  },
  "started_at": "2026-01-31T12:00:00Z",
  "ended_at": null
}
```

#### `POST /api/v1/conversation/session/{session_id}/end`
End a conversation session

**Response:**
```json
{
  "success": true,
  "session_id": "sess_abc123",
  "ended_at": "2026-01-31T12:15:00Z",
  "summary": {
    "total_turns": 12,
    "skills_attempted": ["causal_reasoning_01"],
    "topics_discussed": ["black holes", "space", "gravity"],
    "total_cost_tokens": 5280
  }
}
```

---

### Skills Management

#### `GET /api/v1/skills`
List all available microskills

**Response:**
```json
{
  "skills": [
    {
      "id": "causal_reasoning_01",
      "name": "Causal Reasoning",
      "description": "Understanding cause and effect relationships",
      "category": "causal_reasoning",
      "prompt_templates": [
        "What would happen if...?",
        "Why do you think that happens?",
        "What causes...?"
      ],
      "recommended_age_min": 6,
      "recommended_age_max": 10
    }
  ],
  "total": 15
}
```

#### `GET /api/v1/skills/{skill_id}`
Get specific skill details

**Response:**
```json
{
  "id": "causal_reasoning_01",
  "name": "Causal Reasoning",
  "description": "Understanding cause and effect relationships",
  "category": "causal_reasoning",
  "prompt_templates": [
    "What would happen if...?",
    "Why do you think that happens?"
  ],
  "recommended_age_min": 6,
  "recommended_age_max": 10,
  "example_scenarios": [
    {
      "prompt": "What would happen if all the trees disappeared?",
      "good_response": "Animals would have nowhere to live and we wouldn't have oxygen",
      "skill_level": "independent_success"
    }
  ]
}
```

---

### Modules Management

#### `GET /api/v1/modules`
List all prepared conversation modules

**Response:**
```json
{
  "modules": [
    {
      "id": "mystery_box_01",
      "name": "The Mystery Box",
      "type": "mystery",
      "description": "A mysterious box appears with strange sounds",
      "entry_text": "Hey, I found something mysterious...",
      "skill_hooks": ["causal_reasoning_01", "prediction_02"],
      "interest_tags": ["mystery", "science", "exploration"],
      "recommended_age_min": 6,
      "recommended_age_max": 10
    }
  ],
  "total": 8
}
```

---

## WebSocket Protocol

### Connection

#### `WS /ws/conversation/{session_id}`
Establish WebSocket connection for real-time streaming

**Query Parameters:**
- `token`: Authentication token (future)

**Connection Handshake:**
```json
{
  "type": "connection_established",
  "session_id": "sess_abc123",
  "timestamp": "2026-01-31T12:00:00Z"
}
```

---

### Message Flow

#### Client → Server: Send Message

```json
{
  "type": "user_message",
  "session_id": "sess_abc123",
  "child_id": "child_123",
  "message": "Why do black holes suck everything in?",
  "child_context": {
    "active_skills": ["causal_reasoning_01"],
    "current_interests": ["space", "black holes"],
    "time_of_day": "afternoon",
    "energy_level": 7
  },
  "timestamp": "2026-01-31T12:01:00Z"
}
```

#### Server → Client: Streaming Response

**Chunk 1 (Content Delta):**
```json
{
  "type": "content_delta",
  "session_id": "sess_abc123",
  "message_id": "msg_002",
  "text": "Great question! ",
  "accumulated": "Great question! "
}
```

**Chunk 2 (Content Delta):**
```json
{
  "type": "content_delta",
  "session_id": "sess_abc123",
  "message_id": "msg_002",
  "text": "Black holes have super",
  "accumulated": "Great question! Black holes have super"
}
```

**Chunk 3 (Content Delta):**
```json
{
  "type": "content_delta",
  "session_id": "sess_abc123",
  "message_id": "msg_002",
  "text": " strong gravity that pulls everything nearby.",
  "accumulated": "Great question! Black holes have super strong gravity that pulls everything nearby."
}
```

**Final Chunk (Complete):**
```json
{
  "type": "complete",
  "session_id": "sess_abc123",
  "message_id": "msg_002",
  "final_text": "Great question! Black holes have super strong gravity that pulls everything nearby. What do you think would happen if you got too close to one?",
  "structured_data": {
    "skill_attempted": "causal_reasoning_01",
    "energy_level": 8,
    "should_assess": true,
    "safety_flags": [],
    "module_id": null,
    "mode": "skill_injection",
    "confidence": 0.88
  },
  "cost_data": {
    "tokens_in": 85,
    "tokens_out": 47
  },
  "timestamp": "2026-01-31T12:01:02Z"
}
```

#### Server → Client: Error

```json
{
  "type": "error",
  "session_id": "sess_abc123",
  "error_code": "SAFETY_VIOLATION",
  "message": "Content flagged for safety review",
  "details": {
    "concern_type": "personal_info",
    "action": "redirected"
  },
  "timestamp": "2026-01-31T12:01:02Z"
}
```

---

### Assessment Events (Async)

#### Server → Client: Assessment Complete

```json
{
  "type": "assessment_complete",
  "session_id": "sess_abc123",
  "message_id": "msg_002",
  "assessment": {
    "label": "independent_success",
    "score": 2,
    "confidence": 0.85,
    "evidence_snippet": "explained gravity concept clearly",
    "should_update_ledger": true
  },
  "skill_id": "causal_reasoning_01",
  "timestamp": "2026-01-31T12:01:05Z"
}
```

---

### Safety Events

#### Server → Client: Safety Alert

```json
{
  "type": "safety_alert",
  "session_id": "sess_abc123",
  "concern_type": "personal_info",
  "severity": "medium",
  "message": "Child attempted to share personal information",
  "action_taken": "redirected_conversation",
  "parent_notified": true,
  "timestamp": "2026-01-31T12:01:02Z"
}
```

---

## Error Codes

| Code | Description | HTTP Status |
|------|-------------|-------------|
| `VALIDATION_ERROR` | Request validation failed | 400 |
| `UNAUTHORIZED` | Missing or invalid API key | 401 |
| `NOT_FOUND` | Resource not found | 404 |
| `RATE_LIMIT_EXCEEDED` | Too many requests | 429 |
| `INTERNAL_ERROR` | Server error | 500 |
| `SAFETY_VIOLATION` | Content safety check failed | 200 (handled gracefully) |
| `SESSION_EXPIRED` | Session no longer active | 410 |
| `WEBSOCKET_CLOSED` | WebSocket connection closed | N/A |

---

## Rate Limits

- **REST API:** 100 requests/minute per child_id
- **WebSocket:** 10 messages/minute per session
- **Session Creation:** 5 new sessions/hour per child_id

---

## Cost Tracking

Every API response includes cost data:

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

---

## Authentication (Future)

**Current:** None (development only)

**Planned:** Bearer token authentication

```
Authorization: Bearer <api_key>
```

---

## Versioning

API version is specified in URL path: `/api/v1/`

Breaking changes will increment major version: `/api/v2/`

---

## Example Full Flow

1. **Create Session**
   ```
   POST /api/v1/conversation/session
   { "child_id": "child_123" }
   ```

2. **Connect WebSocket**
   ```
   WS /ws/conversation/sess_abc123
   ```

3. **Send Message**
   ```json
   {
     "type": "user_message",
     "message": "Why do black holes exist?"
   }
   ```

4. **Receive Streaming Response**
   - Multiple `content_delta` chunks
   - Final `complete` message with metadata

5. **Receive Assessment (Async)**
   ```json
   {
     "type": "assessment_complete",
     "assessment": { ... }
   }
   ```

6. **End Session**
   ```
   POST /api/v1/conversation/session/sess_abc123/end
   ```

---

## Flutter Integration Example

```dart
// lib/features/conversation/data/datasources/conversation_remote_datasource.dart
import 'package:web_socket_channel/web_socket_channel.dart';
import 'dart:convert';

class ConversationRemoteDataSource {
  final String baseUrl;
  WebSocketChannel? _channel;
  
  Future<void> connectWebSocket(String sessionId) async {
    final wsUrl = '$baseUrl/ws/conversation/$sessionId';
    _channel = WebSocketChannel.connect(Uri.parse(wsUrl));
    
    _channel!.stream.listen((message) {
      final data = json.decode(message);
      _handleMessage(data);
    });
  }
  
  void sendMessage(String sessionId, String message, Map<String, dynamic> context) {
    _channel!.sink.add(json.encode({
      'type': 'user_message',
      'session_id': sessionId,
      'message': message,
      'child_context': context,
      'timestamp': DateTime.now().toIso8601String(),
    }));
  }
  
  void _handleMessage(Map<String, dynamic> data) {
    switch (data['type']) {
      case 'content_delta':
        // Handle streaming chunk
        break;
      case 'complete':
        // Handle final message
        break;
      case 'error':
        // Handle error
        break;
      case 'assessment_complete':
        // Handle async assessment
        break;
    }
  }
}
```

This completes the API contract specification. All endpoints follow REST principles with JSON payloads, and real-time streaming uses WebSocket with structured message types.
