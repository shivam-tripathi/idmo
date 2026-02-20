"""Unit tests for auth API routes."""
import pytest
from unittest.mock import AsyncMock, MagicMock, patch
from fastapi import FastAPI
from fastapi.testclient import TestClient

@pytest.fixture
def client():
    """Create test client with auth routes."""
    # Import here to avoid module-level issues
    from app.api.routes.auth import router
    app = FastAPI()
    app.include_router(router)
    return TestClient(app)


@pytest.fixture
def mock_db():
    """Create mock database."""
    db = MagicMock()
    db.parents = MagicMock()
    db.refresh_tokens = MagicMock()
    return db


class TestAuthRoutes:
    """Test authentication API endpoints."""

    @patch('app.api.routes.auth.get_db')
    def test_register_success(self, mock_get_db, client, mock_db):
        """Test successful parent registration."""
        mock_get_db.return_value = mock_db

        # Mock no existing parent
        mock_db.parents.find_one = AsyncMock(return_value=None)
        mock_db.parents.insert_one = AsyncMock()

        # Mock token creation
        with patch('app.api.routes.auth.create_access_token', return_value='access_token'), \
             patch('app.api.routes.auth.create_refresh_token', return_value='refresh_token'), \
             patch('app.api routes.auth.hash_password', return_value='hashed_pwd'), \
             patch('app.api.routes.auth._store_refresh_token', new_callable=AsyncMock):

            response = client.post("/api/v1/auth/register", json={
                "email": "test@example.com",
                "password": "Password123!",
                "name": "Test Parent",
                "relationship": "parent",
                "preferred_language": "en",
                "timezone": "UTC"
            })

            assert response.status_code == 201
            data = response.json()
            assert "access_token" in data
            assert "refresh_token" in data

    @patch('app.api.routes.auth.get_db')
    def test_register_email_exists(self, mock_get_db, client, mock_db):
        """Test registration fails when email already exists."""
        mock_get_db.return_value = mock_db

        # Mock existing parent
        mock_db.parents.find_one = AsyncMock(return_value={"email": "test@example.com"})

        response = client.post("/api/v1/auth/register", json={
            "email": "test@example.com",
            "password": "Password123!",
            "name": "Test Parent",
            "relationship": "parent",
            "preferred_language": "en",
            "timezone": "UTC"
        })

        assert response.status_code == 409
        assert "already registered" in response.json()["detail"]

    @patch('app.api.routes.auth.get_db')
    def test_register_no_db(self, mock_get_db, client):
        """Test registration fails when DB is not available."""
        mock_get_db.return_value = None

        response = client.post("/api/v1/auth/register", json={
            "email": "test@example.com",
            "password": "Password123!",
            "name": "Test Parent",
            "relationship": "parent",
            "preferred_language": "en",
            "timezone": "UTC"
        })

        assert response.status_code == 503
        assert "MongoDB not configured" in response.json()["detail"]

    @patch('app.api.routes.auth.get_db')
    def test_login_success(self, mock_get_db, client, mock_db):
        """Test successful login."""
        mock_get_db.return_value = mock_db

        # Mock existing parent
        mock_db.parents.find_one = AsyncMock(return_value={
            "parent_id": "parent123",
            "email": "test@example.com",
            "hashed_password": "hashed_pwd",
            "is_active": True,
            "is_admin": False
        })

        with patch('app.api.routes.auth.verify_password', return_value=True), \
             patch('app.api.routes.auth.create_access_token', return_value='access_token'), \
             patch('app.api.routes.auth.create_refresh_token', return_value='refresh_token'), \
             patch('app.api.routes.auth._store_refresh_token', new_callable=AsyncMock):

            response = client.post("/api/v1/auth/login", json={
                "email": "test@example.com",
                "password": "Password123!"
            })

            assert response.status_code == 200
            data = response.json()
            assert "access_token" in data
            assert "refresh_token" in data

    @patch('app.api.routes.auth.get_db')
    def test_login_invalid_credentials(self, mock_get_db, client, mock_db):
        """Test login fails with invalid credentials."""
        mock_get_db.return_value = mock_db

        # Mock no existing parent
        mock_db.parents.find_one = AsyncMock(return_value=None)

        response = client.post("/api/v1/auth/login", json={
            "email": "test@example.com",
            "password": "wrongpassword"
        })

        assert response.status_code == 401
        assert "Invalid email or password" in response.json()["detail"]

    @patch('app.api.routes.auth.get_db')
    def test_login_inactive_account(self, mock_get_db, client, mock_db):
        """Test login fails for inactive account."""
        mock_get_db.return_value = mock_db

        # Mock inactive parent
        mock_db.parents.find_one = AsyncMock(return_value={
            "parent_id": "parent123",
            "email": "test@example.com",
            "hashed_password": "hashed_pwd",
            "is_active": False
        })

        with patch('app.api.routes.auth.verify_password', return_value=True):
            response = client.post("/api/v1/auth/login", json={
                "email": "test@example.com",
                "password": "Password123!"
            })

            assert response.status_code == 401
            assert "Account is deactivated" in response.json()["detail"]

    @patch('app.api.routes.auth.verify_google_token')
    @patch('app.api.routes.auth.get_db')
    def test_google_login_success_new_user(self, mock_get_db, mock_verify_google, client, mock_db):
        """Test successful Google login for new user."""
        mock_get_db.return_value = mock_db
        mock_verify_google.return_value = {
            "email": "google@example.com",
            "sub": "google123",
            "name": "Google User"
        }

        # Mock no existing parent
        mock_db.parents.find_one = AsyncMock(return_value=None)
        mock_db.parents.insert_one = AsyncMock()

        with patch('app.api.routes.auth.create_access_token', return_value='access_token'), \
             patch('app.api.routes.auth.create_refresh_token', return_value='refresh_token'), \
             patch('app.api.routes.auth._store_refresh_token', new_callable=AsyncMock):

            response = client.post("/api/v1/auth/google", json={
                "id_token": "google_token"
            })

            assert response.status_code == 200
            data = response.json()
            assert "access_token" in data
            assert "refresh_token" in data

    @patch('app.api.routes.auth.verify_google_token')
    def test_google_login_invalid_token(self, mock_verify_google, client):
        """Test Google login fails with invalid token."""
        mock_verify_google.return_value = None

        response = client.post("/api/v1/auth/google", json={
            "id_token": "invalid_token"
        })

        assert response.status_code == 401
        assert "Invalid Google token" in response.json()["detail"]

    @patch('app.api.routes.auth.decode_token')
    @patch('app.api.routes.auth.get_db')
    def test_refresh_token_success(self, mock_get_db, mock_decode_token, client, mock_db):
        """Test successful token refresh."""
        mock_get_db.return_value = mock_db
        mock_decode_token.return_value = {
            "sub": "parent123",
            "type": "refresh"
        }

        # Mock stored token and parent
        mock_db.refresh_tokens.find_one = AsyncMock(return_value={"token_hash": "hash"})
        mock_db.parents.find_one = AsyncMock(return_value={
            "parent_id": "parent123",
            "is_active": True,
            "is_admin": False
        })
        mock_db.refresh_tokens.delete_one = AsyncMock()

        with patch('app.api.routes.auth.create_access_token', return_value='new_access'), \
             patch('app.api.routes.auth.create_refresh_token', return_value='new_refresh'), \
             patch('app.api.routes.auth._store_refresh_token', new_callable=AsyncMock):

            response = client.post("/api/v1/auth/refresh", json={
                "refresh_token": "old_refresh_token"
            })

            assert response.status_code == 200
            data = response.json()
            assert data["access_token"] == "new_access"
            assert data["refresh_token"] == "new_refresh"

    @patch('app.api.routes.auth.decode_token')
    def test_refresh_token_invalid(self, mock_decode_token, client):
        """Test refresh fails with invalid token."""
        mock_decode_token.return_value = None

        response = client.post("/api/v1/auth/refresh", json={
            "refresh_token": "invalid_token"
        })

        assert response.status_code == 401
        assert "Invalid or expired refresh token" in response.json()["detail"]

    @patch('app.api.routes.auth.get_db')
    def test_logout_success(self, mock_get_db, client, mock_db):
        """Test successful logout."""
        mock_get_db.return_value = mock_db
        mock_db.refresh_tokens.delete_one = AsyncMock()

        response = client.post("/api/v1/auth/logout", json={
            "refresh_token": "token_to_revoke"
        })

        assert response.status_code == 200
        assert "Logged out successfully" in response.json()["message"]
