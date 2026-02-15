"""Provider-agnostic orchestration service abstractions."""
from __future__ import annotations

from typing import AsyncGenerator, Optional, Dict, Any, List, Protocol

from app.config import Settings
from app.logger import get_logger
from app.schemas import ChildProfile
from app.services.claude_service import ClaudeService
from app.services.safety_service import SafetyService

logger = get_logger(__name__)


class OrchestrationService(Protocol):
    """Minimal orchestration contract used by API routes and WebSocket handlers."""

    async def stream_conversation(
        self,
        child_id: str,
        user_message: str,
        conversation_history: List[Dict[str, str]],
        child_profile: Optional[ChildProfile] = None,
        character_id: Optional[str] = None,
        system_prompt: Optional[str] = None,
    ) -> AsyncGenerator[str, None]:
        ...

    async def get_conversation_response(
        self,
        child_id: str,
        user_message: str,
        conversation_history: List[Dict[str, str]],
        child_profile: Optional[ChildProfile] = None,
        character_id: Optional[str] = None,
        system_prompt: Optional[str] = None,
    ) -> Dict[str, Any]:
        ...


class AnthropicOrchestrationService:
    """Anthropic-backed orchestration adapter."""

    def __init__(self, settings: Settings, safety_service: SafetyService):
        self._delegate = ClaudeService(settings, safety_service)

    async def stream_conversation(
        self,
        child_id: str,
        user_message: str,
        conversation_history: List[Dict[str, str]],
        child_profile: Optional[ChildProfile] = None,
        character_id: Optional[str] = None,
        system_prompt: Optional[str] = None,
    ) -> AsyncGenerator[str, None]:
        async for chunk in self._delegate.stream_conversation(
            child_id=child_id,
            user_message=user_message,
            conversation_history=conversation_history,
            child_profile=child_profile,
            character_id=character_id,
            system_prompt=system_prompt,
        ):
            yield chunk

    async def get_conversation_response(
        self,
        child_id: str,
        user_message: str,
        conversation_history: List[Dict[str, str]],
        child_profile: Optional[ChildProfile] = None,
        character_id: Optional[str] = None,
        system_prompt: Optional[str] = None,
    ) -> Dict[str, Any]:
        return await self._delegate.get_conversation_response(
            child_id=child_id,
            user_message=user_message,
            conversation_history=conversation_history,
            child_profile=child_profile,
            character_id=character_id,
            system_prompt=system_prompt,
        )


class OpenAIOrchestrationService(AnthropicOrchestrationService):
    """Placeholder OpenAI orchestration adapter."""

    def __init__(self, settings: Settings, safety_service: SafetyService):
        logger.warning(
            "orchestration_backend=openai currently reuses AnthropicOrchestrationService adapter."
        )
        super().__init__(settings, safety_service)


class PiOrchestrationService(AnthropicOrchestrationService):
    """Placeholder pi-agent orchestration adapter."""

    def __init__(self, settings: Settings, safety_service: SafetyService):
        logger.warning(
            "orchestration_backend=pi currently reuses AnthropicOrchestrationService adapter."
        )
        super().__init__(settings, safety_service)


def build_orchestration_service(
    settings: Settings,
    safety_service: SafetyService,
) -> OrchestrationService:
    """Build orchestration service based on configured backend."""
    backend = settings.orchestration_backend.lower().strip()
    if backend == "anthropic":
        return AnthropicOrchestrationService(settings, safety_service)
    if backend == "openai":
        return OpenAIOrchestrationService(settings, safety_service)
    if backend == "pi":
        return PiOrchestrationService(settings, safety_service)
    raise ValueError(f"Unsupported orchestration backend: {backend}")
