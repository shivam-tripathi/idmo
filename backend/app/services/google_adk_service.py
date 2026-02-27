"""Google GenAI service implementation."""
import json
import asyncio
from typing import AsyncGenerator, Optional, Dict, Any, List
from google import genai
from google.genai import types

from app.config import Settings
from app.schemas import AgentResponse, ChildProfile, SafetyFlags
from app.services.llm_interface import BaseLLMService
from app.services.prompt_library import PromptLibrary
from app.services.safety_service import SafetyService
from app.services.character_service import character_service, CharacterService
from app.services.learning_track_service import learning_track_service
from app.logger import get_logger

logger = get_logger(__name__)

class GoogleADKService(BaseLLMService):
    """Implementation of LLM service using Google GenAI SDK."""

    def __init__(self, settings: Settings, safety_service: SafetyService, char_service: Optional[CharacterService] = None):
        self.settings = settings
        self.safety_service = safety_service
        self.character_service = char_service or character_service
        
        # Initialize Google GenAI client (modern SDK)
        self.client = genai.Client(api_key=settings.google_api_key)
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
        """Stream conversation using Google Gemini."""
        
        # 1. Base Prompt Construction
        if system_prompt is None:
            system_prompt = await self.build_system_prompt(child_profile, character_id)

        # 2. Safety Check
        safety_check = await self.safety_service.pre_message_check(user_message, child_profile)
        if safety_check.get("block", False):
            yield json.dumps({
                "type": "safety_block",
                "message": safety_check.get("message", "Message blocked for safety"),
                "severity": safety_check.get("severity", "high")
            })
            return

        llm_user_message = self.safety_service.redact_pii(user_message)
        
        # Gemini-style history conversion
        contents = []
        for msg in conversation_history:
            role = "user" if msg["role"] == "user" else "model"
            contents.append(types.Content(role=role, parts=[types.Part(text=msg["content"])]))
        
        # Add current user message
        contents.append(types.Content(role="user", parts=[types.Part(text=llm_user_message)]))

        # 3. Stream response
        try:
            accumulated_text = ""
            config = types.GenerateContentConfig(
                system_instruction=system_prompt,
                temperature=self.settings.temperature,
                max_output_tokens=self.settings.max_tokens,
                response_mime_type="application/json",
                automatic_function_calling=types.AutomaticFunctionCallingConfig(disable=True),
            )

            # Use modern SDK streaming
            async for chunk in self.client.aio.models.generate_content_stream(
                model=self.model_name,
                contents=contents,
                config=config,
            ):
                if chunk.text:
                    delta = chunk.text
                    accumulated_text += delta
                    yield json.dumps({
                        "type": "content_delta",
                        "delta": delta,
                        "accumulated": accumulated_text,
                    })

            # 4. Parse and Validate
            logger.info(
                f"Google stream complete, accumulated_text length: {len(accumulated_text)} chars"
            )
            try:
                data = json.loads(accumulated_text, strict=False)
                agent_response = AgentResponse(**data)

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

            except json.JSONDecodeError as e:
                logger.error(
                    f"Failed to parse Google response (JSONDecodeError): {e} at position {e.pos}"
                )
                yield json.dumps({
                    "type": "parse_error",
                    "message": "Failed to parse structured output",
                    "raw_response": accumulated_text
                })
            except Exception as e:
                logger.error(
                    f"Failed to validate Google response: {type(e).__name__}: {e}"
                )
                yield json.dumps({
                    "type": "parse_error",
                    "message": "Failed to parse structured output",
                    "raw_response": accumulated_text
                })

        except Exception as e:
            logger.exception(f"Error in Google stream: {e}")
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
        async for chunk in self.stream_conversation(
            child_id, user_message, conversation_history, child_profile, character_id, system_prompt
        ):
            data = json.loads(chunk)
            if data["type"] == "complete":
                return data["response"]
        raise RuntimeError("Failed to get complete response")

    async def get_completion(
        self,
        messages: List[Dict[str, str]],
        system_prompt: Optional[str] = None,
        max_tokens: Optional[int] = None,
        temperature: Optional[float] = None,
        model: Optional[str] = None,
    ) -> str:
        """Get a non-streaming raw text completion from Google Gemini."""
        resolved_model = model or self.model_name
        contents = []
        for msg in messages:
            role = "user" if msg["role"] == "user" else "model"
            contents.append(types.Content(role=role, parts=[types.Part(text=msg["content"])]))

        config = types.GenerateContentConfig(
            system_instruction=system_prompt,
            temperature=temperature or self.settings.temperature,
            max_output_tokens=max_tokens or self.settings.max_tokens,
            response_mime_type="application/json",
            automatic_function_calling=types.AutomaticFunctionCallingConfig(disable=True),
        )

        logger.info(
            f"get_completion: model={resolved_model}, "
            f"messages={len(messages)}, max_tokens={max_tokens}, "
            f"system_prompt_len={len(system_prompt) if system_prompt else 0}"
        )

        try:
            response = await asyncio.wait_for(
                self.client.aio.models.generate_content(
                    model=resolved_model,
                    contents=contents,
                    config=config,
                ),
                timeout=30.0,
            )
            result = response.text or ""
            logger.info(f"get_completion: response received ({len(result)} chars)")
            return result
        except asyncio.TimeoutError:
            logger.error(f"get_completion: timed out after 30s (model={resolved_model})")
            raise
        except Exception as e:
            logger.error(f"get_completion: failed: {type(e).__name__}: {e}")
            raise

    async def build_system_prompt(
        self, 
        child_profile: Optional[ChildProfile],
        character_id: Optional[str] = None
    ) -> str:
        persona_prompt = None
        if character_id:
            character = await self.character_service.get_by_id(character_id)
            if character:
                persona_prompt = character.persona_prompt
        
        system_prompt = PromptLibrary.build_system_prompt(child_profile, persona_prompt)

        # Layer 2: Academic Objective
        academic_context = None
        child_id = child_profile.child_id if child_profile else None
        if child_id:
            academic_context = await learning_track_service.get_current_academic_context(child_id)

        if academic_context:
            academic_section = "\n## ACADEMIC OBJECTIVE (LAYER 2 — ACTIVE TRACK)\n"
            academic_section += f"Track ID: {academic_context['track_id']}\n"
            academic_section += f"Track Title: {academic_context['track_title']}\n"
            academic_section += f"Objective ID: {academic_context['objective_id']}\n"
            academic_section += f"Objective Title: {academic_context['objective_title']}\n"
            academic_section += f"Concept: {academic_context['concept']}\n"
            academic_section += f"Assessment Criteria: {academic_context['assessment_criteria']}\n"
            academic_section += f"Difficulty: {academic_context['difficulty']}/5\n"
            system_prompt += academic_section

        return system_prompt

    async def run_assessment(
        self,
        child_id: str,
        skill_id: str,
        skill_name: str,
        conversation_context: List[Dict[str, str]],
    ) -> Dict[str, Any]:
        prompt = PromptLibrary.load_assessment_prompt()
        
        assessment_input = {
            "skill_to_assess": {"skill_id": skill_id, "skill_name": skill_name},
            "conversation_context": conversation_context[-8:]
        }

        config = types.GenerateContentConfig(
            system_instruction=prompt,
            response_mime_type="application/json",
            temperature=0.0
        )

        response = await self.client.aio.models.generate_content(
            model=self.assessment_model_name,
            contents=[json.dumps(assessment_input)],
            config=config
        )
        return json.loads(response.text, strict=False)
