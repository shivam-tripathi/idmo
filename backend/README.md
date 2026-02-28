# IDMO Backend Service

Python FastAPI backend service for the IDMO Engine with Claude Agent SDK integration.

## Quick Start

```bash
# Install dependencies
pip install -r requirements.txt

# Set up environment
cp .env.example .env
# Add required API keys to .env:
# - ANTHROPIC_API_KEY (required for Claude)
# - ELEVENLABS_API_KEY (required for audio - default STT/TTS provider)

# Run server
uvicorn app.main:app --reload
```

## Gemini via Vertex AI

For Gemini on Vertex AI (instead of API key mode), set:

```bash
GOOGLE_API_PROVIDER=vertex_ai
GOOGLE_VERTEX_PROJECT=<your-gcp-project-id>
GOOGLE_VERTEX_LOCATION=us-central1
ORCHESTRATION_BACKEND=google_adk
```

Ensure Application Default Credentials are configured in the runtime
environment (for example via `gcloud auth application-default login`).

## Character Data Requirement

Character records are fully DB-driven and are not auto-seeded at startup.  
If your environment is empty, seed characters before using the app:

```bash
make seed-characters
```

## Documentation

See `/plan/v1_implementation/phase_02_backend_integration.md` for complete implementation guide.

## API Docs

- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc
