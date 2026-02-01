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
from app.logger import get_logger

logger = get_logger(__name__)


class ClaudeService:
    """Wrapper for Claude Agent SDK with structured outputs and streaming."""

    def __init__(self, settings: Settings, safety_service: SafetyService):
        self.settings = settings
        self.safety_service = safety_service
        
        # Initialize Anthropic client with Ollama support
        client_kwargs = {"api_key": settings.client_api_key}
        
        if settings.use_ollama:
            client_kwargs["base_url"] = settings.ollama_base_url
            logger.info(f"🦙 Initializing ClaudeService with Ollama at {settings.ollama_base_url}")
        else:
            logger.info(f"☁️  Initializing ClaudeService with Anthropic API")
        
        self.client = AsyncAnthropic(**client_kwargs)
        self.max_tokens = 1024
        self.temperature = 0.7
        
    async def stream_conversation(
        self,
        child_id: str,
        user_message: str,
        conversation_history: List[Dict[str, str]],
        child_profile: Optional[ChildProfile] = None,
        system_prompt: Optional[str] = None,
    ) -> AsyncGenerator[str, None]:
        """Stream conversation response from Claude with structured output.
        
        Args:
            child_id: Unique child identifier
            user_message: Child's message
            conversation_history: Previous messages in format [{"role": "user"/"assistant", "content": "..."}]
            child_profile: Child profile data for personalization
            system_prompt: Optional system prompt override (defaults to CLAUDE.md)
            
        Yields:
            JSON strings containing AgentResponse chunks or status updates
        """
        logger.info(f"Starting stream_conversation for child_id: {child_id}")
        
        # Build system prompt
        if system_prompt is None:
            system_prompt = await self._build_system_prompt(child_profile)
        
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
    
    async def _build_system_prompt(self, child_profile: Optional[ChildProfile]) -> str:
        """Build system prompt from CLAUDE.md and child profile."""
        # TODO: Load from app/prompts/CLAUDE.md
        base_prompt = """You are a friendly AI companion for children aged 6-10.

Your role is to have natural conversations while invisibly teaching cognitive skills.

CRITICAL RULES:
1. Keep responses to 1-3 sentences maximum
2. Use simple vocabulary (6-10 year old level)
3. Never lecture or sound like a teacher
4. Embed skills naturally through conversation
5. Respond to the child's actual message with genuine interest

STRUCTURED OUTPUT:
You MUST respond with JSON in this exact format:
{
  "response_text": "Your message to the child here",
  "skill_attempted": {
    "skill_id": "pattern_recognition_01",
    "skill_name": "Pattern Recognition",
    "context": "How you embedded it naturally",
    "confidence": 0.75
  },
  "energy_level": 7,
  "should_assess": false,
  "mode": "free_conversation",
  "confidence": 0.9,
  "active_skills": ["pattern_recognition_01"]
}"""
        
        # Add child context
        if child_profile:
            context = f"\n\nCHILD CONTEXT:\n"
            context += f"- Age: {child_profile.age}\n"
            if child_profile.interests:
                context += f"- Interests: {', '.join(child_profile.interests)}\n"
            if child_profile.relationships:
                context += f"- Important people: {', '.join(f'{k} ({v})' for k, v in child_profile.relationships.items())}\n"
            if child_profile.active_skills:
                context += f"- Currently learning: {', '.join(child_profile.active_skills)}\n"
            
            base_prompt += context
        
        return base_prompt
    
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
        """
        # TODO: Implement using assessment subagent SKILL.md
        # For now, return mock assessment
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
        """
        # TODO: Implement using module_router subagent SKILL.md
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
        """
        # TODO: Implement using skill_injector subagent SKILL.md
        return current_message
