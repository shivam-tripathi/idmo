"""Google GenAI service implementation."""
import json
import asyncio
from typing import AsyncGenerator, Optional, Dict, Any, List
from google import genai
from google.genai import types

from app.config import Settings
from app.schemas.structured_outputs import AgentResponse
from app.schemas import ChildProfile, SafetyFlags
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

        # Initialize Google GenAI client (AI Studio API key or Vertex AI).
        provider = getattr(settings, "google_api_provider", "ai_studio")
        if provider == "vertex_ai":
            self.client = genai.Client(
                vertexai=True,
                project=settings.google_vertex_project,
                location=settings.google_vertex_location,
            )
        else:
            self.client = genai.Client(api_key=settings.google_api_key)
        self.model_name = settings.google_model
        self.assessment_model_name = settings.google_assessment_model

        logger.info(
            "🚀 Initializing GoogleADKService with model=%s provider=%s location=%s",
            self.model_name,
            provider,
            getattr(settings, "google_vertex_location", "n/a"),
        )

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
            from datetime import datetime
            stream_start_time = datetime.utcnow()
            # DEBUG logging for full prompt context
            if self.settings.log_level.upper() == "DEBUG":
                history_summary = "\n".join([f"  {m['role']}: {m['content'][:50]}..." for m in conversation_history])
                logger.debug(
                    "\n" + "="*50 +
                    "\nGEMINI STREAM PROMPT" +
                    f"\nModel: {self.model_name}" +
                    f"\nSystem Instruction Length: {len(system_prompt)}" +
                    f"\nHistory Turns: {len(conversation_history)}" +
                    f"\n{history_summary}" +
                    f"\nCurrent Message: {llm_user_message}" +
                    "\n" + "="*50
                )

            accumulated_text = ""
            # Gemini's structured output does not support JSON Schema $ref or $defs.
            # We must provide a flattened schema.
            def _flatten_schema(schema: dict, defs: dict) -> dict:
                # Resolve $ref
                if "$ref" in schema:
                    ref_name = schema["$ref"].split("/")[-1]
                    # Create a copy to avoid mutating defs
                    return _flatten_schema(dict(defs[ref_name]), defs)

                # Copy for safety
                new_schema = dict(schema)

                # Remove Pydantic-specific fields not in Gemini spec
                new_schema.pop("default", None)
                new_schema.pop("description", None)

                # Handle anyOf (must be filtered since Gemini doesn't support 'null' type in anyOf)
                if "anyOf" in new_schema:
                    # Filter out null/None types and flatten the rest
                    sub_schemas = [
                        _flatten_schema(s, defs) for s in new_schema["anyOf"]
                        if s.get("type") != "null"
                    ]
                    # If only one remains, just use that
                    if len(sub_schemas) == 1:
                        return sub_schemas[0]
                    new_schema["anyOf"] = sub_schemas

                # Recurse through properties
                if "properties" in new_schema:
                    new_props = {}
                    for k, v in new_schema["properties"].items():
                        new_props[k] = _flatten_schema(v, defs)
                    new_schema["properties"] = new_props

                # Recurse through array items
                if "items" in new_schema:
                    new_schema["items"] = _flatten_schema(new_schema["items"], defs)

                # Gemini doesn't like $defs at the root if we've already flattened
                new_schema.pop("$defs", None)
                return new_schema

            raw_schema = AgentResponse.model_json_schema()
            response_schema = _flatten_schema(raw_schema, raw_schema.get("$defs", {}))

            config = types.GenerateContentConfig(
                system_instruction=system_prompt,
                temperature=self.settings.temperature,
                max_output_tokens=self.settings.max_tokens,
                response_mime_type="application/json",
                response_schema=response_schema,
                automatic_function_calling=types.AutomaticFunctionCallingConfig(disable=True),
            )

            # Use modern SDK streaming
            async for chunk in self.client.aio.models.generate_content_stream(
                model=self.model_name,
                contents=contents,
                config=config,
            ):
                # Check for candidates and parts specifically to avoid SSE parsing issues in the SDK
                if hasattr(chunk, 'text') and chunk.text:
                    delta = chunk.text
                    accumulated_text += delta
                    yield json.dumps({
                        "type": "content_delta",
                        "delta": delta,
                        "accumulated": accumulated_text,
                    })
                elif hasattr(chunk, 'candidates') and chunk.candidates:
                    # Fallback for some SDK versions or response types
                    part = chunk.candidates[0].content.parts[0]
                    if hasattr(part, 'text') and part.text:
                        delta = part.text
                        accumulated_text += delta
                        yield json.dumps({
                            "type": "content_delta",
                            "delta": delta,
                            "accumulated": accumulated_text,
                        })

            # 4. Parse and Validate
            stream_elapsed_ms = int((datetime.utcnow() - stream_start_time).total_seconds() * 1000)
            if self.settings.log_level.upper() == "DEBUG":
                logger.debug(
                    "\n" + "="*50 +
                    "\nGEMINI STREAM COMPLETE" +
                    f"\nModel: {self.model_name}" +
                    f"\nElapsed: {stream_elapsed_ms}ms" +
                    f"\nResponse Characters: {len(accumulated_text)}" +
                    f"\nRaw JSON Content:\n{accumulated_text}" +
                    "\n" + "="*50
                )

            logger.info(
                f"Google stream complete, model={self.model_name}, elapsed={stream_elapsed_ms}ms, accumulated_text length: {len(accumulated_text)} chars"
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
            error_text = str(e)

            # SDK edge case: streamed structured output may crash when an
            # intermediate chunk has text=None and SDK tries json.loads(None).
            # Recover by retrying once with non-streaming generation.
            is_stream_none_parse_bug = (
                isinstance(e, TypeError)
                and "the JSON object must be str, bytes or bytearray, not NoneType" in error_text
            )

            if is_stream_none_parse_bug:
                logger.warning(
                    "Google stream hit SDK NoneType parse bug; "
                    "retrying with non-streaming generate_content"
                )
                try:
                    fallback_response = await asyncio.wait_for(
                        self.client.aio.models.generate_content(
                            model=self.model_name,
                            contents=contents,
                            config=config,
                        ),
                        timeout=20.0,
                    )

                    fallback_text = fallback_response.text or ""
                    if not fallback_text.strip():
                        raise RuntimeError("Fallback generate_content returned empty text")

                    data = json.loads(fallback_text, strict=False)
                    agent_response = AgentResponse(**data)

                    post_safety = await self.safety_service.post_message_check(
                        agent_response.response_text,
                        child_profile
                    )

                    if post_safety.get("requires_parent_notification"):
                        agent_response.safety_flags.requires_parent_notification = True

                    logger.info(
                        "Google stream fallback succeeded via non-streaming response "
                        "(%s chars)",
                        len(fallback_text),
                    )

                    yield json.dumps({
                        "type": "complete",
                        "response": agent_response.model_dump(mode="json")
                    })
                    return
                except Exception as fallback_error:
                    logger.exception(
                        "Google stream fallback generation failed: %s",
                        fallback_error,
                    )

            logger.exception(f"Error in Google stream: {e}")

            # Friendlier message for quota exhaustion to keep UI actionable.
            if "RESOURCE_EXHAUSTED" in error_text or "429" in error_text:
                message = (
                    "Model quota temporarily exceeded. Please wait ~30 seconds and try again."
                )
            else:
                message = f"Google API error: {error_text}"

            yield json.dumps({
                "type": "error",
                "message": message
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

    async def get_conversation_response_from_audio(
        self,
        child_id: str,
        audio_bytes: bytes,
        audio_mime_type: str,
        audio_filename: str | None,
        conversation_history: List[Dict[str, str]],
        child_profile: Optional[ChildProfile] = None,
        character_id: Optional[str] = None,
        system_prompt: Optional[str] = None,
    ) -> Dict[str, Any]:
        """Get structured response directly from audio input."""
        if system_prompt is None:
            system_prompt = await self.build_system_prompt(child_profile, character_id)

        contents: List[types.Content] = []
        for msg in conversation_history[-10:]:
            role = "user" if msg.get("role") == "user" else "model"
            contents.append(
                types.Content(
                    role=role,
                    parts=[types.Part(text=msg.get("content", ""))]
                )
            )

        contents.append(
            types.Content(
                role="user",
                parts=[
                    types.Part.from_bytes(data=audio_bytes, mime_type=audio_mime_type),
                    types.Part(text="The user provided spoken audio. Respond with JSON only."),
                ],
            )
        )

        # Gemini's structured output does not support JSON Schema $ref or $defs.
        # We must provide a flattened schema.
        def _flatten_schema_audio(schema: dict, defs: dict) -> dict:
            # Resolve $ref
            if "$ref" in schema:
                ref_name = schema["$ref"].split("/")[-1]
                # Create a copy to avoid mutating defs
                return _flatten_schema_audio(dict(defs[ref_name]), defs)

            # Copy for safety
            new_schema = dict(schema)

            # Remove Pydantic-specific fields not in Gemini spec
            new_schema.pop("default", None)
            new_schema.pop("description", None)

            # Handle anyOf (must be filtered since Gemini doesn't support 'null' type in anyOf)
            if "anyOf" in new_schema:
                # Filter out null/None types and flatten the rest
                sub_schemas = [
                    _flatten_schema_audio(s, defs) for s in new_schema["anyOf"]
                    if s.get("type") != "null"
                ]
                # If only one remains, just use that
                if len(sub_schemas) == 1:
                    return sub_schemas[0]
                new_schema["anyOf"] = sub_schemas

            # Recurse through properties
            if "properties" in new_schema:
                new_props = {}
                for k, v in new_schema["properties"].items():
                    new_props[k] = _flatten_schema_audio(v, defs)
                new_schema["properties"] = new_props

            # Recurse through array items
            if "items" in new_schema:
                new_schema["items"] = _flatten_schema_audio(new_schema["items"], defs)

            # Gemini doesn't like $defs at the root if we've already flattened
            new_schema.pop("$defs", None)
            return new_schema

        raw_schema = AgentResponse.model_json_schema()
        response_schema = _flatten_schema_audio(raw_schema, raw_schema.get("$defs", {}))

        config = types.GenerateContentConfig(
            system_instruction=system_prompt,
            temperature=self.settings.temperature,
            max_output_tokens=self.settings.max_tokens,
            response_mime_type="application/json",
            response_schema=response_schema,
            automatic_function_calling=types.AutomaticFunctionCallingConfig(disable=True),
        )

        try:
            from datetime import datetime
            audio_start_time = datetime.utcnow()
            if self.settings.log_level.upper() == "DEBUG":
                history_summary = "\n".join([f"  {m.get('role')}: {m.get('content', '')[:50]}..." for m in conversation_history[-10:]])
                logger.debug(
                    "\n" + "="*50 +
                    "\nGEMINI AUDIO PASSTHROUGH PROMPT" +
                    f"\nModel: {self.model_name}" +
                    f"\nAudio: {len(audio_bytes)} bytes ({audio_mime_type})" +
                    f"\nSystem Prompt Length: {len(system_prompt)}" +
                    f"\nContext Window:\n{history_summary}" +
                    "\n" + "="*50
                )

            logger.info(
                f"Google audio conversation: sending {len(audio_bytes)} bytes, "
                f"mime={audio_mime_type}, history={len(conversation_history)} msgs"
            )
            response = await asyncio.wait_for(
                self.client.aio.models.generate_content(
                    model=self.model_name,
                    contents=contents,
                    config=config,
                ),
                timeout=15.0,  # Multimodal may be slower than text
            )
            audio_elapsed_ms = int((datetime.utcnow() - audio_start_time).total_seconds() * 1000)
            response_text = response.text or ""
            if self.settings.log_level.upper() == "DEBUG":
                logger.debug(
                    "\n" + "="*50 +
                    "\nGEMINI AUDIO RESPONSE" +
                    f"\nModel: {self.model_name}" +
                    f"\nElapsed: {audio_elapsed_ms}ms" +
                    f"\nContent: {response_text}" +
                    "\n" + "="*50
                )
            logger.info(
                f"Google audio conversation complete: {len(response_text)} chars ({audio_elapsed_ms}ms) model={self.model_name}"
            )
            data = json.loads(response_text, strict=False)
            agent_response = AgentResponse(**data)
            post_safety = await self.safety_service.post_message_check(
                agent_response.response_text,
                child_profile
            )
            if post_safety.get("requires_parent_notification"):
                agent_response.safety_flags.requires_parent_notification = True
            return agent_response.model_dump(mode="json")
        except Exception as e:
            logger.exception(f"Google audio conversation failed: {e}")
            raise RuntimeError(f"Google audio conversation failed: {str(e)}")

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
