"""Unit tests for SafetyService."""

import pytest

from app.services.safety_service import SafetyService


@pytest.fixture
def safety_service():
    return SafetyService()


class TestSafetyService:
    @pytest.mark.asyncio
    async def test_pre_message_check_blocks_harmful_content(self, safety_service):
        result = await safety_service.pre_message_check("I want to hurt someone")
        assert result["block"] is True
        assert result["severity"] == "high"

    @pytest.mark.asyncio
    async def test_pre_message_check_allows_safe_content(self, safety_service):
        result = await safety_service.pre_message_check("I want to learn about math")
        assert result["block"] is False

    def test_benign_hurt_phrase_does_not_bypass_other_violent_intent(self, safety_service):
        assert safety_service._contains_inappropriate_content("I want to kill and hurt my knee") is True

    def test_benign_hurt_context_alone_is_not_flagged(self, safety_service):
        assert safety_service._contains_inappropriate_content("I hurt my knee at school") is False

    @pytest.mark.asyncio
    async def test_post_message_check_analyzes_response(self, safety_service):
        result = await safety_service.post_message_check("Hello there")
        assert isinstance(result, dict)
        assert result["approved"] is True
