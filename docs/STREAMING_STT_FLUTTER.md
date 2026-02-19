# Streaming STT Integration Guide (Flutter)

This guide explains how to integrate ElevenLabs streaming STT in the Flutter app using the hybrid approach.

## Overview

The app automatically uses streaming STT when:
- Backend `STT_PROVIDER=elevenlabs`
- Backend `ELEVENLABS_ENABLE_STREAMING_STT=true`

Otherwise, it falls back to batch mode (current implementation).

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         Flutter App                          │
├─────────────────────────────────────────────────────────────┤
│  1. Check voice config: GET /api/v1/voice/config            │
│     Response: {                                              │
│       "stt_provider": "elevenlabs",                         │
│       "streaming_stt_enabled": true                         │
│     }                                                        │
│                                                              │
│  IF streaming_stt_enabled:                                  │
│    ┌──────────────────────────────────────────┐            │
│    │        STREAMING MODE                     │            │
│    ├──────────────────────────────────────────┤            │
│    │ 2. Get token: GET /voice/streaming-stt-token         │
│    │    Response: {token, expires_in, model}  │            │
│    │                                           │            │
│    │ 3. Connect to ElevenLabs WebSocket       │            │
│    │    wss://api.elevenlabs.io/v1/...       │            │
│    │    Auth: Bearer {token}                  │            │
│    │                                           │            │
│    │ 4. Stream audio chunks                    │            │
│    │    ─→ PCM_16000, base64 encoded          │            │
│    │    ←─ Partial transcripts (live)         │            │
│    │    ←─ Committed transcript (final)       │            │
│    │                                           │            │
│    │ 5. Send transcript to backend            │            │
│    │    POST /voice/turn                       │            │
│    │    {transcript: "...", session_id: ...}  │            │
│    └──────────────────────────────────────────┘            │
│                                                              │
│  ELSE (batch mode):                                         │
│    ┌──────────────────────────────────────────┐            │
│    │         BATCH MODE (current)              │            │
│    ├──────────────────────────────────────────┤            │
│    │ 2. Record audio file                     │            │
│    │ 3. Upload to POST /voice/turn            │            │
│    │    {audio: file, session_id: ...}        │            │
│    └──────────────────────────────────────────┘            │
│                                                              │
│  6. Receive response                                        │
│     {response_text, audio_base64, ...}                     │
│  7. Play TTS audio                                          │
└─────────────────────────────────────────────────────────────┘
```

## Implementation Steps

### Step 1: Add Dependencies

Add to `pubspec.yaml`:

```yaml
dependencies:
  web_socket_channel: ^2.4.0
```

### Step 2: Create Streaming STT Service

Create `lib/core/audio/streaming_stt_service.dart`:

```dart
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:web_socket_channel/web_socket_channel.dart';

class StreamingSTTService {
  WebSocketChannel? _channel;
  final _transcriptController = StreamController<TranscriptEvent>.broadcast();

  Stream<TranscriptEvent> get transcriptStream => _transcriptController.stream;

  /// Initialize WebSocket connection with token
  Future<void> connect(String token) async {
    try {
      _channel = WebSocketChannel.connect(
        Uri.parse('wss://api.elevenlabs.io/v1/speech-to-text/stream'),
      );

      // Send initial config
      _channel!.sink.add(jsonEncode({
        'token': token,
        'model_id': 'scribe_v2_realtime',
        'include_timestamps': false,
      }));

      // Listen for transcript events
      _channel!.stream.listen(
        (message) => _handleMessage(message),
        onError: (error) => _transcriptController.addError(error),
        onDone: () => _transcriptController.close(),
      );
    } catch (e) {
      throw Exception('Failed to connect to streaming STT: $e');
    }
  }

  /// Stream audio chunk (PCM_16000, base64 encoded)
  void sendAudioChunk(Uint8List audioData) {
    if (_channel == null) return;

    final base64Audio = base64Encode(audioData);
    _channel!.sink.add(jsonEncode({
      'audio_base64': base64Audio,
    }));
  }

  /// Signal end of audio stream
  void commit() {
    if (_channel == null) return;

    _channel!.sink.add(jsonEncode({
      'commit': true,
    }));
  }

  /// Close connection
  void dispose() {
    _channel?.sink.close();
    _transcriptController.close();
  }

  void _handleMessage(dynamic message) {
    try {
      final data = jsonDecode(message);
      final type = data['type'] as String?;

      switch (type) {
        case 'PARTIAL_TRANSCRIPT':
          _transcriptController.add(TranscriptEvent(
            text: data['text'] ?? '',
            isPartial: true,
          ));
          break;

        case 'COMMITTED_TRANSCRIPT':
          _transcriptController.add(TranscriptEvent(
            text: data['text'] ?? '',
            isPartial: false,
          ));
          break;

        case 'ERROR':
          _transcriptController.addError(
            Exception(data['message'] ?? 'Unknown error'),
          );
          break;
      }
    } catch (e) {
      _transcriptController.addError(e);
    }
  }
}

class TranscriptEvent {
  final String text;
  final bool isPartial;

  TranscriptEvent({
    required this.text,
    required this.isPartial,
  });
}
```

### Step 3: Create Voice Config Repository

Create `lib/features/conversation/data/repositories/voice_config_repository.dart`:

```dart
import 'package:http/http.dart' as http;
import 'dart:convert';

class VoiceConfig {
  final String sttProvider;
  final String ttsProvider;
  final bool streamingSttEnabled;
  final String? sttModel;

  VoiceConfig({
    required this.sttProvider,
    required this.ttsProvider,
    required this.streamingSttEnabled,
    this.sttModel,
  });

  factory VoiceConfig.fromJson(Map<String, dynamic> json) {
    return VoiceConfig(
      sttProvider: json['stt_provider'] as String,
      ttsProvider: json['tts_provider'] as String,
      streamingSttEnabled: json['streaming_stt_enabled'] as bool,
      sttModel: json['stt_model'] as String?,
    );
  }
}

class VoiceConfigRepository {
  final String baseUrl;
  final String authToken;

  VoiceConfigRepository({
    required this.baseUrl,
    required this.authToken,
  });

  Future<VoiceConfig> getVoiceConfig() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/v1/voice/config'),
      headers: {
        'Authorization': 'Bearer $authToken',
      },
    );

    if (response.statusCode == 200) {
      return VoiceConfig.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load voice config');
    }
  }

  Future<String> getStreamingToken() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/v1/voice/streaming-stt-token'),
      headers: {
        'Authorization': 'Bearer $authToken',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['token'] as String;
    } else {
      throw Exception('Failed to get streaming token');
    }
  }
}
```

### Step 4: Update Message Input Widget

Modify `lib/features/conversation/presentation/widgets/message_input.dart`:

```dart
// Add new state variables
VoiceConfig? _voiceConfig;
StreamingSTTService? _streamingSTT;
String _liveTranscript = '';

@override
void initState() {
  super.initState();
  _loadVoiceConfig();
}

Future<void> _loadVoiceConfig() async {
  try {
    final repo = VoiceConfigRepository(
      baseUrl: 'YOUR_API_URL',
      authToken: 'YOUR_AUTH_TOKEN',
    );
    _voiceConfig = await repo.getVoiceConfig();
    setState(() {});
  } catch (e) {
    AppLogger.e('Failed to load voice config', e);
  }
}

Future<void> _startRecording(BuildContext context, ConversationState state) async {
  // ... existing permission check ...

  // Check if streaming is enabled
  if (_voiceConfig?.streamingSttEnabled == true) {
    await _startStreamingRecording(context, state);
  } else {
    await _startBatchRecording(context, state);
  }
}

// NEW: Streaming recording
Future<void> _startStreamingRecording(BuildContext context, ConversationState state) async {
  try {
    // Get streaming token
    final repo = VoiceConfigRepository(
      baseUrl: 'YOUR_API_URL',
      authToken: 'YOUR_AUTH_TOKEN',
    );
    final token = await repo.getStreamingToken();

    // Initialize streaming service
    _streamingSTT = StreamingSTTService();
    await _streamingSTT!.connect(token);

    // Listen for transcripts
    _streamingSTT!.transcriptStream.listen(
      (event) {
        setState(() {
          _liveTranscript = event.text;
        });

        if (!event.isPartial) {
          // Final transcript received
          _sendTranscriptToBackend(context, event.text);
        }
      },
      onError: (error) {
        AppLogger.e('Streaming STT error', error);
        // Fallback to batch mode
        _startBatchRecording(context, state);
      },
    );

    // Start recording and streaming
    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: 16000,
        numChannels: 1,
      ),
      path: _currentRecordingPath,
    );

    setState(() => _isRecording = true);
    _startRecordingTimer();

    // Stream audio chunks
    _amplitudeSubscription = _recorder
        .onAmplitudeChanged(const Duration(milliseconds: 200))
        .listen((amp) async {
      // Read audio chunk and send to streaming service
      // TODO: Implement audio chunking and base64 encoding
    });

  } catch (e) {
    AppLogger.e('Failed to start streaming recording', e);
    // Fallback to batch mode
    await _startBatchRecording(context, state);
  }
}

// EXISTING: Batch recording (current implementation)
Future<void> _startBatchRecording(BuildContext context, ConversationState state) async {
  // ... existing batch recording code ...
}

// NEW: Send transcript to backend
Future<void> _sendTranscriptToBackend(BuildContext context, String transcript) async {
  try {
    final state = context.read<ConversationBloc>().state;
    final sessionId = state.sessionId;
    final childId = state.childId;

    if (sessionId == null || childId == null) return;

    final response = await http.post(
      Uri.parse('YOUR_API_URL/api/v1/voice/turn'),
      headers: {
        'Authorization': 'Bearer YOUR_AUTH_TOKEN',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {
        'session_id': sessionId,
        'child_id': childId,
        'transcript': transcript,
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      // Handle response (same as batch mode)
      _handleVoiceResponse(context, data);
    }
  } catch (e) {
    AppLogger.e('Failed to send transcript', e);
  }
}

// Update UI to show live transcript
Widget _buildRecordingIndicator() {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      children: [
        Row(
          children: [
            Icon(Icons.mic, color: Colors.red),
            const SizedBox(width: 8),
            Text('Recording...'),
            const Spacer(),
            Text(_formatDuration(_recordingElapsedMs)),
          ],
        ),
        if (_liveTranscript.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _liveTranscript,
              style: TextStyle(
                color: Colors.blue.shade900,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ],
    ),
  );
}
```

## Testing

### 1. Test Config Endpoint

```bash
curl -H "Authorization: Bearer YOUR_TOKEN" \
  http://localhost:8000/api/v1/voice/config

# Expected response:
{
  "stt_provider": "elevenlabs",
  "tts_provider": "elevenlabs",
  "streaming_stt_enabled": true,
  "stt_model": "scribe_v2_realtime"
}
```

### 2. Test Streaming Token

```bash
curl -H "Authorization: Bearer YOUR_TOKEN" \
  http://localhost:8000/api/v1/voice/streaming-stt-token

# Expected response:
{
  "token": "eyJ...",
  "expires_in": 900,
  "model": "scribe_v2_realtime"
}
```

### 3. Test Voice Turn with Transcript

```bash
curl -X POST http://localhost:8000/api/v1/voice/turn \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -F "session_id=SESSION_ID" \
  -F "child_id=CHILD_ID" \
  -F "transcript=Hello I want to learn about fractions"

# Expected response:
{
  "message_id": "...",
  "transcript": "Hello I want to learn about fractions",
  "response_text": "Let me help you...",
  "audio_base64": "...",
  "audio_format": "wav",
  "sample_rate": 24000
}
```

## Configuration

### Enable Streaming (Backend)

```bash
# .env
ELEVENLABS_API_KEY=your-key-here
STT_PROVIDER=elevenlabs
ELEVENLABS_ENABLE_STREAMING_STT=true
```

### Disable Streaming (Fallback to Batch)

```bash
# .env
ELEVENLABS_ENABLE_STREAMING_STT=false
# OR
STT_PROVIDER=gemini
```

## Error Handling

The Flutter app should handle these scenarios:

1. **Token fetch fails** → Fallback to batch mode
2. **WebSocket connection fails** → Fallback to batch mode
3. **Streaming interrupted** → Fallback to batch mode
4. **Backend not configured for streaming** → Use batch mode
5. **Empty transcript** → Show error, allow retry

## Future Enhancements

1. **Token refresh**: Tokens expire after 15 minutes
2. **Reconnection logic**: Handle network drops
3. **Partial transcript UI**: Show words appearing live
4. **Audio visualization**: Show waveform while recording
5. **Streaming TTS**: Stream audio response from backend

## API Reference

### GET /api/v1/voice/config

Returns voice configuration.

**Response:**
```json
{
  "stt_provider": "elevenlabs",
  "tts_provider": "elevenlabs",
  "streaming_stt_enabled": true,
  "stt_model": "scribe_v2_realtime"
}
```

### GET /api/v1/voice/streaming-stt-token

Returns single-use token for streaming STT.

**Response:**
```json
{
  "token": "eyJ...",
  "expires_in": 900,
  "model": "scribe_v2_realtime"
}
```

### POST /api/v1/voice/turn

Accepts either audio file OR transcript.

**Request (Batch Mode):**
```
Content-Type: multipart/form-data

audio: <file>
session_id: "..."
child_id: "..."
```

**Request (Streaming Mode):**
```
Content-Type: application/x-www-form-urlencoded

transcript: "Hello I want to learn"
session_id: "..."
child_id: "..."
```

**Response:**
```json
{
  "message_id": "...",
  "transcript": "...",
  "response_text": "...",
  "audio_base64": "...",
  "audio_format": "wav",
  "sample_rate": 24000,
  "tts_error": null
}
```
