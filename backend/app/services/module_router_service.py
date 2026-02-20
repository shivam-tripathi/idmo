"""Module router service for selecting prepared conversation modules."""
import json
from typing import Dict, Any, List, Optional
from datetime import datetime
from pathlib import Path

from app.config import Settings
from app.schemas.structured_outputs import ChildProfile
from app.services.claude_service import ClaudeService
from app.logger import get_logger

logger = get_logger(__name__)


class ModuleRouterService:
    """Routes to prepared modules when conversation is thin or energy is low."""

    def __init__(self, settings: Settings, claude_service: ClaudeService):
        self.settings = settings
        self.claude_service = claude_service
        self._router_prompt = self._load_router_prompt()

    def _load_router_prompt(self) -> str:
        """Load module router prompt from SKILL.md."""
        try:
            prompt_path = Path(__file__).resolve().parent.parent / "skills" / "module_router" / "SKILL.md"
            with prompt_path.open("r", encoding="utf-8") as f:
                return f.read()
        except FileNotFoundError:
            logger.error("Module router SKILL.md not found")
            return "You are a module router agent."

    async def route_to_module(
        self,
        child_profile: ChildProfile,
        energy_level: int,
        conversation_history: List[Dict[str, str]],
        available_modules: Optional[List[Dict[str, Any]]] = None,
    ) -> Optional[Dict[str, Any]]:
        """Select appropriate module if conversation is thin or energy low.

        Returns:
            Module routing decision with module id, match_score, bridge_text, etc.
            None if should continue free conversation.
        """
        logger.info(
            f"Module routing requested: child_id={child_profile.child_id}, energy={energy_level}"
        )

        # Quick check: if energy is high and last turn was substantive, skip routing
        if energy_level >= 7 and len(conversation_history) > 0:
            last_turn = conversation_history[-1].get("content", "")
            if len(last_turn.split()) >= 10:  # 10+ words = substantive
                logger.info("High energy + substantive turn, skip module routing")
                return None

        try:
            # Build routing input
            recent_topics = self._extract_recent_topics(conversation_history)

            router_input = {
                "child_profile": {
                    "interests": child_profile.interests,
                    "age": child_profile.age,
                    "active_skills": child_profile.active_skills,
                    "recent_topics": recent_topics,
                },
                "energy_level": energy_level,
                "conversation_history": conversation_history[-5:],  # Last 5 turns
                "available_modules": available_modules or self._get_default_modules(),
            }

            # Call Claude
            messages = [{"role": "user", "content": json.dumps(router_input)}]

            response = await self.claude_service.client.messages.create(
                model=self.settings.model_name,
                max_tokens=1024,
                temperature=0.3,  # Some creativity but mostly deterministic
                system=self._router_prompt,
                messages=messages,
            )

            # Parse result
            content = response.content[0].text
            result_data = self._extract_json(content)

            if not result_data:
                logger.error(f"Failed to extract JSON from router response: {content}")
                return None

            selected_module = result_data.get("selected_module")
            if selected_module is None:
                logger.info("Router decided to continue free conversation")
                return None

            module_id = selected_module.get("module_id") or selected_module.get("id")
            logger.info(f"Module selected: {module_id} (score: {selected_module.get('match_score')})")
            return result_data

        except Exception as e:
            logger.exception(f"Error in module routing for child_id {child_profile.child_id}")
            return None

    def _extract_recent_topics(self, conversation_history: List[Dict[str, str]]) -> List[str]:
        """Extract topic keywords from recent conversation."""
        topics = []
        for turn in conversation_history[-5:]:
            content = turn.get("content", "")
            # Simple keyword extraction (could be enhanced with NLP)
            words = content.lower().split()
            # Filter for nouns/topics (simple heuristic: longer words)
            keywords = [w for w in words if len(w) > 5 and w.isalpha()]
            topics.extend(keywords[:3])  # Max 3 per turn
        return list(set(topics))[:10]  # Unique, max 10

    def _get_default_modules(self) -> List[Dict[str, Any]]:
        """Get default module catalog (placeholder - should load from DB)."""
        return [
            {
                "id": "mystery_box_01",
                "title": "Mystery Box",
                "type": "discovery",
                "interests": ["science", "mystery"],
                "skills": ["hypothesis_testing", "observation"],
                "avg_turns": 12,
                "energy_match": [4, 8],
            },
            {
                "id": "alien_lab_01",
                "title": "Alien Lab",
                "type": "exploration",
                "interests": ["space", "science", "robots"],
                "skills": ["systems_thinking", "causal_reasoning"],
                "avg_turns": 15,
                "energy_match": [5, 9],
            },
            {
                "id": "conversation_starters_01",
                "title": "Conversation Starters",
                "type": "generic",
                "interests": [],  # Matches any
                "skills": [],
                "avg_turns": 8,
                "energy_match": [1, 10],
            },
        ]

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
