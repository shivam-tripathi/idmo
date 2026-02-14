# IDMO Backend Service

Python FastAPI backend service for the IDMO Engine with Claude Agent SDK integration.

## Quick Start

```bash
# Install dependencies
pip install -r requirements.txt

# Set up environment
cp .env.example .env
# Add your ANTHROPIC_API_KEY to .env

# Run server
uvicorn app.main:app --reload
```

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
