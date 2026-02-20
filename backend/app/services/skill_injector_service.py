"""Skill injector service for naturally embedding cognitive skills."""
import json
import hashlib
from typing import Dict, Any, List, Optional
from pathlib import Path

from app.config import Settings
from app.schemas.structured_outputs import ChildProfile
from app.services.claude_service import ClaudeService
from app.logger import get_logger

logger = get_logger(__name__)


class SkillInjectorService:
    """Naturally injects cognitive skills into conversation with deterministic gates."""

    def __init__(self, settings: Settings, claude_service: ClaudeService):
        self.settings = settings
        self.claude_service = claude_service
        self._injector_prompt = self._load_injector_prompt()

    def _load_injector_prompt(self) -> str:
        """Load skill injector prompt from SKILL.md."""
        try:
            prompt_path = Path(__file__).resolve().parent.parent / "skills" / "skill_injector" / "SKILL.md"
            with prompt_path.open("r", encoding="utf-8") as f:
                return f.read()
        except FileNotFoundError:
            logger.error("Skill injector SKILL.md not found")
            return "You are a skill injector agent."

    async def select_injection(
        self,
        skill_id: str,
        skill_name: str,
        skill_description: str,
        child_profile: ChildProfile,
        conversation_history: List[Dict[str, str]],
        energy_level: int,
        turns_since_last_injection: int,
    ) -> Optional[Dict[str, Any]]:
        """
        Decide on a skill injection strategy without modifying text.
        Used by orchestration to set coaching goals for the main brain.
        """
        # Reuse existing gates
        if not self._should_inject(energy_level, turns_since_last_injection, conversation_history):
            return None

        # Pick a deterministic template so behavior is reproducible.
        templates = self._get_skill_templates(skill_id)
        template = self._select_deterministic_template(
            templates=templates,
            child_id=child_profile.child_id,
            skill_id=skill_id,
            conversation_history=conversation_history,
        ) if templates else "Tell me more!"

        return {
            "skill_id": skill_id,
            "skill_name": skill_name,
            "prompt_template": template,
            "expected_demonstration": f"Child demonstrates {skill_name}",
            "difficulty": 2
        }

    async def inject_skill(
        self,
        current_response: str,
        skill_id: str,
        skill_name: str,
        skill_description: str,
        child_profile: ChildProfile,
        conversation_history: List[Dict[str, str]],
        energy_level: int,
        turns_since_last_injection: int,
    ) -> Optional[Dict[str, Any]]:
        """Attempt to inject a cognitive skill into the agent response.

        Returns:
            Injection result with modified_response, skill_element, confidence.
            None if injection should be skipped (gates not met).
        """
        # Deterministic gates (check before calling LLM)
        if not self._should_inject(energy_level, turns_since_last_injection, conversation_history):
            logger.info(
                f"Injection gates not met: energy={energy_level}, "
                f"turns_since_last={turns_since_last_injection}"
            )
            return None

        logger.info(f"Attempting skill injection: {skill_id} for child {child_profile.child_id}")

        try:
            # Build injection input
            injector_input = {
                "current_conversation": {
                    "last_turn": conversation_history[-1].get("content", "") if conversation_history else "",
                    "topic": self._extract_topic(conversation_history),
                    "energy_level": energy_level,
                },
                "skill_to_inject": {
                    "skill_id": skill_id,
                    "skill_name": skill_name,
                    "description": skill_description,
                    "difficulty": 2,  # Default, could be parameterized
                    "templates": self._get_skill_templates(skill_id),
                },
                "original_response": current_response,
                "child_profile": {
                    "age": child_profile.age,
                    "vocabulary_level": "age_appropriate",
                    "recent_skill_attempts": {},  # Could track from ledger
                },
            }

            # Call Claude
            messages = [{"role": "user", "content": json.dumps(injector_input)}]

            response = await self.claude_service.client.messages.create(
                model=self.settings.model_name,
                max_tokens=512,
                temperature=0.5,  # Balance creativity and consistency
                system=self._injector_prompt,
                messages=messages,
            )

            # Parse result
            content = response.content[0].text
            result_data = self._extract_json(content)

            if not result_data:
                logger.error(f"Failed to extract JSON from injector response: {content}")
                return None

            should_inject = result_data.get("inject", False)
            if not should_inject:
                logger.info(f"Injector decided not to inject: {result_data.get('reasoning')}")
                return None

            # Validate naturalness score
            skill_element = result_data.get("skill_element", {})
            naturalness = skill_element.get("naturalness_score", 0)
            if naturalness < 0.75:
                logger.info(f"Injection rejected: naturalness too low ({naturalness})")
                return None

            logger.info(
                f"Skill injected successfully: {skill_id} "
                f"(naturalness: {naturalness}, type: {skill_element.get('injection_type')})"
            )
            return result_data

        except Exception as e:
            logger.exception(f"Error in skill injection for child_id {child_profile.child_id}")
            return None

    def _should_inject(
        self,
        energy_level: int,
        turns_since_last_injection: int,
        conversation_history: List[Dict[str, str]],
    ) -> bool:
        """Deterministic gates for injection decision.

        Gates:
        1. Energy level must be 5+
        2. At least 3 turns since last injection
        3. Child's last response is substantive (not "idk", "whatever", etc.)
        """
        # Gate 1: Energy check
        if energy_level < 5:
            logger.debug(f"Gate failed: energy too low ({energy_level})")
            return False

        # Gate 2: Spacing check
        if turns_since_last_injection < 3:
            logger.debug(f"Gate failed: too soon ({turns_since_last_injection} turns)")
            return False

        # Gate 3: Substantive response check
        if conversation_history:
            last_child_turn = None
            for turn in reversed(conversation_history):
                if turn.get("role") == "user":
                    last_child_turn = turn.get("content", "").lower().strip()
                    break

            if last_child_turn:
                # Check for fatigue signals
                fatigue_signals = ["idk", "i don't know", "whatever", "i guess", "ok", "yeah"]
                if last_child_turn in fatigue_signals or len(last_child_turn.split()) < 3:
                    logger.debug(f"Gate failed: fatigue signal detected ({last_child_turn})")
                    return False

        return True

    def _extract_topic(self, conversation_history: List[Dict[str, str]]) -> str:
        """Extract main topic from recent conversation."""
        if not conversation_history:
            return "general"

        # Simple heuristic: most common long words
        words = []
        for turn in conversation_history[-3:]:
            content = turn.get("content", "")
            words.extend([w.lower() for w in content.split() if len(w) > 5 and w.isalpha()])

        if not words:
            return "general"

        # Return most common word
        from collections import Counter

        most_common = Counter(words).most_common(1)
        return most_common[0][0] if most_common else "general"

    def _get_skill_templates(self, skill_id: str) -> List[str]:
        """Get prompt templates for a skill (placeholder - should load from catalog)."""
        templates_map = {
            "causal_reasoning": [
                "What do you think would happen if...?",
                "Why do you think {outcome} happened?",
                "What made {thing} do that?",
            ],
            "pattern_recognition": [
                "Do you notice anything that's the same/different?",
                "I see {pattern} here - do you see it too?",
                "What comes next in {sequence}?",
            ],
            "structural_thinking": [
                "What keeps {thing} from falling?",
                "How did you make {thing} stay up?",
                "What's the most important part for {thing} to work?",
            ],
            "comparison": [
                "How is {A} different from {B}?",
                "Which one is more {quality}? Why?",
                "What's similar about {A} and {B}?",
            ],
            "prediction": [
                "Want to guess what will happen?",
                "How could we find out?",
                "What if we tried {experiment}?",
            ],
        }

        return templates_map.get(skill_id, [
            "Tell me more about that!",
            "What do you think about that?",
        ])

    def _extract_json(self, text: str) -> Optional[Dict[str, Any]]:
        """Extract JSON from model response text."""
        start = text.find("{")
        end = text.rfind("}") + 1
        if start >= 0 and end > start:
            try:
                return json.loads(text[start:end])
            except json.JSONDecodeError:
                pass
        return None

    def _select_deterministic_template(
        self,
        templates: List[str],
        child_id: str,
        skill_id: str,
        conversation_history: List[Dict[str, str]],
    ) -> str:
        """Select a stable template for reproducibility and experimentation."""
        if not templates:
            return "Tell me more!"

        last_turn = conversation_history[-1].get("content", "") if conversation_history else ""
        key = f"{child_id}:{skill_id}:{len(conversation_history)}:{last_turn}"
        digest = hashlib.sha256(key.encode("utf-8")).hexdigest()
        index = int(digest[:8], 16) % len(templates)
        return templates[index]
