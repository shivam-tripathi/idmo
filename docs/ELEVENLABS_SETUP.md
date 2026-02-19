# ElevenLabs Audio Integration

ElevenLabs provides high-quality **Speech-to-Text** and **Text-to-Speech** services with advanced features.

## Setup

### 1. Get API Key

Sign up at [ElevenLabs](https://elevenlabs.io/) and get your API key from the dashboard.

### 2. Install Dependencies

```bash
cd backend
pip install -r requirements.txt
```

This will install the official `elevenlabs` Python SDK.

### 3. Configure Environment

Add to your `.env` file:

```bash
# ElevenLabs Configuration
ELEVENLABS_API_KEY=your_api_key_here

# Provider selection (elevenlabs is the default)
STT_PROVIDER=elevenlabs  # Default: high-quality speech recognition
TTS_PROVIDER=elevenlabs  # Default: high-quality voice synthesis

# Speech-to-Text Configuration
ELEVENLABS_STT_MODEL=scribe_v2              # Model to use
ELEVENLABS_LANGUAGE_CODE=eng                 # Language: eng, spa, fra, deu, etc.
ELEVENLABS_TAG_AUDIO_EVENTS=false           # Tag laughter, applause, etc.
ELEVENLABS_DIARIZE=false                     # Annotate who is speaking

# Text-to-Speech Configuration
ELEVENLABS_TTS_MODEL=eleven_turbo_v2_5      # Low latency model
ELEVENLABS_TTS_VOICE_ID=pNInz6obpgDQGcFmaJgB  # Adam voice (default)
ELEVENLABS_TTS_OUTPUT_FORMAT=pcm_24000      # Output format: pcm_24000 (recommended), pcm_16000, etc.
ELEVENLABS_TTS_STABILITY=0.5                 # Voice consistency (0.0-1.0)
ELEVENLABS_TTS_SIMILARITY_BOOST=0.75         # Voice distinctiveness (0.0-1.0)
ELEVENLABS_TTS_STYLE=0.0                     # Speaking style intensity (0.0-1.0)
ELEVENLABS_TTS_USE_SPEAKER_BOOST=true       # Enhanced voice clarity

# Streaming STT (optional, for real-time transcription)
ELEVENLABS_ENABLE_STREAMING_STT=false       # Enable client-side streaming STT
```

### 4. Start Server

```bash
python -m app.main
```

You should see:
```
ElevenLabs STT initialized: model=scribe_v2, language=eng, diarize=False, tag_events=False
ElevenLabs TTS initialized: model=eleven_turbo_v2_5, voice=pNInz6obpgDQGcFmaJgB, format=pcm_24000
```

**Important:** The server validates audio provider configuration at startup. If you see an error like:
```
ValueError: ELEVENLABS_API_KEY must be set when STT_PROVIDER=elevenlabs
```

This means you need to either:
- Add `ELEVENLABS_API_KEY` to your `.env` file, or
- Change the provider: `STT_PROVIDER=gemini` or `TTS_PROVIDER=gemini`

## Features

### Language Support

Set the language code in `.env`:

```bash
# English
ELEVENLABS_LANGUAGE_CODE=eng

# Spanish
ELEVENLABS_LANGUAGE_CODE=spa

# French
ELEVENLABS_LANGUAGE_CODE=fra

# German
ELEVENLABS_LANGUAGE_CODE=deu

# Auto-detect (recommended for multi-language apps)
ELEVENLABS_LANGUAGE_CODE=auto
```

### Speaker Diarization

Enable speaker annotation to identify who is speaking:

```bash
ELEVENLABS_DIARIZE=true
```

This is useful for conversations with multiple speakers.

### Audio Event Tagging

Tag non-speech audio events like laughter, applause, etc:

```bash
ELEVENLABS_TAG_AUDIO_EVENTS=true
```

### Text-to-Speech Voice Settings

Customize voice synthesis with fine-grained control:

#### Stability (0.0-1.0)
Controls voice consistency. Higher values = more stable but less expressive.

```bash
ELEVENLABS_TTS_STABILITY=0.5  # Default: balanced
```

#### Similarity Boost (0.0-1.0)
Controls how closely the output matches the original voice. Higher values = more distinctive.

```bash
ELEVENLABS_TTS_SIMILARITY_BOOST=0.75  # Default: high similarity
```

#### Style (0.0-1.0)
Controls speaking style intensity. Higher values = more expressive and dynamic.

```bash
ELEVENLABS_TTS_STYLE=0.0  # Default: neutral
```

#### Speaker Boost
Enhances voice clarity and quality. Recommended for production.

```bash
ELEVENLABS_TTS_USE_SPEAKER_BOOST=true
```

### Voice Selection

Choose from ElevenLabs' voice library:

```bash
# Default voice (Adam)
ELEVENLABS_TTS_VOICE_ID=pNInz6obpgDQGcFmaJgB

# Other popular voices:
# Rachel: 21m00Tcm4TlvDq8ikWAM
# Domi: AZnzlk1XvdvUeBnXmlld
# Bella: EXAVITQu4vr4xnSDxMaL
```

Browse all voices at [ElevenLabs Voice Library](https://elevenlabs.io/voice-library).

### Output Format

**IMPORTANT:** Only PCM formats are supported. MP3 formats are rejected with an error.

```bash
# PCM formats (wrapped in WAV for consistent playback)
ELEVENLABS_TTS_OUTPUT_FORMAT=pcm_24000      # Default: high quality
ELEVENLABS_TTS_OUTPUT_FORMAT=pcm_16000      # Lower quality, smaller size
ELEVENLABS_TTS_OUTPUT_FORMAT=pcm_44100      # Highest quality
```

**Why PCM only?**
- Client expects WAV format for consistent playback across platforms
- PCM is automatically wrapped in WAV container by backend
- MP3 would break client playback expectations
- All other TTS providers (Gemini, Kokoro, OpenAI) output WAV

## Real-Time Streaming STT (Optional)

For ultra-low latency transcription with live feedback as users speak.

### When to Use Streaming

Use streaming STT if:
- ✅ Voice is a primary interaction mode
- ✅ Users send long messages (>5-10 seconds)
- ✅ You want progressive transcription (text appears as user speaks)
- ✅ Sub-second latency is critical

Stick with batch mode if:
- Most messages are short (<5 seconds)
- Current latency is acceptable
- Simpler implementation is preferred

### Enable Streaming

```bash
# 1. Enable streaming in backend
ELEVENLABS_ENABLE_STREAMING_STT=true
STT_PROVIDER=elevenlabs

# 2. Ensure API key is set
ELEVENLABS_API_KEY=your_api_key_here
```

### Usage Flow

**Backend generates secure token:**

```bash
GET /api/v1/voice/streaming-stt-token
Authorization: Bearer <your_jwt>

Response:
{
  "token": "single-use-token-here",
  "expires_in": 900,
  "model": "scribe_v2_realtime"
}
```

**Flutter client:**
1. Request token from backend
2. Connect WebSocket directly to ElevenLabs using token
3. Stream audio chunks (PCM_16000, 16kHz, base64-encoded)
4. Receive partial transcripts in real-time
5. Display progressive text as user speaks

**Security:** API keys never exposed to client. Tokens expire after 15 minutes.

### Latency Comparison

| Mode | First Word | Total Time | UX |
|------|-----------|------------|-----|
| **Batch** (current) | 3-7 seconds | 3-7 seconds | Wait for full result |
| **Streaming** | ~300-500ms | Progressive | Text appears live |

## Switching Providers

You can switch between providers at any time:

### Speech-to-Text (STT)

```bash
# Use ElevenLabs (high quality, paid)
STT_PROVIDER=elevenlabs

# Use Gemini (good quality, free with API key)
STT_PROVIDER=gemini

# Use OpenAI Whisper (excellent quality, paid)
STT_PROVIDER=openai
```

### Text-to-Speech (TTS)

```bash
# Use ElevenLabs (high quality, paid)
TTS_PROVIDER=elevenlabs

# Use Gemini (good quality, free with API key)
TTS_PROVIDER=gemini

# Use Kokoro (local, free, CPU-based)
TTS_PROVIDER=kokoro

# Use OpenAI (good quality, paid)
TTS_PROVIDER=openai
```

## API Usage

The integration works automatically with your existing voice endpoints:

```bash
# Voice turn endpoint (STT + TTS)
POST /api/v1/voice/turn
Content-Type: multipart/form-data

audio: <audio file>
session_id: <session_id>
child_id: <child_id>
```

The backend will automatically:
- Use ElevenLabs for **transcription** (STT) when `STT_PROVIDER=elevenlabs`
- Use ElevenLabs for **voice synthesis** (TTS) when `TTS_PROVIDER=elevenlabs`

You can mix and match providers (e.g., Gemini STT + ElevenLabs TTS).

## Pricing

ElevenLabs charges per character transcribed. Check their [pricing page](https://elevenlabs.io/pricing) for current rates.

**Tip:** Start with Gemini (free) for development, then upgrade to ElevenLabs for production if you need higher quality or special features like diarization.

## Troubleshooting

### Server won't start: "ELEVENLABS_API_KEY must be set"

The server validates audio provider configuration at startup to prevent runtime crashes.

**Error message:**
```
ValueError: ELEVENLABS_API_KEY must be set when STT_PROVIDER=elevenlabs.
Either provide the API key or change STT_PROVIDER to 'gemini' or 'openai'.
```

**Solution:**
1. Add your API key to `.env`:
   ```bash
   ELEVENLABS_API_KEY=your-api-key-here
   ```

2. Or switch to a different provider:
   ```bash
   STT_PROVIDER=gemini
   TTS_PROVIDER=gemini
   # Don't forget to set GEMINI_API_KEY if using Gemini
   ```

### "ElevenLabs API key not configured" (runtime error)

This shouldn't happen anymore due to startup validation, but if you see it:

Make sure `ELEVENLABS_API_KEY` is set in your `.env` file and restart the server.

### "Unsupported STT provider: elevenlabs"

Make sure you've:
1. Installed the updated requirements: `pip install -r requirements.txt`
2. Restarted the server after updating code

### Empty transcription results

Check:
1. Audio file format is supported (MP3, WAV, M4A, etc.)
2. Audio quality is good (clear speech, minimal background noise)
3. Language code matches the audio language

### Empty or garbled TTS output

Check:
1. Voice ID is valid (test at [ElevenLabs Voice Library](https://elevenlabs.io/voice-library))
2. Output format is PCM (pcm_24000, pcm_16000, pcm_44100)
3. Text is not empty or too short
4. Voice settings are within valid ranges (0.0-1.0)

### "Output format must be PCM" error

The backend enforces PCM formats for ElevenLabs TTS to ensure client compatibility. If you see this error:

```
ValueError: ElevenLabs TTS output format must be PCM (e.g., pcm_24000, pcm_16000)
```

**Fix:** Set a PCM format in your `.env`:
```bash
ELEVENLABS_TTS_OUTPUT_FORMAT=pcm_24000  # Recommended
```

**Why?** The Flutter client expects WAV files. MP3 formats would break playback.

### Poor TTS quality

Try adjusting voice settings:
- Increase `ELEVENLABS_TTS_STABILITY` for more consistent pronunciation
- Increase `ELEVENLABS_TTS_SIMILARITY_BOOST` for more distinctive voice
- Enable `ELEVENLABS_TTS_USE_SPEAKER_BOOST` for better clarity
- Try a different voice ID from the voice library

## Comparison

### Speech-to-Text (STT)

| Feature | Gemini | OpenAI Whisper | ElevenLabs |
|---------|--------|----------------|------------|
| Quality | Good | Excellent | Excellent |
| Speed (Batch) | Fast | Fast | Fast |
| Speed (Streaming) | ❌ | ❌ | ✅ Ultra-low latency |
| Diarization | ❌ | ❌ | ✅ |
| Event Tagging | ❌ | ❌ | ✅ |
| Multi-language | ✅ | ✅ | ✅ |
| Progressive Results | ❌ | ❌ | ✅ (streaming mode) |
| Cost | Free tier | Paid | Paid |

Choose ElevenLabs STT if you need:
- Real-time streaming with progressive transcription
- Speaker identification (multiple people talking)
- Audio event detection (laughter, applause, etc.)
- Very high accuracy for production use

### Text-to-Speech (TTS)

| Feature | Gemini | Kokoro | OpenAI | ElevenLabs |
|---------|--------|--------|--------|------------|
| Quality | Good | Good | Excellent | Excellent |
| Speed | Fast | Medium | Fast | Fast |
| Voice Variety | Limited | Limited | 6 voices | 100+ voices |
| Voice Tuning | ❌ | ❌ | ❌ | ✅ |
| Streaming | ✅ | ❌ | ❌ | ✅ |
| Offline | ❌ | ✅ | ❌ | ❌ |
| Cost | Free tier | Free | Paid | Paid |

Choose ElevenLabs TTS if you need:
- Wide variety of natural-sounding voices
- Fine-grained voice control (stability, style, similarity)
- Streaming audio generation for low latency
- Professional-grade voice quality
