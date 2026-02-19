# ElevenLabs Speech-to-Text Integration

ElevenLabs provides high-quality speech recognition with advanced features like speaker diarization and audio event tagging.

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

# Optional: Advanced Configuration
ELEVENLABS_STT_MODEL=scribe_v2              # Model to use
ELEVENLABS_LANGUAGE_CODE=eng                 # Language: eng, spa, fra, deu, etc.
ELEVENLABS_TAG_AUDIO_EVENTS=false           # Tag laughter, applause, etc.
ELEVENLABS_DIARIZE=false                     # Annotate who is speaking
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

## Switching Providers

You can switch between STT providers at any time:

```bash
# Use ElevenLabs (high quality, paid)
STT_PROVIDER=elevenlabs

# Use Gemini (good quality, free with API key)
STT_PROVIDER=gemini

# Use OpenAI Whisper (excellent quality, paid)
STT_PROVIDER=openai
```

## API Usage

The integration works automatically with your existing voice endpoints:

```bash
# Voice turn endpoint
POST /api/v1/voice/turn
Content-Type: multipart/form-data

audio: <audio file>
session_id: <session_id>
child_id: <child_id>
```

The backend will automatically use ElevenLabs for transcription when configured.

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

## Comparison

| Feature | Gemini | OpenAI Whisper | ElevenLabs |
|---------|--------|----------------|------------|
| Quality | Good | Excellent | Excellent |
| Speed | Fast | Fast | Fast |
| Diarization | ❌ | ❌ | ✅ |
| Event Tagging | ❌ | ❌ | ✅ |
| Multi-language | ✅ | ✅ | ✅ |
| Cost | Free tier | Paid | Paid |

Choose ElevenLabs if you need:
- Speaker identification (multiple people talking)
- Audio event detection (laughter, applause, etc.)
- Very high accuracy for production use
