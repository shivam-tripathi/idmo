"""Claude Agent SDK service wrapper with streaming support."""

import json
import asyncio
from pathlib import Path
from datetime import datetime
from typing import AsyncGenerator, Optional, Dict, Any, List, Tuple
from anthropic import Anthropic, AsyncAnthropic
import anthropic
from pydantic import ValidationError

from app.config import Settings
from app.schemas import AgentResponse, ChildProfile, SafetyFlags, AssessmentResult
from app.services.llm_interface import BaseLLMService
from app.services.safety_service import SafetyService
from app.services.character_service import character_service, CharacterService
from app.services.learning_track_service import learning_track_service
from app.logger import get_logger

logger = get_logger(__name__)


class ClaudeService(BaseLLMService):
    """Wrapper for Claude Agent SDK with structured outputs and streaming."""

    def __init__(self, settings: Settings, safety_service: SafetyService, char_service: Optional[CharacterService] = None):
        self.settings = settings
        self.safety_service = safety_service
        self.character_service = char_service or character_service
        
        # Initialize Anthropic client
        logger.info("☁️  Initializing ClaudeService with Anthropic API")
        self.client = AsyncAnthropic(api_key=settings.client_api_key)
        self.max_tokens = settings.max_tokens
        self.temperature = settings.temperature
        self.max_input_tokens = 3000
        self._message_token_overhead = 6
        self.assessment_confidence_threshold = 0.7
        self._assessment_prompt = self._load_assessment_prompt()
        self._metrics = {
            "history_truncations": 0,
            "history_compressions": 0,
            "assessment_total": 0,
            "assessment_uncertain": 0,
            "assessment_ledger_updates": 0,
        }
        
    async def stream_conversation(
        self,
        child_id: str,
        user_message: str,
        conversation_history: List[Dict[str, str]],
        child_profile: Optional[ChildProfile] = None,
        character_id: Optional[str] = None,
        system_prompt: Optional[str] = None,
    ) -> AsyncGenerator[str, None]:
        """Stream conversation response from Claude with structured output."""
        logger.info(f"Starting stream_conversation for child_id: {child_id}")
        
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

        # Always redact PII before LLM submission.
        llm_user_message = self.safety_service.redact_pii(user_message)
        llm_conversation_history = self._redact_history_for_llm(conversation_history)
        
        # 3. Dynamic History & Summary Management
        # Pre-calculate mandatory tokens (Base Prompt + User Message + Instructions)
        structured_instruction = self._get_structured_output_instruction()
        mandatory_tokens = (
            self._estimate_token_count(system_prompt) + 
            self._estimate_token_count(llm_user_message) +
            self._estimate_token_count(structured_instruction)
        )
        available_budget = self.max_input_tokens - mandatory_tokens
        
        system_prompt += structured_instruction

        if available_budget <= 0:
            logger.error("System prompt + User message exceed total token budget!")
            messages = []
        else:
            # First, try to fit direct history (last 10 turns max for coherence)
            messages, compressed_summary = self._truncate_conversation_history(
                system_prompt=system_prompt,
                conversation_history=llm_conversation_history,
                user_message=llm_user_message,
            )
            
            # If we have a summary, we MUST account for its cost in the system prompt
            if compressed_summary:
                summary_block = (
                    f"\n\n## CONTEXTUAL BACKGROUND (HISTORICAL SUMMARY)\n"
                    f"Background: {compressed_summary}\n"
                    f"--- END SUMMARY ---"
                )
                summary_tokens = self._estimate_token_count(summary_block)
                history_tokens = sum(
                    self._estimate_token_count(m.get("content", "")) + self._message_token_overhead
                    for m in messages
                )
                
                # If summary + history exceeds budget, prioritize history by dropping summary
                if mandatory_tokens + summary_tokens + history_tokens > self.max_input_tokens:
                    logger.warning("Summary + History exceeds budget; dropping summary block")
                else:
                    system_prompt += summary_block
                    self._metrics["history_compressions"] += 1
                    self._log_metrics("history_compressions")

        messages.append({"role": "user", "content": llm_user_message})
        
        # 4. API Call
        try:
            accumulated_text = ""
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
                        "accumulated": accumulated_text,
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
  "mode": "free_conversation | prepared_module | assessment | safety_redirect | academic_focused",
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

IMPORTANT: "mode" MUST be exactly one of: "free_conversation", "prepared_module", "assessment", "safety_redirect", "academic_focused". No other values are allowed.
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
    
    def _parse_structured_response(
        self,
        response_text: str,
        child_profile: Optional[ChildProfile]
    ) -> AgentResponse:
        """Parse Claude response into structured AgentResponse.

        Tries to extract JSON from response. Falls back to creating
        a basic structured response if parsing fails.
        """
        # Strip markdown code fences if present
        cleaned_text = response_text.strip()

        # Remove ```json and ``` markers
        if cleaned_text.startswith('```'):
            # Find the first newline after opening fence
            first_newline = cleaned_text.find('\n')
            if first_newline > 0:
                cleaned_text = cleaned_text[first_newline + 1:]

            # Remove closing fence
            if cleaned_text.endswith('```'):
                cleaned_text = cleaned_text[:-3]

        cleaned_text = cleaned_text.strip()

        # Try to find JSON in response
        start = cleaned_text.find('{')
        end = cleaned_text.rfind('}') + 1

        if start >= 0 and end > start:
            json_str = cleaned_text[start:end]
            try:
                data = json.loads(json_str)
                return AgentResponse(**data)
            except (json.JSONDecodeError, ValidationError) as e:
                logger.warning(f"Failed to parse structured response: {e}")
                logger.debug(f"Response text: {response_text[:500]}")
                # Try to at least extract response_text field from JSON
                try:
                    data = json.loads(json_str)
                    extracted_text = data.get("response_text", cleaned_text)
                    logger.info("Extracted response_text from malformed JSON")
                    # Use the mode from data only if it's a valid enum value;
                    # otherwise fall back to free_conversation to avoid a
                    # second ValidationError on the same invalid mode string.
                    raw_mode = data.get("mode", "free_conversation")
                    valid_modes = {"free_conversation", "prepared_module", "assessment", "safety_redirect", "academic_focused"}
                    safe_mode = raw_mode if raw_mode in valid_modes else "free_conversation"
                    return AgentResponse(
                        response_text=extracted_text,
                        energy_level=data.get("energy_level", 5),
                        should_assess=False,
                        safety_flags=SafetyFlags(),
                        mode=safe_mode,
                        confidence=0.5,
                        active_skills=child_profile.active_skills if child_profile else []
                    )
                except Exception:
                    pass

        # Final fallback: use cleaned text (without markdown fences)
        return AgentResponse(
            response_text=cleaned_text if cleaned_text else "I'm sorry, I encountered an error. Could you try again?",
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
        """Run rubric-based assessment for a skill attempt."""
        self._metrics["assessment_total"] += 1
        if not conversation_context:
            self._metrics["assessment_uncertain"] += 1
            self._log_metrics("assessment_uncertain")
            return self._uncertain_assessment_result(skill_id, skill_name, "Missing conversation context")

        assessment_input = {
            "skill_to_assess": {"skill_id": skill_id, "skill_name": skill_name},
            "rubric": {
                "spontaneous": "Child demonstrates skill independently and extends reasoning.",
                "independent": "Child demonstrates skill correctly without prompting.",
                "scaffolded": "Child demonstrates skill only with guidance.",
                "refusal": "Child avoids or refuses participation.",
                "uncertain": "Evidence is insufficient or contradictory.",
            },
            "conversation_context": conversation_context[-8:],
            "requirements": {
                "must_output_json": True,
                "must_include_fields": [
                    "assessment_category",
                    "score",
                    "confidence",
                    "evidence",
                    "reasoning",
                    "should_update_ledger",
                ],
            },
        }

        try:
            response = await self.client.messages.create(
                model=self.settings.assessment_model_name,
                max_tokens=512,
                temperature=0.0,
                system=self._assessment_prompt,
                messages=[{"role": "user", "content": json.dumps(assessment_input)}],
            )

            response_text = ""
            if response.content and hasattr(response.content[0], "text"):
                response_text = response.content[0].text
            parsed = self._extract_json_response(response_text)
            if not parsed:
                self._metrics["assessment_uncertain"] += 1
                self._log_metrics("assessment_uncertain")
                return self._uncertain_assessment_result(skill_id, skill_name, "Failed to parse assessment response")

            parsed["skill_id"] = skill_id
            parsed["skill_name"] = skill_name
            result = AssessmentResult(**parsed)
            gated_update = (
                result.score >= self.assessment_confidence_threshold
                and result.confidence >= self.assessment_confidence_threshold
                and result.assessment_category != "uncertain"
            )
            result = result.model_copy(update={"should_update_ledger": gated_update})
            if result.assessment_category == "uncertain":
                self._metrics["assessment_uncertain"] += 1
                self._log_metrics("assessment_uncertain")
            if gated_update:
                self._metrics["assessment_ledger_updates"] += 1
                self._log_metrics("assessment_ledger_updates")
            return result.model_dump(mode="json")
        except Exception as e:
            logger.error(f"Assessment failed for child_id={child_id}, skill_id={skill_id}: {str(e)}")
            self._metrics["assessment_uncertain"] += 1
            self._log_metrics("assessment_uncertain")
            return self._uncertain_assessment_result(skill_id, skill_name, "Assessment execution failed")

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

    def _estimate_token_count(self, text: str) -> int:
        """Rough token estimate using char/4 heuristic."""
        if not text:
            return 0
        return max(1, len(text) // 4)

    def _redact_history_for_llm(self, history: List[Dict[str, str]]) -> List[Dict[str, str]]:
        """Apply PII redaction to conversation history before model calls."""
        redacted_history: List[Dict[str, str]] = []
        for message in history:
            redacted_history.append(
                {
                    "role": message.get("role", "user"),
                    "content": self.safety_service.redact_pii(message.get("content", "")),
                }
            )
        return redacted_history

    def _truncate_conversation_history(
        self,
        system_prompt: str,
        conversation_history: List[Dict[str, str]],
        user_message: str,
    ) -> Tuple[List[Dict[str, str]], Optional[str]]:
        """Trim history to stay within an input token budget with summary compression."""
        base_tokens = self._estimate_token_count(system_prompt) + self._estimate_token_count(user_message)
        available_for_history = self.max_input_tokens - base_tokens

        if available_for_history <= 0:
            logger.warning(
                "Input token budget exceeded before history inclusion; dropping conversation history "
                f"(estimated base tokens={base_tokens}, budget={self.max_input_tokens})"
            )
            return [], None

        kept_reversed: List[Dict[str, str]] = []
        used_tokens = 0
        for message in reversed(conversation_history):
            msg_tokens = self._estimate_token_count(message.get("content", "")) + self._message_token_overhead
            if used_tokens + msg_tokens > available_for_history:
                break
            kept_reversed.append(message)
            used_tokens += msg_tokens

        kept = list(reversed(kept_reversed))
        compressed_summary: Optional[str] = None
        if len(kept) < len(conversation_history):
            self._metrics["history_truncations"] += 1
            self._log_metrics("history_truncations")
            dropped_messages = conversation_history[: len(conversation_history) - len(kept)]
            candidate_summary = self._compress_conversation_context(dropped_messages)
            summary_tokens = self._estimate_token_count(candidate_summary) + 8
            if summary_tokens <= available_for_history:
                compressed_summary = candidate_summary
                used_tokens += summary_tokens
            logger.warning(
                "Compressed and truncated conversation history to fit token budget "
                f"(dropped_messages={len(dropped_messages)}, kept_messages={len(kept)}, "
                f"estimated_input_tokens={base_tokens + used_tokens}/{self.max_input_tokens})"
            )
        return kept, compressed_summary

    def _compress_conversation_context(self, messages: List[Dict[str, str]]) -> str:
        """Compress old conversation turns into a compact summary."""
        if not messages:
            return "No earlier context available."

        condensed_lines: List[str] = []
        for message in messages:
            role = "Child" if message.get("role") == "user" else "AI"
            content = (message.get("content") or "").strip().replace("\n", " ")
            if not content:
                continue
            if len(content) > 180:
                content = f"{content[:177]}..."
            condensed_lines.append(f"{role}: {content}")

        if not condensed_lines:
            return "No earlier context available."

        selected = condensed_lines[-8:]
        summary = " | ".join(selected)
        if len(summary) > 900:
            summary = f"... {summary[-900:]}"
        return summary

    def _log_metrics(self, event_name: str) -> None:
        """Emit lightweight counters for observability."""
        logger.info(
            "ClaudeService metrics "
            f"event={event_name} "
            f"history_truncations={self._metrics['history_truncations']} "
            f"history_compressions={self._metrics['history_compressions']} "
            f"assessment_total={self._metrics['assessment_total']} "
            f"assessment_uncertain={self._metrics['assessment_uncertain']} "
            f"assessment_ledger_updates={self._metrics['assessment_ledger_updates']}"
        )

    def _load_assessment_prompt(self) -> str:
        """Load assessment prompt with safe fallback."""
        try:
            prompt_path = Path(__file__).resolve().parent.parent / "skills" / "assessment" / "SKILL.md"
            with prompt_path.open("r", encoding="utf-8") as f:
                return f.read()
        except FileNotFoundError:
            logger.error("Assessment SKILL.md not found; using fallback assessment prompt")
            return (
                "You are an assessment evaluator for child learning interactions.\n"
                "Respond ONLY with JSON matching AssessmentResult fields."
            )

    def _extract_json_response(self, text: str) -> Optional[Dict[str, Any]]:
        """Extract a JSON object from model text output."""
        start = text.find("{")
        end = text.rfind("}") + 1
        if start >= 0 and end > start:
            try:
                return json.loads(text[start:end])
            except json.JSONDecodeError:
                return None
        return None

    def _uncertain_assessment_result(self, skill_id: str, skill_name: str, reason: str) -> Dict[str, Any]:
        """Return safe fallback assessment result."""
        fallback = AssessmentResult(
            skill_id=skill_id,
            skill_name=skill_name,
            assessment_category="uncertain",
            score=0.0,
            confidence=0.0,
            evidence="Insufficient reliable evidence to score this attempt.",
            reasoning=reason,
            should_update_ledger=False,
            suggested_level_change=0,
            next_steps="Collect one more clear attempt before updating the ledger.",
            timestamp=datetime.utcnow(),
        )
        return fallback.model_dump(mode="json")
