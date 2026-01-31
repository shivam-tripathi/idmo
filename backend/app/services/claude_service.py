"""Claude Agent SDK service wrapper with streaming support."""

import json
import asyncio
from typing import AsyncGenerator, Optional, Dict, Any, List
from anthropic import Anthropic, AsyncAnthropic
import anthropic
from pydantic import ValidationError

from app.config import Settings
from app.schemas import AgentResponse, ChildProfile
from app.services.safety_service import SafetyService


class ClaudeService:
    """Wrapper for Claude Agent SDK with structured outputs and streaming."""

    def __init__(self, settings: Settings, safety_service: SafetyService):
        self.settings = settings
        self.safety_service = safety_service
        
        # Initialize Anthropic client with Ollama support
        client_kwargs = {"api_key": settings.client_api_key}
        
        if settings.use_ollama:
            client_kwargs["base_url"] = settings.ollama_base_url
            print(f"🦙 Using Ollama at {settings.ollama_base_url} with model {settings.ollama_model}")
        else:
            print(f"☁️  Using Anthropic API with model {settings.anthropic_model}")
        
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
        # Build system prompt
        if system_prompt is None:
            system_prompt = await self._build_system_prompt(child_profile)
        
        # Pre-tool use safety check (simple for now)
        safety_check = await self.safety_service.pre_message_check(user_message, child_profile)
        if safety_check.get("block", False):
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
            # Stream from Claude API
            async with self.client.messages.stream(
                model=self.settings.model_name,
                max_tokens=self.max_tokens,
                temperature=self.temperature,
                system=system_prompt,
                messages=messages,
            ) as stream:
                accumulated_text = ""
                
                async for text in stream.text_stream:
                    accumulated_text += text
                    # Yield content delta for real-time display
                    yield json.dumps({
                        "type": "content_delta",
                        "delta": text,
                        "accumulated": accumulated_text
                    })
                
                # Get final message
                final_message = await stream.get_final_message()
                full_response = final_message.content[0].text
                
                # Parse structured output
                try:
                    agent_response = self._parse_structured_response(
                        full_response,
                        child_profile
                    )
                    
                    # Post-tool use safety check
                    post_safety = await self.safety_service.post_message_check(
                        agent_response.response_text,
                        child_profile
                    )
                    
                    # Update safety flags
                    if post_safety.get("requires_parent_notification"):
                        agent_response.safety_flags.requires_parent_notification = True
                        agent_response.safety_flags.severity = post_safety.get("severity", "low")
                    
                    # Yield complete structured response
                    yield json.dumps({
                        "type": "complete",
                        "response": agent_response.model_dump(mode="json")
                    })
                    
                except ValidationError as e:
                    # Fallback response if parsing fails
                    yield json.dumps({
                        "type": "parse_error",
                        "message": "Failed to parse structured output",
                        "error": str(e),
                        "raw_response": full_response
                    })
                
        except anthropic.APIError as e:
            yield json.dumps({
                "type": "error",
                "message": f"Claude API error: {str(e)}",
                "error_type": "api_error"
            })
        except Exception as e:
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
