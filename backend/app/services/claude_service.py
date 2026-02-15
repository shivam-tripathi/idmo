"""Claude Agent SDK service wrapper with streaming support."""

import json
import asyncio
import httpx
from typing import AsyncGenerator, Optional, Dict, Any, List
from anthropic import Anthropic, AsyncAnthropic
import anthropic
from pydantic import ValidationError

from app.config import Settings
from app.schemas import AgentResponse, ChildProfile, SafetyFlags
from app.services.safety_service import SafetyService
from app.services.character_service import character_service, CharacterService
from app.services.learning_track_service import learning_track_service
from app.logger import get_logger

logger = get_logger(__name__)


class ClaudeService:
    """Wrapper for Claude Agent SDK with structured outputs and streaming."""

    def __init__(self, settings: Settings, safety_service: SafetyService, char_service: Optional[CharacterService] = None):
        self.settings = settings
        self.safety_service = safety_service
        self.character_service = char_service or character_service
        
        # Initialize Anthropic client with Ollama support
        client_kwargs = {"api_key": settings.client_api_key}
        
        if settings.use_ollama:
            client_kwargs["base_url"] = settings.ollama_base_url
            logger.info(f"🦙 Initializing ClaudeService with Ollama at {settings.ollama_base_url}")
        else:
            logger.info(f"☁️  Initializing ClaudeService with Anthropic API")
        
        self.client = AsyncAnthropic(**client_kwargs)
        self.max_tokens = settings.max_tokens
        self.temperature = settings.temperature
        
    async def stream_conversation(
        self,
        child_id: str,
        user_message: str,
        conversation_history: List[Dict[str, str]],
        child_profile: Optional[ChildProfile] = None,
        character_id: Optional[str] = None,
        system_prompt: Optional[str] = None,
    ) -> AsyncGenerator[str, None]:
        """Stream conversation response from Claude with structured output.
        
        Args:
            child_id: Unique child identifier
            user_message: Child's message
            conversation_history: Previous messages in format [{"role": "user"/"assistant", "content": "..."}]
            child_profile: Child profile data for personalization
            character_id: Optional ID of the AI character/persona
            system_prompt: Optional system prompt override (defaults to CLAUDE.md)
            
        Yields:
            JSON strings containing AgentResponse chunks or status updates
        """
        logger.info(f"Starting stream_conversation for child_id: {child_id}, character_id: {character_id}")
        
        # Build system prompt
        if system_prompt is None:
            system_prompt = await self.build_system_prompt(child_profile, character_id)
        
        # Pre-tool use safety check (simple for now)
        logger.debug(f"Running pre-message safety check for child_id: {child_id}")
        safety_check = await self.safety_service.pre_message_check(user_message, child_profile)
        if safety_check.get("block", False):
            logger.warning(f"Safety block triggered for child_id: {child_id}: {safety_check.get('message')}")
            # Yield error message
            error_response = {
                "type": "safety_block",
                "message": safety_check.get("message", "Message blocked for safety"),
                "severity": safety_check.get("severity", "high")
            }
            yield json.dumps(error_response)
            return
        
        # Build messages
        messages = conversation_history.copy()
        messages.append({"role": "user", "content": user_message})
        
        # Request structured output via response_format
        # Note: Claude SDK doesn't natively support response_format like OpenAI,
        # so we use prompt engineering + validation
        structured_output_instruction = self._get_structured_output_instruction()
        
        try:
            logger.debug(f"Calling API (model: {self.settings.model_name}, ollama: {self.settings.use_ollama})")
            
            accumulated_text = ""
            
            # Use different streaming approach for Ollama vs Anthropic
            if self.settings.use_ollama:
                # Use Ollama's native chat API for streaming (avoids SDK compatibility issues)
                async for text in self._stream_ollama(system_prompt, messages):
                    accumulated_text += text
                    yield json.dumps({
                        "type": "content_delta",
                        "delta": text,
                        "accumulated": accumulated_text
                    })
            else:
                # Use Anthropic SDK streaming for official API
                async with self.client.messages.stream(
                    model=self.settings.model_name,
                    max_tokens=self.max_tokens,
                    temperature=self.temperature,
                    system=system_prompt,
                    messages=messages,
                ) as stream:
                    async for text in stream.text_stream:
                        accumulated_text += text
                        yield json.dumps({
                            "type": "content_delta",
                            "delta": text,
                            "accumulated": accumulated_text
                        })
            
            logger.debug(f"Stream finished for child_id: {child_id}, parsing response")
            
            # Parse structured output from accumulated text
            try:
                agent_response = self._parse_structured_response(
                    accumulated_text,
                    child_profile
                )
                
                logger.debug(f"Response parsed successfully for child_id: {child_id}")
                
                # Post-tool use safety check
                post_safety = await self.safety_service.post_message_check(
                    agent_response.response_text,
                    child_profile
                )
                
                # Update safety flags
                if post_safety.get("requires_parent_notification"):
                    logger.warning(f"Post-message safety flag triggered for child_id: {child_id}")
                    agent_response.safety_flags.requires_parent_notification = True
                    agent_response.safety_flags.severity = post_safety.get("severity", "low")
                
                # Yield complete structured response
                yield json.dumps({
                    "type": "complete",
                    "response": agent_response.model_dump(mode="json")
                })
                
            except ValidationError as e:
                logger.error(f"Validation error parsing response for child_id {child_id}: {str(e)}")
                # Fallback response if parsing fails
                yield json.dumps({
                    "type": "parse_error",
                    "message": "Failed to parse structured output",
                    "error": str(e),
                    "raw_response": accumulated_text
                    })
                
        except anthropic.APIError as e:
            logger.error(f"Anthropic API error for child_id {child_id}: {str(e)}")
            yield json.dumps({
                "type": "error",
                "message": f"Claude API error: {str(e)}",
                "error_type": "api_error"
            })
        except Exception as e:
            logger.exception(f"Unexpected error in stream_conversation for child_id {child_id}")
            yield json.dumps({
                "type": "error",
                "message": f"Unexpected error: {str(e)}",
                "error_type": "internal_error"
            })

    async def get_conversation_response(
        self,
        child_id: str,
        user_message: str,
        conversation_history: List[Dict[str, str]],
        child_profile: Optional[ChildProfile] = None,
        character_id: Optional[str] = None,
        system_prompt: Optional[str] = None,
    ) -> Dict[str, Any]:
        """Return the final structured response (non-stream)."""
        async for chunk in self.stream_conversation(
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
    
    async def build_system_prompt(
        self, 
        child_profile: Optional[ChildProfile],
        character_id: Optional[str] = None
    ) -> str:
        """Build system prompt from character persona, engine rules, and child profile."""
        
        # 1. Character Persona (The "Who")
        persona_section = ""
        if character_id:
            character = await self.character_service.get_by_id(character_id)
            if character:
                persona_section = f"## YOUR PERSONA\n{character.persona_prompt}\n"
        
        if not persona_section:
            persona_section = "## YOUR PERSONA\nYou are a friendly and curious AI companion for children."

        # 2. Engine Rules (The "How")
        engine_rules = """
## ENGINE RULES
1. Keep responses to 1-3 sentences maximum.
2. Use simple vocabulary (6-10 year old level).
3. NEVER lecture or sound like a teacher.
4. Respond to the child's actual message with genuine interest.
5. You MUST invisibly coach the skills assigned below.

## STRUCTURED OUTPUT
You MUST respond ONLY with JSON in this exact format:
{
  "response_text": "Your message to the child here",
  "skill_attempted": {
    "skill_id": "skill_id_here",
    "skill_name": "Skill Name",
    "context": "How you embedded it naturally",
    "confidence": 0.75
  },
  "energy_level": 7,
  "should_assess": false,
  "mode": "free_conversation",
  "confidence": 0.9,
  "active_skills": ["skill_id_1", "skill_id_2"],
  "academic_assessment": {
    "track_id": "track_id",
    "objective_id": "objective_id",
    "is_correct": true,
    "partial_credit": 0.0,
    "confidence": 0.85,
    "evidence": "Evidence from response",
    "misconception": null
  }
}

Note: academic_assessment is OPTIONAL and only included when a track is active."""

        # 3. Skill & Child Context (The "What")
        context_section = "\n\n## CHILD CONTEXT\n"
        child_id = None
        if child_profile:
            child_id = child_profile.child_id
            context_section += f"- Age: {child_profile.age}\n"
            if child_profile.interests:
                context_section += f"- Interests: {', '.join(child_profile.interests)}\n"

            # Layer 1: Cognitive Skills (Always On)
            if child_profile.active_skills:
                context_section += "\n## COGNITIVE SKILLS (LAYER 1 — ALWAYS ON)\n"
                context_section += f"Coach these invisibly: {', '.join(child_profile.active_skills)}\n"
                context_section += "Signal observations in `skill_attempted`.\n"
        else:
            context_section += "- Age: 8 (Default)\n"

        # Layer 2: Academic Objective (Active Track)
        academic_context = None
        if child_id:
            academic_context = await learning_track_service.get_current_academic_context(child_id)

        if academic_context:
            context_section += "\n## ACADEMIC OBJECTIVE (LAYER 2 — ACTIVE TRACK)\n"
            context_section += f"Track: {academic_context['track_title']}\n"
            context_section += f"Current Objective: {academic_context['objective_title']}\n"
            context_section += f"Concept: {academic_context['concept']}\n"
            context_section += f"Assessment Criteria: {academic_context['assessment_criteria']}\n"
            context_section += f"Difficulty: {academic_context['difficulty']}/5\n"
            if academic_context.get('hints'):
                context_section += f"Hints: {', '.join(academic_context['hints'])}\n"
            context_section += f"Progress: {academic_context['attempts']} attempts, {academic_context['correct_attempts']}/{academic_context['needed_correct']} to master\n\n"
            context_section += "Weave this concept into conversation naturally.\n"
            context_section += "Signal correctness in `academic_assessment`.\n"

        return f"{persona_section}\n{engine_rules}\n{context_section}"
    
    def _get_structured_output_instruction(self) -> str:
        """Get instruction for structured output format."""
        return "\n\nIMPORTANT: Respond ONLY with valid JSON matching the AgentResponse schema."
    
    async def _stream_ollama(
        self,
        system_prompt: str,
        messages: List[Dict[str, str]]
    ) -> AsyncGenerator[str, None]:
        """Stream from Ollama's native chat API.
        
        This bypasses the Anthropic SDK's streaming which has compatibility issues
        with Ollama's response format.
        """
        url = f"{self.settings.ollama_base_url}/api/chat"
        
        # Convert messages to Ollama format
        ollama_messages = []
        if system_prompt:
            ollama_messages.append({"role": "system", "content": system_prompt})
        ollama_messages.extend(messages)
        
        payload = {
            "model": self.settings.ollama_model,
            "messages": ollama_messages,
            "stream": True,
            "options": {
                "temperature": self.temperature,
                "num_predict": self.max_tokens,
            }
        }
        
        async with httpx.AsyncClient(timeout=120.0) as client:
            async with client.stream("POST", url, json=payload) as response:
                response.raise_for_status()
                async for line in response.aiter_lines():
                    if line:
                        try:
                            data = json.loads(line)
                            if "message" in data and "content" in data["message"]:
                                content = data["message"]["content"]
                                if content:
                                    yield content
                        except json.JSONDecodeError:
                            continue
    
    def _parse_structured_response(
        self,
        response_text: str,
        child_profile: Optional[ChildProfile]
    ) -> AgentResponse:
        """Parse Claude response into structured AgentResponse.
        
        Tries to extract JSON from response. Falls back to creating
        a basic structured response if parsing fails.
        """
        # Try to find JSON in response
        start = response_text.find('{')
        end = response_text.rfind('}') + 1
        
        if start >= 0 and end > start:
            json_str = response_text[start:end]
            try:
                data = json.loads(json_str)
                return AgentResponse(**data)
            except (json.JSONDecodeError, ValidationError):
                pass
        
        # Fallback: create basic response
        return AgentResponse(
            response_text=response_text,
            energy_level=5,
            should_assess=False,
            safety_flags=SafetyFlags(),
            mode="free_conversation",
            confidence=0.5,
            active_skills=child_profile.active_skills if child_profile else []
        )
    
    async def run_assessment(
        self,
        child_id: str,
        skill_id: str,
        skill_name: str,
        conversation_context: List[Dict[str, str]],
    ) -> Dict[str, Any]:
        """Run async assessment using assessment subagent.

        This is a non-blocking assessment that evaluates skill demonstration.

        Note: This is a placeholder that returns a mock response.
        The actual assessment implementation is in AssessmentService.
        """
        return {
            "skill_id": skill_id,
            "skill_name": skill_name,
            "demonstrated": True,
            "confidence": 0.75,
            "evidence": "Child showed understanding in conversation",
            "should_update_ledger": True
        }

    async def route_to_module(
        self,
        child_profile: ChildProfile,
        energy_level: int,
        recent_topics: List[str],
    ) -> Optional[str]:
        """Use module router subagent to select prepared module.

        Returns:
            Module ID if a good match is found, None for free conversation

        Note: This is a placeholder. The actual implementation is in ModuleRouterService.
        """
        return None

    async def inject_skill(
        self,
        current_message: str,
        skill_id: str,
        child_profile: ChildProfile,
        conversation_history: List[Dict[str, str]],
    ) -> str:
        """Use skill injector subagent to naturally inject a skill.

        Returns:
            Modified message with skill naturally embedded

        Note: This is a placeholder. The actual implementation is in SkillInjectorService.
        """
        return current_message
