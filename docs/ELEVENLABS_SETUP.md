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
STT_PROVIDER=elevenlabs
TTS_PROVIDER=elevenlabs

# Speech-to-Text Configuration
ELEVENLABS_STT_MODEL=scribe_v2              # Model to use
ELEVENLABS_LANGUAGE_CODE=eng                 # Language: eng, spa, fra, deu, etc.
ELEVENLABS_TAG_AUDIO_EVENTS=false           # Tag laughter, applause, etc.
ELEVENLABS_DIARIZE=false                     # Annotate who is speaking

# Text-to-Speech Configuration
ELEVENLABS_TTS_MODEL=eleven_turbo_v2_5      # Low latency model
ELEVENLABS_TTS_VOICE_ID=pNInz6obpgDQGcFmaJgB  # Adam voice (default)
ELEVENLABS_TTS_OUTPUT_FORMAT=mp3_22050_32   # Output format: mp3_22050_32, mp3_44100_128, etc.
ELEVENLABS_TTS_STABILITY=0.5                 # Voice consistency (0.0-1.0)
ELEVENLABS_TTS_SIMILARITY_BOOST=0.75         # Voice distinctiveness (0.0-1.0)
ELEVENLABS_TTS_STYLE=0.0                     # Speaking style intensity (0.0-1.0)
ELEVENLABS_TTS_USE_SPEAKER_BOOST=true       # Enhanced voice clarity
```

### 4. Start Server

```bash
python -m app.main
```

You should see:
```
ElevenLabs STT initialized: model=scribe_v2, language=eng, diarize=False, tag_events=False
```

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

Choose quality vs file size:

```bash
# High quality (recommended for production)
ELEVENLABS_TTS_OUTPUT_FORMAT=mp3_44100_128

# Medium quality (default, good balance)
ELEVENLABS_TTS_OUTPUT_FORMAT=mp3_22050_32

# Lower bitrate (smaller files)
ELEVENLABS_TTS_OUTPUT_FORMAT=mp3_22050_24
```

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

### "ElevenLabs API key not configured"

Make sure `ELEVENLABS_API_KEY` is set in your `.env` file.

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
2. Output format is supported (mp3_22050_32, mp3_44100_128, etc.)
3. Text is not empty or too short
4. Voice settings are within valid ranges (0.0-1.0)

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
| Speed | Fast | Fast | Fast |
| Diarization | ❌ | ❌ | ✅ |
| Event Tagging | ❌ | ❌ | ✅ |
| Multi-language | ✅ | ✅ | ✅ |
| Cost | Free tier | Paid | Paid |

Choose ElevenLabs STT if you need:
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
