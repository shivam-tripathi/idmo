"""Google Agent Development Kit (ADK) service implementation."""
import json
import asyncio
from typing import AsyncGenerator, Optional, Dict, Any, List
from google.adk import adk
import google.generativeai as genai

from app.config import Settings
from app.schemas import AgentResponse, ChildProfile, SafetyFlags
from app.services.llm_interface import BaseLLMService
from app.services.safety_service import SafetyService
from app.services.character_service import character_service, CharacterService
from app.logger import get_logger

logger = get_logger(__name__)

class GoogleADKService(BaseLLMService):
    """Implementation of LLM service using Google Agent Development Kit."""

    def __init__(self, settings: Settings, safety_service: SafetyService, char_service: Optional[CharacterService] = None):
        self.settings = settings
        self.safety_service = safety_service
        self.character_service = char_service or character_service
        
        # Initialize Google GenAI client
        genai.configure(api_key=settings.google_api_key)
        self.model_name = settings.google_model
        self.assessment_model_name = settings.google_assessment_model
        
        logger.info(f"🚀 Initializing GoogleADKService with model: {self.model_name}")

    async def stream_conversation(
        self,
        child_id: str,
        user_message: str,
        conversation_history: List[Dict[str, str]],
        child_profile: Optional[ChildProfile] = None,
        character_id: Optional[str] = None,
        system_prompt: Optional[str] = None,
    ) -> AsyncGenerator[str, None]:
        """Stream conversation using Google ADK and Gemini."""
        
        # 1. Base Prompt Construction
        if system_prompt is None:
            system_prompt = await self.build_system_prompt(child_profile, character_id)

        # 2. Safety Check (Pre-message)
        safety_check = await self.safety_service.pre_message_check(user_message, child_profile)
        if safety_check.get("block", False):
            yield json.dumps({
                "type": "safety_block",
                "message": safety_check.get("message", "Message blocked for safety"),
                "severity": safety_check.get("severity", "high")
            })
            return

        # Redact PII
        llm_user_message = self.safety_service.redact_pii(user_message)
        
        # 3. Initialize Gemini Model with Structured Output configuration
        # Gemini supports constrained output via response_mime_type and response_schema
        model = genai.GenerativeModel(
            model_name=self.model_name,
            system_instruction=system_prompt,
            generation_config={
                "response_mime_type": "application/json",
                "temperature": self.settings.temperature,
                "max_output_tokens": self.settings.max_tokens,
            }
        )

        # Convert history to Gemini format
        chat_history = []
        for msg in conversation_history:
            role = "user" if msg["role"] == "user" else "model"
            chat_history.append({"role": role, "parts": [msg["content"]]})

        chat = model.start_chat(history=chat_history)

        # 4. Stream response
        try:
            accumulated_text = ""
            # Note: We use the GenAI SDK directly here as ADK's high-level BidiStreaming 
            # often wraps this but requires more boilerplate for simple JSON streaming.
            response = await chat.send_message_async(llm_user_message, stream=True)
            
            async for chunk in response:
                delta = chunk.text
                accumulated_text += delta
                yield json.dumps({
                    "type": "content_delta",
                    "delta": delta,
                    "accumulated": accumulated_text,
                })

            # 5. Parse and Validate
            try:
                # Extract JSON and validate against AgentResponse
                data = json.loads(accumulated_text)
                agent_response = AgentResponse(**data)
                
                # Post-response safety check
                post_safety = await self.safety_service.post_message_check(
                    agent_response.response_text,
                    child_profile
                )
                
                if post_safety.get("requires_parent_notification"):
                    agent_response.safety_flags.requires_parent_notification = True
                
                yield json.dumps({
                    "type": "complete",
                    "response": agent_response.model_dump(mode="json")
                })
                
            except Exception as e:
                logger.error(f"Failed to parse Google ADK response: {e}")
                # Fallback
                yield json.dumps({
                    "type": "parse_error",
                    "message": "Failed to parse structured output",
                    "raw_response": accumulated_text
                })

        except Exception as e:
            logger.exception(f"Error in Google ADK stream: {e}")
            yield json.dumps({
                "type": "error",
                "message": f"Google API error: {str(e)}"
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
        """Non-streaming wrapper."""
        async for chunk in self.stream_conversation(
            child_id, user_message, conversation_history, child_profile, character_id, system_prompt
        ):
            data = json.loads(chunk)
            if data["type"] == "complete":
                return data["response"]
        raise RuntimeError("Failed to get complete response")

    async def build_system_prompt(
        self, 
        child_profile: Optional[ChildProfile],
        character_id: Optional[str] = None
    ) -> str:
        """Reuse Claude's system prompt logic (could be adapted for Gemini's style)."""
        # For parity, we'll start by sharing the same construction logic.
        # We can optimize this later with Gemini-specific prompting techniques.
        from app.services.claude_service import ClaudeService
        temp_service = ClaudeService(self.settings, self.safety_service)
        return await temp_service.build_system_prompt(child_profile, character_id)

    async def run_assessment(
        self,
        child_id: str,
        skill_id: str,
        skill_name: str,
        conversation_context: List[Dict[str, str]],
    ) -> Dict[str, Any]:
        """Run skill assessment using Gemini."""
        # Reuse Claude's prompt but execute on Gemini
        from app.services.claude_service import ClaudeService
        temp_service = ClaudeService(self.settings, self.safety_service)
        prompt = temp_service._load_assessment_prompt()
        
        assessment_input = {
            "skill_to_assess": {"skill_id": skill_id, "skill_name": skill_name},
            "conversation_context": conversation_context[-8:]
        }

        model = genai.GenerativeModel(
            model_name=self.assessment_model_name,
            system_instruction=prompt,
            generation_config={"response_mime_type": "application/json"}
        )

        response = await model.generate_content_async(json.dumps(assessment_input))
        return json.loads(response.text)
