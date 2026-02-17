# Play Mode Integration Testing Guide

## Overview

The play mode is the core learning experience where children interact with AI characters through voice or text. This guide outlines the complete flow and how to test it.

## Architecture

```
Flutter App (Child Interface)
    ↓
Voice/Text Input
    ↓
Backend API (/api/v1/voice/turn OR /api/v1/conversation/message)
    ↓
STT (if voice) → Transcription
    ↓
Orchestration Service → Claude API
    ↓
Response Processing
    ↓
TTS (if voice) → Audio Generation
    ↓
Database Persistence (turns, assessments, skills)
    ↓
Response to Flutter
    ↓
UI Update + Audio Playback
```

## Backend Endpoints

### 1. Session Creation
```bash
POST /api/v1/conversation/session/create?child_id={id}&character_id={id}
Headers: Authorization: Bearer {token}

Response:
{
  "session_id": "uuid",
  "child_id": "...",
  "created_at": "..."
}
```

### 2. Text Message (Non-Voice)
```bash
POST /api/v1/conversation/message
Headers: Authorization: Bearer {token}
Body:
{
  "child_id": "...",
  "session_id": "...",
  "message": "Tell me about space!"
}

Response (AgentResponse):
{
  "response_text": "...",
  "mode": "exploratory",
  "energy_level": 85,
  "should_assess": true,
  "skill_attempted": {...},
  "safety_flags": {...}
}
```

### 3. Voice Message
```bash
POST /api/v1/voice/turn
Headers: Authorization: Bearer {token}
Form Data:
  - child_id: "..."
  - session_id: "..."
  - audio: File (WAV/MP3)

Response:
{
  "message_id": "uuid",
  "transcript": "transcribed text",
  "response_text": "agent response",
  "audio_base64": "base64 encoded wav",
  "sample_rate": 24000
}
```

## Data Persistence

All interactions are recorded in MongoDB:

### 1. Turns Collection
```javascript
{
  session_id, child_id, message_id,
  user_text, response_text,
  mode, energy_level,
  timestamp, duration_ms
}
```

### 2. Assessments Collection
```javascript
{
  child_id, session_id, message_id,
  skill_attempted: {
    skill_id, confidence, context
  },
  created_at
}
```

### 3. Sessions Collection
```javascript
{
  session_id, child_id, character_id,
  turn_count, total_duration_ms,
  created_at, last_turn_at
}
```

## Testing Checklist

### Backend API Tests

- [ ] **Authentication**: Login works with test credentials
- [ ] **Session Creation**: Can create session with child_id + character_id
- [ ] **Text Message**: Can send text and get response
- [ ] **Voice Upload**: Can upload audio file
- [ ] **STT**: Audio is transcribed correctly
- [ ] **Claude Integration**: Response is generated
- [ ] **TTS**: Audio response is generated
- [ ] **Data Persistence**: All data saved to database

### Flutter App Tests

- [ ] **Login**: Can login with `shivam@idmo.dev` / `Shivam123@password`
- [ ] **Character Selection**: Play button navigates to character selection
- [ ] **Character Selection UI**: Shows available characters
- [ ] **Session Start**: Clicking character starts session
- [ ] **Voice Recording**: Can record audio
- [ ] **Silence Detection**: Auto-stops on silence
- [ ] **Upload**: Audio uploads to backend
- [ ] **Response Display**: Shows transcript + response text
- [ ] **Audio Playback**: Plays TTS audio response
- [ ] **Text Mode**: Can switch to text input
- [ ] **Text Send**: Can type and send text message
- [ ] **Conversation Flow**: Multiple back-and-forth messages work
- [ ] **Session Continuity**: Can resume session

## Known Issues & Fixes Needed

### Issue 1: Backend Internal Error
**Symptom**: `/api/v1/conversation/message` returns 500 error
**Likely Cause**:
- Claude API key not configured
- Orchestration service not initialized
- Database connection issue

**Fix**: Check backend logs for specific error

### Issue 2: Flutter Conversation BLoC
**Status**: Need to verify ConversationBloc is properly registered in DI
**Location**: `lib/injection_container.dart`

### Issue 3: Audio Permissions
**Mobile**: Need microphone permissions
**Flutter**: Need to test on real device/simulator

## Manual Testing Steps

### 1. Backend Only (Using curl)

```bash
# Run the test script
./test_play_mode.sh

# This tests:
# ✅ Authentication
# ✅ Session creation
# ⚠️  Text message (currently failing with 500 error)
```

### 2. Flutter App Testing

```bash
# Start the app
cd app
flutter run

# Manual steps:
# 1. Login (shivam@idmo.dev / Shivam123@password)
# 2. Click Play button (bottom nav)
# 3. Select a character (Dexter, Luna, or Sparky)
# 4. Try voice recording
# 5. Try text input
# 6. Verify responses
```

### 3. Voice Testing (Advanced)

```bash
# Record a test audio file
# Upload it directly to the API
curl -X POST http://localhost:8000/api/v1/voice/turn \
  -H "Authorization: Bearer {token}" \
  -F "child_id=demo_child_001" \
  -F "session_id={session_id}" \
  -F "audio=@test_audio.wav"

# Verify response includes audio_base64
# Decode and play the audio
```

## Debugging

### Check Backend Logs
```bash
# In backend terminal, look for:
# - "Received non-streaming message request"
# - "STT Transcription failed"
# - "TTS Synthesis failed"
# - Any Python exceptions
```

### Check Database
```bash
# Connect to MongoDB and verify data is being saved
mongosh idmo_v2

# Check collections:
db.turns.find({}).limit(1)
db.sessions.find({}).limit(1)
db.assessments.find({}).limit(1)
```

### Check Flutter Logs
```bash
# In Flutter terminal:
# - Look for API errors (401, 404, 500)
# - Check if audio recording starts/stops
# - Verify WebSocket connection (if using WS mode)
```

## Next Steps

1. **Fix backend internal error** - Check Claude API configuration
2. **Test voice upload** - Record test audio and upload
3. **Verify Flutter integration** - Test full flow in app
4. **Load testing** - Test with multiple concurrent sessions
5. **Error handling** - Test offline, no mic, etc.

## Production Considerations

- [ ] Error handling for failed API calls
- [ ] Retry logic for transcription/TTS failures
- [ ] Audio quality validation before upload
- [ ] Session timeout handling
- [ ] Graceful degradation (text-only if voice fails)
- [ ] Rate limiting
- [ ] Cost monitoring (Claude API, TTS/STT costs)
- [ ] Data privacy (audio storage, PII redaction)
