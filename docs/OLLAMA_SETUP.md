# IDMO Engine Backend - Ollama Configuration

This backend can run with either:
1. **Ollama** (local, free) - Recommended for development
2. **Anthropic API** (cloud, paid) - For production

## Quick Start with Ollama

### 1. Install Ollama (if not already installed)
```bash
# macOS
brew install ollama

# Or download from https://ollama.com
```

### 2. Pull the gpt-oss:20b model
```bash
ollama pull gpt-oss:20b
```

### 3. Start Ollama service
```bash
ollama serve
```
(This should already be running if you've used Ollama before)

### 4. Set environment variables
```bash
export USE_OLLAMA=true
export OLLAMA_MODEL=gpt-oss:20b
export OLLAMA_BASE_URL=http://localhost:11434
```

Or create a `.env` file in the `backend/` directory:
```
USE_OLLAMA=true
OLLAMA_MODEL=gpt-oss:20b
OLLAMA_BASE_URL=http://localhost:11434
API_HOST=0.0.0.0
API_PORT=8000
```

### 5. Run the backend
```bash
cd backend
python -m app.main
```

You should see:
```
🦙 Using Ollama at http://localhost:11434 with model gpt-oss:20b
INFO:     Uvicorn running on http://0.0.0.0:8000
```

## Configuration Options

### Ollama (Default)
```bash
USE_OLLAMA=true
OLLAMA_MODEL=gpt-oss:20b          # or qwen3-coder, etc.
OLLAMA_BASE_URL=http://localhost:11434
```

### Anthropic API (Cloud)
```bash
USE_OLLAMA=false
ANTHROPIC_API_KEY=sk-ant-...      # Your Anthropic API key
ANTHROPIC_MODEL=claude-3-5-sonnet-20241022
```

## Recommended Models for IDMO

**Local (Ollama):**
- `gpt-oss:20b` - Good general conversational model (you have this!)
- `qwen3-coder` - Alternative coding-focused model
- `gemma2:27b` - Google's model, good for conversations

**Cloud (Anthropic):**
- `claude-3-5-sonnet-20241022` - Best for production
- `claude-3-haiku-20240307` - Faster, cheaper

## Context Length

For IDMO, you want at least 32K context length. Check your model:

```bash
ollama show gpt-oss:20b
```

If context is too small, you can increase it:

```bash
# Create a Modelfile
cat > Modelfile <<EOF
FROM gpt-oss:20b
PARAMETER num_ctx 32768
EOF

# Create new model with larger context
ollama create gpt-oss:20b-32k -f Modelfile
```

Then use `OLLAMA_MODEL=gpt-oss:20b-32k`

## Testing the Backend

### 1. Health check
```bash
curl http://localhost:8000/health
```

Expected:
```json
{"status": "ok"}
```

### 2. Create session
```bash
curl -X POST http://localhost:8000/conversation/session \
  -H "Content-Type: application/json" \
  -d '{"child_id": "test_child_001"}'
```

Expected:
```json
{"session_id": "sess_..."}
```

### 3. Send message
```bash
curl -X POST http://localhost:8000/conversation/session/{session_id}/message \
  -H "Content-Type: application/json" \
  -d '{"child_id": "test_child_001", "message": "Hello!"}'
```

### 4. Test from Flutter app
Just tap "Start Chat" in the app - it will automatically connect to `http://localhost:8000`

## Troubleshooting

**"Connection refused" error:**
- Make sure Ollama is running: `ollama serve`
- Check port 11434 is accessible: `curl http://localhost:11434`

**"Model not found" error:**
- Pull the model: `ollama pull gpt-oss:20b`
- List available models: `ollama list`

**"Context length" warning:**
- See "Context Length" section above
- Or use a different model with larger context

**Backend won't start:**
- Check Python version: `python --version` (needs 3.11+)
- Install dependencies: `pip install -r requirements.txt`
- Check port 8000 is free: `lsof -i :8000`

## Performance Tips

**Ollama runs faster with:**
1. GPU acceleration (Metal on macOS, CUDA on Linux)
2. Sufficient RAM (16GB+ recommended for 20B models)
3. SSD storage for model files

**Check Ollama status:**
```bash
ollama list
ollama ps  # Show running models
```

## Switching Between Ollama and Anthropic

Just change the `USE_OLLAMA` environment variable:

```bash
# Use Ollama (local, free)
export USE_OLLAMA=true

# Use Anthropic (cloud, paid)
export USE_OLLAMA=false
export ANTHROPIC_API_KEY=sk-ant-...
```

Restart the backend after changing.

## Next Steps

Once backend is running:
1. Open the Flutter app
2. Tap "Start Chat"
3. Type a message - you'll see responses from your local Ollama model!

No API keys needed, completely private, and free! 🎉
