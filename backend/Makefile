# IDMO Backend Makefile

.PHONY: setup install clean start dev help

# Default target
help:
	@echo "IDMO Backend Commands:"
	@echo "  make setup    - Create virtual environment and install dependencies"
	@echo "  make install  - Install dependencies only"
	@echo "  make clean    - Clear Python cache files"
	@echo "  make start    - Start the server (production mode)"
	@echo "  make dev      - Start the server with auto-reload (development mode)"
	@echo ""
	@echo "Quick start:"
	@echo "  make setup && make dev"

# Setup virtual environment and install dependencies
setup:
	@echo "Creating virtual environment..."
	python3 -m venv venv
	@echo "Installing dependencies..."
	./venv/bin/pip install --upgrade pip
	./venv/bin/pip install -r requirements.txt
	@echo "✅ Setup complete! Run 'make dev' to start the server."

# Install dependencies only (assumes venv exists)
install:
	@echo "Installing dependencies..."
	pip install -r requirements.txt

# Clear Python cache files
clean:
	@echo "Clearing Python cache..."
	find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete 2>/dev/null || true
	find . -type f -name "*.pyo" -delete 2>/dev/null || true
	@echo "✅ Cache cleared!"

# Start server in production mode (no auto-reload)
start: clean
	@echo "Starting IDMO Backend (production mode)..."
	python3 -c "import uvicorn; uvicorn.run('app.main:app', host='0.0.0.0', port=8000, reload=False)"

# Start server in development mode (with auto-reload)
dev: clean
	@echo "Starting IDMO Backend (development mode)..."
	python3 -m app.main

# Kill any process on port 8000
kill:
	@echo "Killing process on port 8000..."
	lsof -ti:8000 | xargs kill -9 2>/dev/null || echo "No process found on port 8000"

# Restart server
restart: kill dev
