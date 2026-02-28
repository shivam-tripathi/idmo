"""Provider-agnostic orchestration service abstractions."""
from __future__ import annotations

import asyncio
from typing import AsyncGenerator, Optional, Dict, Any, List, Protocol

from app.config import Settings
from app.logger import get_logger
from app.schemas import ChildProfile
from app.services.llm_interface import BaseLLMService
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

    async def get_conversation_response_from_audio(
        self,
        session_id: str,
        child_id: str,
        audio_bytes: bytes,
        audio_mime_type: str,
        audio_filename: str | None,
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


class StandardOrchestrationService:
    """Provider-agnostic orchestration adapter."""

    def __init__(
        self, 
        delegate: BaseLLMService,
        settings: Settings, 
        safety_service: SafetyService,
        module_router: ModuleRouterService,
        skill_injector: SkillInjectorService,
        persistence_service: Optional[PersistenceService] = None
    ):
        self._delegate = delegate
        self._module_router = module_router
        self._skill_injector = skill_injector
        self._persistence = persistence_service
        self.settings = settings
        self.safety_service = safety_service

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
            # Heuristics for coordination, preferring persisted turn metadata.
            # Parallelize independent DB queries for better performance
            energy_level, turns_since = await asyncio.gather(
                self._estimate_last_energy(
                    session_id=session_id,
                    child_profile=child_profile,
                    history=conversation_history,
                ),
                self._count_turns_since_injection(
                    session_id=session_id,
                    history=conversation_history,
                ),
            )
            
            # Decide on module routing
            is_thin = self._is_conversation_thin(conversation_history)
            should_route_module = energy_level < 5 or is_thin
            logger.info(
                f"Orchestration: energy={energy_level}, is_thin={is_thin}, "
                f"should_route={should_route_module}, history_len={len(conversation_history)}"
            )
            if should_route_module:
                try:
                    routing_context = await asyncio.wait_for(
                        self._module_router.route_to_module(
                            child_profile=child_profile,
                            energy_level=energy_level,
                            conversation_history=conversation_history
                        ),
                        timeout=20.0,
                    )
                except asyncio.TimeoutError:
                    logger.error("Orchestration: module_router timed out after 20s, skipping")
                    routing_context = None
                
                # Persist module routing decision to session state
                if routing_context and routing_context.get("selected_module") and self._persistence:
                    selected_module = routing_context["selected_module"]
                    module_id = selected_module.get("module_id") or selected_module.get("id")
                    if not module_id:
                        logger.warning(
                            "Module routing returned selected_module without id/module_id; skipping persistence"
                        )
                    else:
                        selected_module = dict(selected_module)
                        selected_module["module_id"] = module_id
                        routing_context["selected_module"] = selected_module
                        logger.info(f"Persisting module routing: {module_id} for session {session_id}")
                        # Update session document
                        await self._persistence.db.sessions.update_one(
                            {"session_id": session_id},
                            {"$set": {"module_context": selected_module}}
                        )
                        # Invalidate session cache
                        if hasattr(self._persistence, '_session_cache'):
                            self._persistence._session_cache.pop(session_id, None)
            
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

    async def _estimate_last_energy(
        self,
        session_id: str,
        child_profile: ChildProfile,
        history: List[Dict[str, str]],
    ) -> int:
        """Estimate energy from persisted metadata, then profile/history fallback."""
        if self._persistence and getattr(self._persistence, "db", None) is not None:
            turns = await self._persistence.db.turns.find({"session_id": session_id}).sort("created_at", -1).limit(1).to_list(1)
            if turns:
                meta_energy = (turns[0].get("meta") or {}).get("energy_level")
                if isinstance(meta_energy, int) and 1 <= meta_energy <= 10:
                    return meta_energy

        if child_profile.energy_history:
            last_energy = child_profile.energy_history[-1]
            if isinstance(last_energy, int) and 1 <= last_energy <= 10:
                return last_energy

        last_user_turn = ""
        for turn in reversed(history):
            if turn.get("role") == "user":
                last_user_turn = (turn.get("content") or "").lower()
                break
        if not last_user_turn:
            return 6
        if any(token in last_user_turn for token in ["idk", "whatever", "tired", "bye", "boring"]):
            return 4
        if len(last_user_turn.split()) >= 12:
            return 8
        return 6

    async def _count_turns_since_injection(self, session_id: str, history: List[Dict[str, str]]) -> int:
        """Count turns since latest injected skill attempt."""
        if self._persistence is not None and getattr(self._persistence, "db", None) is not None:
            turns = await self._persistence.db.turns.find({"session_id": session_id}).sort("created_at", -1).limit(20).to_list(20)
            turns_since = 0
            for turn in turns:
                skill_attempted = (turn.get("meta") or {}).get("skill_attempted")
                if skill_attempted:
                    return turns_since
                turns_since += 1
            return turns_since

        user_turns = [turn for turn in history if turn.get("role") == "user"]
        return min(len(user_turns), 10)

    def _is_conversation_thin(self, history: List[Dict[str, str]]) -> bool:
        """Detect low-substance recent user messages that benefit from a module."""
        if not history:
            return True

        last_user_turn = ""
        for turn in reversed(history):
            if turn.get("role") == "user":
                last_user_turn = (turn.get("content") or "").strip().lower()
                break

        if not last_user_turn:
            return True

        if len(last_user_turn.split()) < 6:
            return True

        low_substance = {"ok", "k", "cool", "idk", "i dont know", "whatever", "yeah"}
        return last_user_turn in low_substance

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

    async def get_conversation_response_from_audio(
        self,
        session_id: str,
        child_id: str,
        audio_bytes: bytes,
        audio_mime_type: str,
        audio_filename: str | None,
        conversation_history: List[Dict[str, str]],
        child_profile: Optional[ChildProfile] = None,
        character_id: Optional[str] = None,
        system_prompt: Optional[str] = None,
    ) -> Dict[str, Any]:
        # Reuse orchestrated prompt construction so module/skill context applies
        if system_prompt is None:
            system_prompt = await self._delegate.build_system_prompt(child_profile, character_id)

        return await self._delegate.get_conversation_response_from_audio(
            child_id=child_id,
            audio_bytes=audio_bytes,
            audio_mime_type=audio_mime_type,
            audio_filename=audio_filename,
            conversation_history=conversation_history,
            child_profile=child_profile,
            character_id=character_id,
            system_prompt=system_prompt,
        )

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


class AnthropicOrchestrationService(StandardOrchestrationService):
    """Backwards compatibility for AnthropicOrchestrationService."""
    def __init__(self, settings, safety_service, module_router, skill_injector, persistence_service=None):
        delegate = ClaudeService(settings, safety_service)
        super().__init__(delegate, settings, safety_service, module_router, skill_injector, persistence_service)


class OpenAIOrchestrationService(StandardOrchestrationService):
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
        delegate = ClaudeService(settings, safety_service)
        super().__init__(delegate, settings, safety_service, module_router, skill_injector, persistence_service)


class PiOrchestrationService(StandardOrchestrationService):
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
        delegate = ClaudeService(settings, safety_service)
        super().__init__(delegate, settings, safety_service, module_router, skill_injector, persistence_service)


def build_orchestration_service(
    settings: Settings,
    safety_service: SafetyService,
    module_router: ModuleRouterService,
    skill_injector: SkillInjectorService,
    persistence_service: Optional[PersistenceService] = None
) -> OrchestrationService:
    """Build orchestration service based on configured backend."""
    backend = settings.orchestration_backend.lower().strip()
    
    # Factory for the LLM Delegate
    if backend == "anthropic":
        delegate = ClaudeService(settings, safety_service)
    elif backend == "google_adk":
        from app.services.google_adk_service import GoogleADKService
        delegate = GoogleADKService(settings, safety_service)
    else:
        # Fallback to Anthropic for now
        logger.warning(f"Unsupported backend {backend}, falling back to Anthropic")
        delegate = ClaudeService(settings, safety_service)

    return StandardOrchestrationService(
        delegate=delegate,
        settings=settings,
        safety_service=safety_service,
        module_router=module_router,
        skill_injector=skill_injector,
        persistence_service=persistence_service
    )
