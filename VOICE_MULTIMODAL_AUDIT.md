# Voice Multimodal Input Audit (Gemini Audio Passthrough)

**Date:** 2026-02-28
**Feature:** LLM Audio Passthrough for latency reduction
**Provider:** Google Gemini 2.5 Flash (multimodal audio input)

---

## Executive Summary

### ✅ **What Works**
- Configuration infrastructure is solid
- Graceful fallback to transcript-first on failure
- Proper auth flow and rate limiting
- Background transcription for logging/telemetry

### ⚠️ **Critical Issues Found**

1. **No latency measurement for audio passthrough path**
2. **Missing structured output validation** (AcademicAttempt fields now required, may break)
3. **No performance comparison** (passthrough vs transcript-first)
4. **TTS still plays in passthrough mode** (no latency benefit for round-trip)

---

## Architecture Overview

### Flow Diagram

```
┌─────────────────────────────────────────────────────────────┐
│ Voice Processing Modes (controlled by VOICE_PROCESSING_MODE)│
└─────────────────────────────────────────────────────────────┘

Mode 1: transcript_first (default)
─────────────────────────────────────
Audio → STT → Text → LLM → Response → TTS → Audio
        [~200ms]     [~2s]            [~500ms]
        Total: ~2.7s round-trip

Mode 2: llm_audio_passthrough (Gemini only)
───────────────────────────────────────────
Audio ──┬─→ Gemini Multimodal → Response → TTS → Audio
        │    [~1.5s?]                      [~500ms]
        │    (NOT MEASURED!)
        │
        └─→ Background STT (for logging)
             [~200ms, async]

Total: ~2s? (UNVERIFIED - no metrics!)
```

### Configuration Chain

**Backend** (`config.py`):
```python
voice_processing_mode: str = "transcript_first"  # or "llm_audio_passthrough"
voice_background_transcription: bool = True
orchestration_backend: str = "anthropic"  # must be "google_adk" for passthrough
```

**Client** (`chat_page.dart:418`):
```dart
final useAudioPassthrough = _voiceConfig?.shouldUseAudioPassthrough ?? false;
```

**API Decision** (`voice.py:102-103`):
```python
passthrough_supported = bool(getattr(settings, "orchestration_supports_audio_input", False))
# Returns True only if orchestration_backend == "google_adk"
```

---

## Code Flow Analysis

### 1. Client Side (`chat_page.dart:418-458`)

**Trigger:** `_sendVoiceMessage()` called after recording

```dart
final useAudioPassthrough = _voiceConfig?.shouldUseAudioPassthrough ?? false;

if (useAudioPassthrough) {
  // ⚠️ NO TIMING LOGS HERE!
  final voiceResult = await repository.sendVoiceTurn(
    sessionId: sessionId,
    childId: childId,
    filePath: recordingPath,  // Sends raw audio file
  );

  // ⚠️ PROBLEM: Still plays TTS sequentially (no latency gain!)
  if (voiceResponse.responseText.isNotEmpty) {
    await _synthesizeAndPlayTTS(
      voiceResponse.responseText,
      sessionId,
      messageId,
    );
  }
}
```

**Issues:**
- ❌ No start/end timing for audio passthrough
- ❌ TTS synthesis happens **after** LLM response (sequential, not pipelined)
- ❌ No comparison metric vs transcript-first path

---

### 2. Backend Side (`voice.py:198-241`)

**Decision Logic:**
```python
passthrough_supported = bool(getattr(settings, "orchestration_supports_audio_input", False))

if voice_processing_mode == "llm_audio_passthrough" and passthrough_supported:
    # Path A: Audio Passthrough

    # Parallel: Start background transcription for logging
    if getattr(settings, "voice_background_transcription", True):
        transcription_task = asyncio.create_task(
            _transcribe_audio_bytes(audio_bytes, mime_type, filename)
        )

    # Send audio directly to Gemini
    response = await orchestration_service.get_conversation_response_from_audio(
        session_id=session_id,
        child_id=child_id,
        audio_bytes=audio_bytes,
        audio_mime_type=mime_type,
        audio_filename=filename,
        conversation_history=history,
        character_id=character_id,
    )

    # ⚠️ NO TIMING LOGS for the audio → response path!
```

**Issues:**
- ❌ No `start_time` / `end_time` tracking
- ❌ No comparison logging vs transcript path
- ✅ Good: Graceful fallback if Gemini fails
- ✅ Good: Background transcription doesn't block

---

### 3. Orchestration Layer (`orchestration.py:286-311`)

**Delegation:**
```python
async def get_conversation_response_from_audio(
    self,
    session_id: str,
    child_id: str,
    audio_bytes: bytes,
    audio_mime_type: str,
    audio_filename: str | None,
    conversation_history: List[Dict[str, str]],
    child_profile: Optional[ChildProfile] = None,
    character_id: Optional[str] = None,
    system_prompt: Optional[str] = None,
) -> Dict[str, Any]:
    # Reuse orchestrated prompt construction
    if system_prompt is None:
        system_prompt = await self._delegate.build_system_prompt(child_profile, character_id)

    return await self._delegate.get_conversation_response_from_audio(
        child_id=child_id,
        audio_bytes=audio_bytes,
        # ... delegates to GoogleADKService
    )
```

**Issues:**
- ⚠️ **Module routing and skill injection are SKIPPED** (not called in this path!)
- This may reduce effectiveness for low-energy conversations

---

### 4. Google ADK Service (`google_adk_service.py:160-221`)

**Multimodal Request:**
```python
async def get_conversation_response_from_audio(
    self,
    child_id: str,
    audio_bytes: bytes,
    audio_mime_type: str,
    audio_filename: str | None,
    conversation_history: List[Dict[str, str]],
    child_profile: Optional[ChildProfile] = None,
    character_id: Optional[str] = None,
    system_prompt: Optional[str] = None,
) -> Dict[str, Any]:
    contents.append(
        types.Content(
            role="user",
            parts=[
                types.Part.from_bytes(data=audio_bytes, mime_type=audio_mime_type),
                types.Part(text="The user provided spoken audio. Respond with JSON only."),
            ],
        )
    )

    config = types.GenerateContentConfig(
        system_instruction=system_prompt,
        temperature=self.settings.temperature,
        max_output_tokens=self.settings.max_tokens,
        response_mime_type="application/json",
        automatic_function_calling=types.AutomaticFunctionCallingConfig(disable=True),
    )

    response = await self.client.aio.models.generate_content(
        model=self.model_name,
        contents=contents,
        config=config,
    )
```

**Issues:**
- ❌ **No timing instrumentation** (start → first token → complete)
- ❌ No timeout (can hang indefinitely)
- ⚠️ Using `response_mime_type="application/json"` forces text output (correct, but worth noting)

---

## Critical Findings

### 🔴 **Issue #1: No Performance Metrics**

**Problem:** We don't know if audio passthrough is actually faster!

**Missing Metrics:**
- Time to send audio to Gemini
- Time to receive first token
- Time to receive complete response
- Comparison vs transcript-first path

**Fix Required:**
```python
# voice.py - Add timing
import time
start = time.perf_counter()

response = await orchestration_service.get_conversation_response_from_audio(...)

elapsed_ms = int((time.perf_counter() - start) * 1000)
logger.info(
    f"🎤 Audio Passthrough: {elapsed_ms}ms | "
    f"audio_size={len(audio_bytes)} bytes, "
    f"response_len={len(response.get('response_text', ''))} chars"
)
```

---

### 🔴 **Issue #2: AcademicAttempt Schema Breaking Change**

**Problem:** `AcademicAttempt` fields were made **required** in yesterday's fix, but Gemini may omit them.

**Current Schema** (`structured_outputs.py:38-44`):
```python
class AcademicAttempt(BaseModel):
    track_id: str = Field(..., description="Track ID")  # NOW REQUIRED!
    objective_id: str = Field(..., description="Objective ID")  # NOW REQUIRED!
    is_correct: bool = Field(..., description="Whether correct")  # NOW REQUIRED!
    confidence: float = Field(..., ge=0.0, le=1.0)  # NOW REQUIRED!
    evidence: str = Field(..., description="Evidence")  # NOW REQUIRED!
```

**Risk:** If Gemini audio response omits `academic_assessment` fields, Pydantic validation will **fail**.

**Fix:** Test with academic track active + audio passthrough, or make fields Optional again with validation at persistence layer.

---

### 🟡 **Issue #3: Module Routing Skipped**

**Problem:** The audio passthrough path skips orchestration preprocessing:
- No energy estimation
- No module routing check
- No skill injection

**Impact:**
- Low-energy conversations won't trigger prepared modules
- Skill building may be less effective

**Code:**
```python
# voice.py:199 - Audio path skips orchestration analysis
response = await orchestration_service.get_conversation_response_from_audio(...)

# vs transcript path (voice.py:294):
response = await orchestration_service.get_conversation_response(...)
# ↑ This goes through stream_conversation() which has orchestration logic
```

**Fix:** Add orchestration analysis to `get_conversation_response_from_audio` or run it in parallel with the audio request.

---

### 🟡 **Issue #4: TTS Not Pipelined**

**Problem:** Client waits for full LLM response, **then** starts TTS.

**Current Flow:**
```
Audio → [LLM processing ~1.5s] → Response received → [TTS synthesis ~500ms] → Play
Total perceived latency: ~2s
```

**Ideal Flow:**
```
Audio → [LLM streaming] → First chunk → [TTS start immediately] → Play
Total perceived latency: ~800ms to first audio
```

**Fix:** Use streaming response even in audio passthrough mode, trigger TTS on first chunk.

---

### 🟢 **Issue #5: Background Transcription Overhead**

**Status:** Low priority, but worth monitoring

**Current:**
```python
if getattr(settings, "voice_background_transcription", True):
    transcription_task = asyncio.create_task(
        _transcribe_audio_bytes(audio_bytes, mime_type, filename)
    )
```

**Overhead:** ~200ms of STT processing runs in parallel for logging.

**Benefit:** Needed for turn persistence with readable transcript.

**Recommendation:** Keep enabled, but add toggle if Gemini quota becomes expensive.

---

## Recommendations

### **Priority 1: Add Performance Instrumentation**

```python
# backend/app/api/routes/voice.py

# Before audio passthrough
audio_start = datetime.utcnow()

response = await orchestration_service.get_conversation_response_from_audio(...)

audio_end = datetime.utcnow()
audio_elapsed_ms = int((audio_end - audio_start).total_seconds() * 1000)

logger.info(
    f"🎤 Audio Passthrough Complete | "
    f"elapsed={audio_elapsed_ms}ms, "
    f"audio_bytes={len(audio_bytes)}, "
    f"response_chars={len(response.get('response_text', ''))}"
)
```

### **Priority 2: Fix AcademicAttempt Validation**

**Option A:** Revert to Optional fields (safe, but loses validation)
```python
track_id: Optional[str] = Field(None, description="Track ID")
```

**Option B:** Keep required, add try/except in `google_adk_service.py:211`:
```python
try:
    agent_response = AgentResponse(**data)
except ValidationError as e:
    logger.warning(f"Gemini response missing required fields: {e}")
    # Inject defaults for missing academic fields
    if "academic_assessment" in data and data["academic_assessment"]:
        data["academic_assessment"] = {
            "track_id": "unknown",
            "objective_id": "unknown",
            **data["academic_assessment"]
        }
    agent_response = AgentResponse(**data)
```

### **Priority 3: Add Timeout to Gemini Audio Request**

```python
# google_adk_service.py:204
response = await asyncio.wait_for(
    self.client.aio.models.generate_content(...),
    timeout=10.0  # Fail fast if Gemini hangs
)
```

### **Priority 4: Enable Orchestration in Audio Path**

```python
# orchestration.py - Add preprocessing to audio path
async def get_conversation_response_from_audio(self, ...):
    if child_profile:
        # Run orchestration analysis in parallel with audio request
        energy_task = asyncio.create_task(
            self._estimate_last_energy(session_id, child_profile, conversation_history)
        )

    # Delegate to audio API
    response = await self._delegate.get_conversation_response_from_audio(...)

    # Use energy for follow-up actions if needed
    if child_profile:
        energy = await energy_task
        # ... module routing logic
```

---

## Testing Checklist

- [ ] Measure audio passthrough latency (10 test runs, average)
- [ ] Compare vs transcript-first latency (same 10 utterances)
- [ ] Test with academic track active (verify `academic_assessment` doesn't break)
- [ ] Test graceful fallback (disable Gemini API key mid-request)
- [ ] Test background transcription toggle (`voice_background_transcription=false`)
- [ ] Verify turn persistence has readable transcript even in audio mode
- [ ] Test low-energy conversation (verify module routing triggers or doesn't)
- [ ] Load test: 100 concurrent audio requests (check for quota errors)

---

## Configuration Guide

### Enable Audio Passthrough

**Backend `.env`:**
```bash
ORCHESTRATION_BACKEND=google_adk  # Required
GOOGLE_API_KEY=your_key_here      # Required
VOICE_PROCESSING_MODE=llm_audio_passthrough  # Enable passthrough
VOICE_BACKGROUND_TRANSCRIPTION=true          # Keep transcripts for logging
```

**Client:**
```dart
// Automatically detected from /api/v1/voice/config
final config = await voiceConfigRepo.getVoiceConfig();
// config.shouldUseAudioPassthrough == true if backend supports it
```

### Revert to Transcript-First

**Backend `.env`:**
```bash
VOICE_PROCESSING_MODE=transcript_first  # Default, works with any backend
```

---

## Appendix: Latency Budget Breakdown

### Transcript-First Mode (Baseline)
```
┌─────────────────────────┬────────────┬────────────┐
│ Step                    │ Time (ms)  │ Cumulative │
├─────────────────────────┼────────────┼────────────┤
│ Record audio (user)     │ ~2000      │ 2000       │
│ Upload to backend       │ ~50        │ 2050       │
│ STT (ElevenLabs)        │ ~200       │ 2250       │
│ LLM (Claude Sonnet)     │ ~2000      │ 4250       │
│ TTS (ElevenLabs)        │ ~500       │ 4750       │
│ Download + decode       │ ~100       │ 4850       │
│ Play first audio        │ 0          │ 4850       │
└─────────────────────────┴────────────┴────────────┘
Total: ~4.9s (from stop recording to hearing response)
```

### Audio Passthrough Mode (Target)
```
┌─────────────────────────┬────────────┬────────────┐
│ Step                    │ Time (ms)  │ Cumulative │
├─────────────────────────┼────────────┼────────────┤
│ Record audio (user)     │ ~2000      │ 2000       │
│ Upload to backend       │ ~50        │ 2050       │
│ Gemini multimodal       │ ~1500?     │ 3550       │
│ TTS (ElevenLabs)        │ ~500       │ 4050       │
│ Download + decode       │ ~100       │ 4150       │
│ Play first audio        │ 0          │ 4150       │
└─────────────────────────┴────────────┴────────────┘
Target: ~4.2s (from stop recording to hearing response)
Savings: ~700ms (14% improvement) - UNVERIFIED!
```

### Ideal Pipelined Mode (Future)
```
┌─────────────────────────┬────────────┬────────────┐
│ Step                    │ Time (ms)  │ Cumulative │
├─────────────────────────┼────────────┼────────────┤
│ Record audio (user)     │ ~2000      │ 2000       │
│ Upload to backend       │ ~50        │ 2050       │
│ Gemini first token      │ ~800?      │ 2850       │
│ TTS first chunk (start) │ ~200       │ 3050       │
│ Play first audio        │ 0          │ 3050       │
└─────────────────────────┴────────────┴────────────┘
Target: ~3.1s (from stop recording to hearing response)
Savings: ~1.8s (37% improvement vs baseline)
```

**Key Insight:** The biggest win comes from **streaming + pipelined TTS**, not just skipping STT.

---

## Conclusion

The audio passthrough infrastructure is **well-architected** but **not production-ready** due to:

1. ❌ No performance measurement (can't verify if it's actually faster)
2. ❌ Schema validation risk (AcademicAttempt may break)
3. ⚠️ Missing orchestration features (module routing, skill injection)
4. ⚠️ TTS not pipelined (sequential, not concurrent with LLM)

**Recommendation:** Add instrumentation, test thoroughly, then decide if the complexity is worth the potential ~700ms savings (14%).
