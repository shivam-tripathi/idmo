# Voice Recording System - Manual Testing Guide

## Overview
This guide verifies the voice recording system implementation meets all requirements:
- ✅ 60-second recording limit with visual feedback
- ✅ Audio persisted to local storage
- ✅ Architecture extensible for S3 migration

## Test Environment Setup

### Prerequisites
- Flutter app running on emulator or device
- Microphone permissions granted
- Admin dashboard with at least one character created
- Network connectivity to backend API

### Testing Checklist

## Test 1: Basic Recording Flow

**Steps:**
1. Launch app and navigate to ChatPage
2. Select a character (e.g., Sparky)
3. Tap microphone icon to start recording

**Expected Results:**
- [ ] Recording indicator appears (red bar with "Recording...")
- [ ] Timer displays "00:00" and starts counting up
- [ ] Microphone button changes to stop icon (red stop circle)
- [ ] Text input field becomes disabled (grayed out)
- [ ] Logs show: `MessageInput: Started recording to {temp_path}`

**Actual Results:**
_[To be filled during testing]_

---

## Test 2: 60-Second Limit & Auto-Stop

**Steps:**
1. Start recording as in Test 1
2. Wait without speaking for ~60 seconds
3. Observe behavior at 60-second mark

**Expected Results:**
- [ ] Timer counts up to "01:00"
- [ ] Recording automatically stops at exactly 60 seconds
- [ ] No manual stop button press required
- [ ] Logs show: `MessageInput: Recording limit reached, stopping...`
- [ ] Recording indicator disappears
- [ ] Microphone button returns to normal (blue, not red)
- [ ] Voice message is sent to backend

**Actual Results:**
_[To be filled during testing]_

---

## Test 3: Manual Stop Before 60 Seconds

**Steps:**
1. Start recording
2. Speak for ~15 seconds
3. Tap stop icon to manually stop
4. Observe behavior

**Expected Results:**
- [ ] Recording stops immediately when stop button tapped
- [ ] Timer freezes at elapsed time (e.g., "00:15")
- [ ] Recording indicator disappears
- [ ] Recording sent to backend
- [ ] Logs show: `MessageInput: Stopped recording, sending voice message`
- [ ] If TTS response available, audio plays automatically

**Actual Results:**
_[To be filled during testing]_

---

## Test 4: Audio File Persistence

**Steps:**
1. Record a message (either auto-stop or manual stop)
2. Wait for backend response
3. On device, navigate to storage location
4. Check if audio files exist

**Android Storage Location:**
```
/data/data/com.example.app/app_flutter/audio_cache/{sessionId}/
```

**iOS Storage Location:**
```
{AppDocumentsDirectory}/audio_cache/{sessionId}/
```

**Expected Results:**
- [ ] Directory exists: `audio_cache/{sessionId}/`
- [ ] User recording file exists: `{messageId}_{timestamp}.wav`
- [ ] TTS response file exists: `tts_{messageId}_{timestamp}.wav`
- [ ] File sizes are reasonable (user recording ~50-200KB, TTS ~20-100KB)
- [ ] Files are readable (verify with file manager or `adb shell`)
- [ ] Logs show: `LocalAudioStorageService: Saved audio for message {messageId} at {path}`

**Actual Results:**
_[To be filled during testing]_

---

## Test 5: Chat Mode Still Works Alongside Voice

**Steps:**
1. In ChatPage, type a text message in the text input
2. Tap send button
3. Observe response
4. Then tap microphone to send voice
5. Observe response again

**Expected Results:**
- [ ] Text message sends and receives response normally
- [ ] Voice message sends and receives response normally
- [ ] Both messages appear in chat history
- [ ] Both work interchangeably without errors
- [ ] No conflicts between text and voice modes

**Actual Results:**
_[To be filled during testing]_

---

## Test 6: Recording Indicator UI

**Steps:**
1. Start recording
2. Observe UI elements during recording

**Expected Results:**
- [ ] Red recording indicator bar appears above text input
- [ ] Contains: microphone icon + "Recording..." text + elapsed time badge
- [ ] Timer updates every ~100ms
- [ ] Timer format is MM:SS (e.g., "00:45")
- [ ] Badge has red background with white text
- [ ] Font is monospace for timer readability
- [ ] UI remains responsive (no freezing)

**Actual Results:**
_[To be filled during testing]_

---

## Test 7: Error Handling - Microphone Denied

**Steps:**
1. Revoke microphone permission from app settings
2. Tap microphone button to attempt recording
3. Observe behavior

**Expected Results:**
- [ ] SnackBar appears with message: "Microphone permission denied"
- [ ] Recording does not start
- [ ] No crash or error logs
- [ ] User can still use text chat

**Actual Results:**
_[To be filled during testing]_

---

## Test 8: Error Handling - No Active Session

**Steps:**
1. If possible, get to ChatPage without an active session
2. Attempt to record
3. Observe behavior

**Expected Results:**
- [ ] Recording is prevented (button disabled or inactive)
- [ ] If somehow started, logs show: `MessageInput: No active session, discarding recording`
- [ ] No crash
- [ ] User is informed of issue

**Actual Results:**
_[To be filled during testing]_

---

## Test 9: Multiple Recordings in Same Session

**Steps:**
1. Record first message (e.g., 10 seconds)
2. Wait for response
3. Record second message (e.g., 15 seconds)
4. Wait for response
5. Repeat 3-4 times
6. Check storage

**Expected Results:**
- [ ] All recordings complete successfully
- [ ] Each message creates unique files with different timestamps
- [ ] All files remain in same session directory
- [ ] No file overwrites or conflicts
- [ ] Chat history shows all messages
- [ ] Storage structure: `audio_cache/{sessionId}/msg_*.wav` and `tts_msg_*.wav`

**Actual Results:**
_[To be filled during testing]_

---

## Test 10: App Restart & Session Persistence

**Steps:**
1. Record a message in ChatPage
2. Note the session ID
3. Close app completely
4. Reopen app
5. Navigate back to same chat session
6. Verify audio files still exist

**Expected Results:**
- [ ] Session ID remains the same
- [ ] Audio files from previous session still exist in `audio_cache/{sessionId}/`
- [ ] New recordings create new files in same directory
- [ ] No file loss after app restart

**Actual Results:**
_[To be filled during testing]_

---

## Test 11: Performance & Resource Usage

**Steps:**
1. Record 10-20 messages in sequence
2. Monitor app performance

**Expected Results:**
- [ ] No memory leaks (check via Xcode/Android Studio profiler)
- [ ] Timer remains accurate (not drifting)
- [ ] UI responsive throughout
- [ ] No excessive CPU usage
- [ ] Audio quality consistent across all recordings

**Actual Results:**
_[To be filled during testing]_

---

## Test 12: Silence Detector Integration (Future)

**Note:** SilenceDetector is created but not yet integrated into active recording loop.

**When integrated, test:**
- [ ] Recording stops when ~1.5 seconds of silence detected
- [ ] Works accurately with background noise
- [ ] Doesn't stop during natural speech pauses

---

## Debugging Information

### Relevant Log Tags
- `MessageInput` - Voice recording UI and flow
- `LocalAudioStorageService` - Audio file operations
- `ConversationBloc` - Message processing
- `ApiClient` - Backend API calls
- `WebSocketClient` - Real-time messages

### Common Issues & Troubleshooting

**Issue:** Recording starts but immediately stops
- Check: Microphone permissions
- Check: Audio format support (AAC-LC 16kHz 64kbps)

**Issue:** Audio files not found in storage
- Check: Storage path (`adb shell` or iOS device console)
- Check: Logs for `Saved audio to storage` messages
- Check: File permissions

**Issue:** Timer not counting accurately
- Check: Timer interval set to 100ms (`_timerUpdateIntervalMs`)
- Check: Device CPU not overloaded

**Issue:** TTS audio not playing after response
- Check: `response.audioBase64` is not null
- Check: Base64 decoding succeeds
- Check: Temporary file creation works
- Check: Audio file saved to storage
- Check: AudioPlayer permissions

### Logs to Monitor

During testing, watch for these important logs:

```
// Recording start
MessageInput: Started recording to {path}

// Recording auto-stop
MessageInput: Recording limit reached, stopping...

// Recording stop
MessageInput: Stopped recording, sending voice message

// Audio storage
LocalAudioStorageService: Saved audio for message {messageId} at {path}

// Voice message sent
Sent voice turn to backend

// Errors
MessageInput: Error starting recording: {error}
MessageInput: Error stopping recording: {error}
MessageInput: Error sending voice message: {error}
```

---

## Post-Testing Checklist

- [ ] All audio files properly persisted to local storage
- [ ] 60-second limit works correctly
- [ ] Timer UI accurate and responsive
- [ ] No crashes or error conditions
- [ ] Chat and voice modes work together
- [ ] Error handling is user-friendly
- [ ] Performance is acceptable

---

## Notes

- **File Organization:** Audio stored as `audio_cache/{sessionId}/{messageId}_{timestamp}.wav`
- **Cleanup:** Currently no automatic cleanup; consider implementing 7-day retention policy
- **S3 Migration:** Ready to implement S3AudioStorageService in injection_container.dart
- **Future Enhancement:** Integrate SilenceDetector for speech-based auto-stop

