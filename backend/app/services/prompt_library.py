"""Shared prompt utilities for LLM services."""
import json
from pathlib import Path
from typing import Optional, List, Dict, Any
from app.schemas import ChildProfile
from app.logger import get_logger

logger = get_logger(__name__)

class PromptLibrary:
    """Centralized logic for building engine prompts."""

    @staticmethod
    def build_system_prompt(
        child_profile: Optional[ChildProfile],
        character_persona: Optional[str] = None
    ) -> str:
        """Build system prompt from character persona, engine rules, and child profile."""
        
        # 1. Character Persona
        persona_section = f"## YOUR PERSONA\n{character_persona}\n" if character_persona else \
                         "## YOUR PERSONA\nYou are a friendly and curious AI companion for children."

        # 2. Engine Rules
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

IMPORTANT: "mode" MUST be exactly one of: "free_conversation", "prepared_module", "assessment", "safety_redirect", "academic_focused". No other values are allowed."""

        # 3. Child Context
        context_section = "\n\n## CHILD CONTEXT\n"
        if child_profile:
            context_section += f"- Age: {child_profile.age}\n"
            if child_profile.interests:
                context_section += f"- Interests: {', '.join(child_profile.interests)}\n"

            if child_profile.active_skills:
                context_section += "\n## COGNITIVE SKILLS (LAYER 1 — ALWAYS ON)\n"
                context_section += f"Coach these invisibly: {', '.join(child_profile.active_skills)}\n"
        else:
            context_section += "- Age: 8 (Default)\n"

        return f"{persona_section}\n{engine_rules}\n{context_section}"

    @staticmethod
    def load_assessment_prompt() -> str:
        """Load assessment prompt from SKILL.md."""
        try:
            prompt_path = Path(__file__).resolve().parent.parent / "skills" / "assessment" / "SKILL.md"
            with prompt_path.open("r", encoding="utf-8") as f:
                return f.read()
        except FileNotFoundError:
            return "You are an assessment evaluator for child learning interactions.\nRespond ONLY with JSON matching AssessmentResult fields."
