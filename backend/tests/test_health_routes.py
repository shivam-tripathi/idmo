"""Unit tests for health API routes."""
import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient
from app.api.routes.health import router


@pytest.fixture
def client():
    """Create test client with health routes."""
    app = FastAPI()
    app.include_router(router)
    return TestClient(app)


class TestHealthRoutes:
    """Test health check API endpoints."""

    def test_health_check(self, client):
        """Test health check endpoint returns correct response."""
        response = client.get("/health")

        assert response.status_code == 200
        data = response.json()
        assert data["status"] == "healthy"
        assert data["version"] == "1.0.0"
        assert "timestamp" in data
        # Timestamp should be ISO format with Z
        assert data["timestamp"].endswith("Z")

    def test_root_endpoint(self, client):
        """Test root endpoint returns correct response."""
        response = client.get("/")

        assert response.status_code == 200
        data = response.json()
        assert data["message"] == "IDMO Backend API"
        assert data["version"] == "1.0.0"
        assert data["docs"] == "/docs"