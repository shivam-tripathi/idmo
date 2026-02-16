# IDMO Backend Makefile
PARENT_EMAIL ?= demo@idmo.dev

.PHONY: setup install clean start dev help test test-coverage seed seed-characters seed-conversation seed-parent seed-tracks seed-assignments seed-analytics seed-notifications

# Default target
help:
	@echo "IDMO Backend Commands:"
	@echo "  make setup    - Create virtual environment and install dependencies"
	@echo "  make install  - Install dependencies only"
	@echo "  make clean    - Clear Python cache files"
	@echo "  make start    - Start the server (production mode)"
	@echo "  make dev      - Start the server with auto-reload (development mode)"
	@echo "  make test     - Run all tests"
	@echo "  make test-coverage - Run tests with coverage report"
	@echo "  make seed     - Seed all demo collections into MongoDB"
	@echo "                   (override user with PARENT_EMAIL=shivam@idmo.dev)"
	@echo "  make seed-characters   - Seed only demo characters"
	@echo "  make seed-tracks       - Seed only demo learning tracks"
	@echo "  make seed-assignments  - Seed only demo track assignments"
	@echo "  make seed-conversation - Seed only demo child/session/turn data"
	@echo "  make seed-analytics    - Seed only demo analytics data"
	@echo "  make seed-notifications - Seed only demo notifications data"
	@echo "  make seed-parent       - Seed only demo parent account"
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

# Run all tests
test:
	@echo "Running tests..."
	python3 -m pytest tests/ -v

# Run tests with coverage report
test-coverage:
	@echo "Running tests with coverage..."
	python3 -m pytest tests/ --cov=app --cov-report=html --cov-report=term --cov-fail-under=80 -v
	@echo "Coverage report generated in htmlcov/index.html"

# Kill any process on port 8000
kill:
	@echo "Killing process on port 8000..."
	lsof -ti:8000 | xargs kill -9 2>/dev/null || echo "No process found on port 8000"

# Restart server
restart: kill dev

# Seed all demo data collections
seed:
	@echo "Seeding all demo data..."
	python3 scripts/seed_demo_data.py --only all --parent-email $(PARENT_EMAIL)

# Seed only characters collection
seed-characters:
	@echo "Seeding demo characters..."
	python3 scripts/seed_demo_data.py --only characters --parent-email $(PARENT_EMAIL)

# Seed child/session/turn/assessment demo collections
seed-conversation:
	@echo "Seeding demo conversation data..."
	python3 scripts/seed_demo_data.py --only conversation --parent-email $(PARENT_EMAIL)

# Seed only learning tracks
seed-tracks:
	@echo "Seeding demo learning tracks..."
	python3 scripts/seed_demo_data.py --only tracks --parent-email $(PARENT_EMAIL)

# Seed only track assignments
seed-assignments:
	@echo "Seeding demo track assignments..."
	python3 scripts/seed_demo_data.py --only assignments --parent-email $(PARENT_EMAIL)

# Seed only analytics docs
seed-analytics:
	@echo "Seeding demo analytics data..."
	python3 scripts/seed_demo_data.py --only analytics --parent-email $(PARENT_EMAIL)

# Seed only notifications and preferences
seed-notifications:
	@echo "Seeding demo notifications..."
	python3 scripts/seed_demo_data.py --only notifications --parent-email $(PARENT_EMAIL)

# Seed demo parent account
seed-parent:
	@echo "Seeding demo parent account..."
	python3 scripts/seed_demo_data.py --only parent --parent-email $(PARENT_EMAIL)
