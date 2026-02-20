"""Unit tests for AuthService."""
import pytest
from datetime import datetime, timedelta
from unittest.mock import patch, MagicMock
from jose import jwt

from app.services.auth_service import (
    hash_password,
    verify_password,
    verify_google_token,
    create_access_token,
    create_refresh_token,
    decode_token,
)
from app.config import get_settings


class TestPasswordHashing:
    """Test password hashing and verification."""

    @patch('app.services.auth_service._pwd_ctx')
    def test_hash_password_returns_string(self, mock_pwd_ctx):
        """hash_password should return a string."""
        mock_pwd_ctx.hash.return_value = "hashed_password"
        hashed = hash_password("testpassword")
        assert isinstance(hashed, str)
        assert len(hashed) > 0
        assert hashed == "hashed_password"

    @patch('app.services.auth_service._pwd_ctx')
    def test_verify_password_correct(self, mock_pwd_ctx):
        """verify_password should return True for correct password."""
        mock_pwd_ctx.verify.return_value = True
        result = verify_password("testpassword", "hashed_password")
        assert result is True

    @patch('app.services.auth_service._pwd_ctx')
    def test_verify_password_incorrect(self, mock_pwd_ctx):
        """verify_password should return False for incorrect password."""
        mock_pwd_ctx.verify.return_value = False
        result = verify_password("wrongpassword", "hashed_password")
        assert result is False

    def test_password_hashing_integration_smoke(self):
        """Integration test using real passlib (no mocks) to ensure it works."""
        password = "RealPassword123!"
        hashed = hash_password(password)
        assert isinstance(hashed, str)
        assert len(hashed) > 0
        assert hashed != password
        
        # Should verify correctly
        assert verify_password(password, hashed) is True
        # Should fail for wrong password
        assert verify_password("WrongPassword", hashed) is False


class TestGoogleTokenVerification:
    """Test Google OAuth token verification."""

    @patch('app.services.auth_service.id_token.verify_oauth2_token')
    @patch('app.services.auth_service.get_settings')
    def test_verify_google_token_success(self, mock_get_settings, mock_verify):
        """verify_google_token should return token info on success."""
        mock_settings = MagicMock()
        mock_settings.google_client_id = "test_client_id"
        mock_get_settings.return_value = mock_settings

        mock_verify.return_value = {"sub": "user123", "email": "test@example.com"}

        result = verify_google_token("valid_token")
        assert result == {"sub": "user123", "email": "test@example.com"}
        mock_verify.assert_called_once()

    @patch('app.services.auth_service.get_settings')
    def test_verify_google_token_no_client_id(self, mock_get_settings):
        """verify_google_token should return None if no client ID configured."""
        mock_settings = MagicMock()
        mock_settings.google_client_id = None
        mock_get_settings.return_value = mock_settings

        result = verify_google_token("token")
        assert result is None

    @patch('app.services.auth_service.id_token.verify_oauth2_token')
    @patch('app.services.auth_service.get_settings')
    def test_verify_google_token_exception(self, mock_get_settings, mock_verify):
        """verify_google_token should return None on verification exception."""
        mock_settings = MagicMock()
        mock_settings.google_client_id = "test_client_id"
        mock_get_settings.return_value = mock_settings

        mock_verify.side_effect = Exception("Invalid token")

        result = verify_google_token("invalid_token")
        assert result is None


class TestJWTTokenManagement:
    """Test JWT token creation and decoding."""

    @patch('app.services.auth_service.get_settings')
    def test_create_access_token(self, mock_get_settings):
        """create_access_token should create valid JWT with correct payload."""
        mock_settings = MagicMock()
        mock_settings.access_token_expire_minutes = 30
        mock_settings.jwt_secret = "test_secret"
        mock_settings.jwt_algorithm = "HS256"
        mock_get_settings.return_value = mock_settings

        token = create_access_token("parent123", is_admin=True)

        # Decode and verify payload
        payload = jwt.decode(token, "test_secret", algorithms=["HS256"])
        assert payload["sub"] == "parent123"
        assert payload["type"] == "access"
        assert payload["is_admin"] is True
        assert "exp" in payload

    @patch('app.services.auth_service.get_settings')
    def test_create_refresh_token(self, mock_get_settings):
        """create_refresh_token should create valid JWT with refresh type."""
        mock_settings = MagicMock()
        mock_settings.refresh_token_expire_days = 7
        mock_settings.jwt_secret = "test_secret"
        mock_settings.jwt_algorithm = "HS256"
        mock_get_settings.return_value = mock_settings

        token = create_refresh_token("parent123")

        payload = jwt.decode(token, "test_secret", algorithms=["HS256"])
        assert payload["sub"] == "parent123"
        assert payload["type"] == "refresh"
        assert "exp" in payload

    @patch('app.services.auth_service.get_settings')
    def test_decode_token_valid(self, mock_get_settings):
        """decode_token should decode valid tokens."""
        mock_settings = MagicMock()
        mock_settings.jwt_secret = "test_secret"
        mock_settings.jwt_algorithm = "HS256"
        mock_get_settings.return_value = mock_settings

        # Create a token first
        token = jwt.encode(
            {"sub": "user123", "type": "access"},
            "test_secret",
            algorithm="HS256"
        )

        payload = decode_token(token)
        assert payload["sub"] == "user123"
        assert payload["type"] == "access"

    @patch('app.services.auth_service.get_settings')
    def test_decode_token_invalid(self, mock_get_settings):
        """decode_token should return None for invalid tokens."""
        mock_settings = MagicMock()
        mock_settings.jwt_secret = "test_secret"
        mock_settings.jwt_algorithm = "HS256"
        mock_get_settings.return_value = mock_settings

        # Invalid token
        payload = decode_token("invalid.jwt.token")
        assert payload is None

    @patch('app.services.auth_service.get_settings')
    def test_decode_token_wrong_secret(self, mock_get_settings):
        """decode_token should return None for tokens with wrong secret."""
        mock_settings = MagicMock()
        mock_settings.jwt_secret = "wrong_secret"
        mock_settings.jwt_algorithm = "HS256"
        mock_get_settings.return_value = mock_settings

        # Token created with different secret
        token = jwt.encode(
            {"sub": "user123"},
            "correct_secret",
            algorithm="HS256"
        )

        payload = decode_token(token)
        assert payload is None
