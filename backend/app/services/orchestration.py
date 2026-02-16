"""Provider-agnostic orchestration service abstractions."""
from __future__ import annotations

from typing import AsyncGenerator, Optional, Dict, Any, List, Protocol

from app.config import Settings
from app.logger import get_logger
from app.schemas import ChildProfile
from app.services.claude_service import ClaudeService
from app.services.safety_service import SafetyService
from app.services.persistence_service import PersistenceService
from app.services.module_router_service import ModuleRouterService
from app.services.skill_injector_service import SkillInjectorService

logger = get_logger(__name__)


class OrchestrationService(Protocol):
    """Minimal orchestration contract used by API routes and WebSocket handlers."""

    async def stream_conversation(
        self,
        session_id: str,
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
        session_id: str,
        child_id: str,
        user_message: str,
        conversation_history: List[Dict[str, str]],
        child_profile: Optional[ChildProfile] = None,
        character_id: Optional[str] = None,
        system_prompt: Optional[str] = None,
    ) -> Dict[str, Any]:
        ...

    async def run_assessment(
        self,
        child_id: str,
        skill_id: str,
        skill_name: str,
        conversation_context: List[Dict[str, str]],
    ) -> Dict[str, Any]:
        ...


class AnthropicOrchestrationService:
    """Anthropic-backed orchestration adapter."""

    def __init__(
        self, 
        settings: Settings, 
        safety_service: SafetyService,
        module_router: ModuleRouterService,
        skill_injector: SkillInjectorService,
        persistence_service: Optional[PersistenceService] = None
    ):
        self._delegate = ClaudeService(settings, safety_service)
        self._module_router = module_router
        self._skill_injector = skill_injector
        self._persistence = persistence_service

    async def stream_conversation(
        self,
        session_id: str,
        child_id: str,
        user_message: str,
        conversation_history: List[Dict[str, str]],
        child_profile: Optional[ChildProfile] = None,
        character_id: Optional[str] = None,
        system_prompt: Optional[str] = None,
    ) -> AsyncGenerator[str, None]:
        # 1. Orchestration Analysis
        routing_context = None
        injection_context = None
        
        if child_profile:
            # Heuristics for coordination
            energy_level = self._estimate_last_energy(conversation_history)
            turns_since = self._count_turns_since_injection(conversation_history)
            
            # Decide on module routing
            if energy_level < 5:
                routing_context = await self._module_router.route_to_module(
                    child_profile=child_profile,
                    energy_level=energy_level,
                    conversation_history=conversation_history
                )
                
                # Persist module routing decision to session state
                if routing_context and routing_context.get("selected_module") and self._persistence:
                    module_id = routing_context["selected_module"]["module_id"]
                    logger.info(f"Persisting module routing: {module_id} for session {session_id}")
                    # Update session document
                    await self._persistence.db.sessions.update_one(
                        {"session_id": session_id},
                        {"$set": {"module_context": routing_context["selected_module"]}}
                    )
            
            # Decide on skill injection (only if not routing)
            if not routing_context and turns_since >= 3:
                # Pick a skill to target (simple for now: pick first active)
                target_skill_id = child_profile.active_skills[0] if child_profile.active_skills else "causal_reasoning"
                
                # Use 'decide-only' select_injection for pre-response goal setting
                injection_context = await self._skill_injector.select_injection(
                    skill_id=target_skill_id,
                    skill_name=target_skill_id.replace("_", " ").title(),
                    skill_description="Coaching cognitive skills",
                    child_profile=child_profile,
                    conversation_history=conversation_history,
                    energy_level=energy_level,
                    turns_since_last_injection=turns_since
                )

        # 2. Build Orchestrated System Prompt
        if system_prompt is None:
            # Get base prompt from delegate
            system_prompt = await self._delegate.build_system_prompt(child_profile, character_id)
            
            if routing_context:
                module = routing_context.get("selected_module", {})
                system_prompt += f"\n\n## ACTIVE MODULE\n{module.get('title')}: {routing_context.get('bridge_text')}"
                system_prompt += f"\nGoal: Transition the child into this module naturally."

            if injection_context:
                system_prompt += f"\n\n## COACHING OBJECTIVE\n"
                system_prompt += f"Skill: {injection_context.get('skill_name')}\n"
                system_prompt += f"Objective: {injection_context.get('expected_demonstration')}\n"
                system_prompt += f"Strategy Template: {injection_context.get('prompt_template')}\n"
                system_prompt += f"Instruction: Naturally weave this skill-building element into your response."

        # 3. Delegate to brain with orchestration context
        async for chunk in self._delegate.stream_conversation(
            child_id=child_id,
            user_message=user_message,
            conversation_history=conversation_history,
            child_profile=child_profile,
            character_id=character_id,
            system_prompt=system_prompt,
        ):
            yield chunk

    def _estimate_last_energy(self, history: List[Dict[str, str]]) -> int:
        """Heuristic energy estimation from history."""
        # TODO: Pull from previous turn metadata if available
        return 7 # Default to healthy energy

    def _count_turns_since_injection(self, history: List[Dict[str, str]]) -> int:
        """Heuristic turn counting."""
        # TODO: Pull from persisted turn metadata
        return 5 # Default to allowing injection

    async def get_conversation_response(
        self,
        session_id: str,
        child_id: str,
        user_message: str,
        conversation_history: List[Dict[str, str]],
        child_profile: Optional[ChildProfile] = None,
        character_id: Optional[str] = None,
        system_prompt: Optional[str] = None,
    ) -> Dict[str, Any]:
        import json
        async for chunk in self.stream_conversation(
            session_id=session_id,
            child_id=child_id,
            user_message=user_message,
            conversation_history=conversation_history,
            child_profile=child_profile,
            character_id=character_id,
            system_prompt=system_prompt,
        ):
            data = json.loads(chunk)
            if data.get("type") == "complete":
                return data.get("response", {})
            if data.get("type") in ("error", "safety_block", "parse_error"):
                raise RuntimeError(data.get("message", "Conversation failed"))
        raise RuntimeError("No complete response received")

    async def run_assessment(
        self,
        child_id: str,
        skill_id: str,
        skill_name: str,
        conversation_context: List[Dict[str, str]],
    ) -> Dict[str, Any]:
        return await self._delegate.run_assessment(
            child_id=child_id,
            skill_id=skill_id,
            skill_name=skill_name,
            conversation_context=conversation_context,
        )


class OpenAIOrchestrationService(AnthropicOrchestrationService):
    """Placeholder OpenAI orchestration adapter."""

    def __init__(
        self, 
        settings: Settings, 
        safety_service: SafetyService,
        module_router: ModuleRouterService,
        skill_injector: SkillInjectorService,
        persistence_service: Optional[PersistenceService] = None
    ):
        logger.warning(
            "orchestration_backend=openai currently reuses AnthropicOrchestrationService adapter."
        )
        super().__init__(settings, safety_service, module_router, skill_injector, persistence_service)


class PiOrchestrationService(AnthropicOrchestrationService):
    """Placeholder pi-agent orchestration adapter."""

    def __init__(
        self, 
        settings: Settings, 
        safety_service: SafetyService,
        module_router: ModuleRouterService,
        skill_injector: SkillInjectorService,
        persistence_service: Optional[PersistenceService] = None
    ):
        logger.warning(
            "orchestration_backend=pi currently reuses AnthropicOrchestrationService adapter."
        )
        super().__init__(settings, safety_service, module_router, skill_injector, persistence_service)


def build_orchestration_service(
    settings: Settings,
    safety_service: SafetyService,
    module_router: ModuleRouterService,
    skill_injector: SkillInjectorService,
    persistence_service: Optional[PersistenceService] = None
) -> OrchestrationService:
    """Build orchestration service based on configured backend."""
    backend = settings.orchestration_backend.lower().strip()
    if backend == "anthropic":
        return AnthropicOrchestrationService(settings, safety_service, module_router, skill_injector, persistence_service)
    if backend == "openai":
        return OpenAIOrchestrationService(settings, safety_service, module_router, skill_injector, persistence_service)
    if backend == "pi":
        return PiOrchestrationService(settings, safety_service, module_router, skill_injector, persistence_service)
    raise ValueError(f"Unsupported orchestration backend: {backend}")
