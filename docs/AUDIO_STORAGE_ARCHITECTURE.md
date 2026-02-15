# Audio Storage Architecture

## Overview

The voice recording system uses a **clean architecture** with an abstract `AudioStorageService` interface, allowing implementations for different backends (local, S3, cloud storage, etc.) without changing consumer code.

## Current Implementation

### Local Storage (Default)

**Location:** `app/lib/core/storage/local_audio_storage_service.dart`

Audio files are stored in the app's documents directory:
```
~/Documents/audio_cache/
├── {sessionId}/
│   ├── {messageId}_timestamp.wav (user voice)
│   ├── tts_{messageId}_timestamp.wav (AI response)
│   └── ...
└── {sessionId}/
    └── ...
```

**Features:**
- Session-based organization
- Automatic directory creation
- Timestamp-based naming for uniqueness
- File cleanup methods

---

## Migration to S3

To migrate audio storage to AWS S3, follow these steps:

### Step 1: Create S3 Implementation

```dart
// app/lib/core/storage/s3_audio_storage_service.dart

import 'dart:io';
import 'package:aws_s3/aws_s3.dart';
import 'audio_storage_service.dart';

class S3AudioStorageService implements AudioStorageService {
  final String bucketName;
  final String region;
  final String accessKey;
  final String secretKey;

  S3AudioStorageService({
    required this.bucketName,
    required this.region,
    required this.accessKey,
    required this.secretKey,
  });

  @override
  Future<String> saveAudio(
    File audioFile,
    String sessionId,
    String messageId,
  ) async {
    // Upload to S3
    final s3Path = 'audio/$sessionId/${audioFile.uri.pathSegments.last}';

    // Return S3 URL or path
    return 's3://$bucketName/$s3Path';
  }

  @override
  Future<File?> getAudio(String storagePath) async {
    // Download from S3 to temporary location
    // Return File handle
  }

  // ... implement other methods
}
```

### Step 2: Update Injection Container

```dart
// app/lib/injection_container.dart

// Change from:
sl.registerLazySingleton<AudioStorageService>(
  () => LocalAudioStorageService(),
);

// To:
sl.registerLazySingleton<AudioStorageService>(
  () => S3AudioStorageService(
    bucketName: settings.s3BucketName,
    region: settings.s3Region,
    accessKey: settings.awsAccessKey,
    secretKey: settings.awsSecretKey,
  ),
);
```

### Step 3: Add Environment Variables

```bash
# .env or config file
AWS_S3_BUCKET=idmo-audio
AWS_REGION=us-east-1
AWS_ACCESS_KEY=xxxxx
AWS_SECRET_KEY=xxxxx
```

**That's it!** No changes needed to `message_input.dart` or any consumer code.

---

## Usage in Code

```dart
// app/lib/features/conversation/presentation/widgets/message_input.dart

// Initialize (can be injected):
_audioStorage = LocalAudioStorageService(); // or S3AudioStorageService()

// Save audio:
final storagePath = await _audioStorage.saveAudio(
  recordingFile,
  sessionId,
  messageId,
);

// Retrieve audio:
final audioFile = await _audioStorage.getAudio(storagePath);

// List session audio:
final audioFiles = await _audioStorage.listSessionAudio(sessionId);

// Clean up:
await _audioStorage.clearSessionAudio(sessionId);
```

---

## Audio Storage Flow

### Recording → Storage → Playback

```
1. User taps microphone
   ↓
2. Audio recorded to temporary file
   ↓
3. Audio saved via AudioStorageService
   ↓
4. Voice turn sent to backend
   ↓
5. Backend returns transcript + TTS audio
   ↓
6. TTS audio saved via AudioStorageService
   ↓
7. Audio played to user
```

---

## File Organization

### Local Storage Structure
```
{appDocsDir}/audio_cache/
├── session_001/
│   ├── msg_001_1706827200000.wav (user voice)
│   ├── tts_msg_001_1706827200000.wav (AI response)
│   ├── msg_002_1706827260000.wav (user voice)
│   └── tts_msg_002_1706827260000.wav (AI response)
└── session_002/
    └── ...
```

### S3 Storage Structure (Proposed)
```
s3://idmo-audio/
├── audio/
│   ├── session_001/
│   │   ├── msg_001_1706827200000.wav
│   │   ├── tts_msg_001_1706827200000.wav
│   │   └── ...
│   └── session_002/
│       └── ...
```

---

## Recording Limits & Features

### Current Constraints
- **Max recording duration:** 60 seconds
- **Auto-stop:** Yes (enforced by timer)
- **Silence detection:** Basic (amplitude-based VAD available)
- **Audio format:** AAC-LC (16kHz, 64kbps)
- **Sample rate:** 16,000 Hz

### Enhancement Options

To add silence-based auto-stop:
```dart
// Use SilenceDetector from core/audio/silence_detector.dart
final silenceDetector = SilenceDetector(
  silenceDurationMs: 1500, // 1.5 seconds
  silenceThreshold: 0.01,
);

// In recording loop:
if (silenceDetector.detectSilence(audioBuffer)) {
  // Stop recording
}
```

---

## Database Integration

Currently, transcripts and metadata are stored to MongoDB via persistence service. To also persist audio paths:

```dart
// In backend persistence_service.py
await db.turns.update({
  "message_id": message_id
}, {
  "$set": {
    "audio_storage_path": storage_path,  // Add this
    "output": {
      "text_redacted": redacted,
      "text_hash": hash,
      "audio_url": storage_path,  // Add this
    }
  }
})
```

---

## Security Considerations

### Local Storage
- ✅ Private app directory (sandboxed)
- ✅ File-level encryption (optional via flutter_secure_storage)
- ⚠️ No cloud backup

### S3 Storage
- ⚠️ Set bucket policies (private, no public access)
- ✅ Enable S3 encryption at rest
- ✅ Enable versioning for audit trail
- ✅ Use IAM roles (not root credentials)
- ✅ Enable CloudTrail logging

**Example S3 Bucket Policy:**
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "DenyPublicAccess",
      "Effect": "Deny",
      "Principal": "*",
      "Action": "s3:*",
      "Resource": [
        "arn:aws:s3:::idmo-audio/*",
        "arn:aws:s3:::idmo-audio"
      ],
      "Condition": {
        "Bool": {
          "aws:SecureTransport": "false"
        }
      }
    }
  ]
}
```

---

## Testing

### Unit Tests
```dart
// test/core/storage/local_audio_storage_service_test.dart

test('saves audio file to session directory', () async {
  final service = LocalAudioStorageService();
  final file = File('test_audio.wav');

  final path = await service.saveAudio(file, 'session_1', 'msg_1');

  expect(await File(path).exists(), true);
});

test('lists session audio', () async {
  final service = LocalAudioStorageService();

  final paths = await service.listSessionAudio('session_1');

  expect(paths.length, greaterThan(0));
});
```

---

## Cost Estimation (S3)

**Assumptions:**
- Average voice file: 200KB
- Average TTS response: 50KB (total 250KB per turn)
- 100 students, 10 turns/day = 1,000 turns/day = 250MB/day

**Monthly Costs (at ~10GB/month):**
- Storage: $0.23 (S3 Standard)
- Transfer: $0 (within AWS region)
- Requests: $0.05 (PUT/GET at $0.005/1000)
- **Total: ~$0.30/month** (negligible)

---

## Next Steps

1. **Implement S3Service** when cloud infrastructure is ready
2. **Add pre-signed URLs** for secure audio playback
3. **Implement audio cleanup policies** (7-day retention, etc.)
4. **Add playback analytics** (who listened, when, duration)
5. **Consider compression** (reduce file size)
6. **Add encryption** at rest and in transit

---

## Files Reference

| File | Purpose |
|------|---------|
| `core/storage/audio_storage_service.dart` | Interface definition |
| `core/storage/local_audio_storage_service.dart` | Local implementation |
| `core/audio/silence_detector.dart` | VAD utilities (optional) |
| `features/conversation/presentation/widgets/message_input.dart` | Consumer code |

All implementations of `AudioStorageService` work drop-in with these files.
