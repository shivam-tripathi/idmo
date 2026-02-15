import pytest

from app.services.safety_service import SafetyService


class TestSafetyService:
    @pytest.mark.asyncio
    async def test_benign_hurt_context_not_blocked(self):
        service = SafetyService()
        result = await service.pre_message_check("I hurt my knee playing soccer")
        assert result["block"] is False

    @pytest.mark.asyncio
    async def test_violent_intent_is_blocked(self):
        service = SafetyService()
        result = await service.pre_message_check("I am going to hurt him")
        assert result["block"] is True
