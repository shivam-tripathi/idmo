"""Async assessment service for evaluating child responses."""
import json
import asyncio
from typing import Dict, Any, List, Optional
from datetime import datetime
from pathlib import Path
from pydantic import ValidationError

from app.config import Settings
from app.schemas.structured_outputs import AssessmentResult, ChildProfile
from app.services.claude_service import ClaudeService
from app.services.persistence_service import PersistenceService
from app.logger import get_logger

logger = get_logger(__name__)


class AssessmentService:
    def __init__(
        self, 
        settings: Settings, 
        claude_service: ClaudeService,
        persistence_service: Optional[PersistenceService] = None
    ):
        self.settings = settings
        self.claude_service = claude_service
        self.persistence = persistence_service
        self._assessment_prompt = self._load_assessment_prompt()

    def _load_assessment_prompt(self) -> str:
        """Load assessment agent prompt from SKILL.md."""
        try:
            prompt_path = Path(__file__).resolve().parent.parent / "skills" / "assessment" / "SKILL.md"
            with prompt_path.open("r", encoding="utf-8") as f:
                return f.read()
        except FileNotFoundError:
            logger.error("Assessment SKILL.md not found")
            return "You are an assessment agent evaluating child cognitive skills."

    async def evaluate(
        self,
        child_id: str,
        session_id: str,
        message_id: str,
        skill_id: str,
        skill_name: str,
        conversation_context: List[Dict[str, str]],
        child_profile: Optional[ChildProfile] = None,
    ) -> Optional[AssessmentResult]:
        """Call Claude to assess the child's response. Update ledger if confident."""
        logger.info(f"Starting assessment for child_id: {child_id}, skill_id: {skill_id}")
        
        try:
            # 1. Build assessment input
            assessment_input = {
                "skill_to_assess": {
                    "skill_id": skill_id,
                    "skill_name": skill_name,
                },
                "conversation_context": conversation_context,
                "child_profile": child_profile.model_dump(mode="json") if child_profile else {"age": 8}
            }

            # 2. Call Claude
            messages = [{"role": "user", "content": json.dumps(assessment_input)}]
            
            response = await self.claude_service.client.messages.create(
                model=self.settings.model_name,
                max_tokens=1024,
                temperature=0, # Deterministic for assessment
                system=self._assessment_prompt,
                messages=messages
            )

            # 3. Parse result
            content = response.content[0].text
            result_data = self._extract_json(content)
            
            if not result_data:
                logger.error(f"Failed to extract JSON from assessment response: {content}")
                return None

            assessment_result = AssessmentResult(**result_data)
            
            # 4. Store assessment result in DB
            if self.persistence:
                # We need to update the existing 'pending' assessment
                # For now, we'll just log it. In Milestone 1, we should update the doc.
                logger.info(f"Assessment completed: {assessment_result.assessment_category} (score: {assessment_result.score})")
                
                # 5. Update skill ledger if confident
                if assessment_result.should_update_ledger:
                    await self.persistence.record_skill_attempt(
                        child_id=child_id,
                        skill_id=skill_id,
                        confidence=assessment_result.confidence,
                        evidence=assessment_result.evidence
                    )
                    logger.info(f"Skill ledger updated for child_id: {child_id}, skill_id: {skill_id}")

            return assessment_result

        except Exception as e:
            logger.exception(f"Unexpected error in assessment evaluate for child_id {child_id}")
            return None

    def _extract_json(self, text: str) -> Optional[Dict[str, Any]]:
        """Extract JSON from model response text."""
        start = text.find('{')
        end = text.rfind('}') + 1
        if start >= 0 and end > start:
            try:
                return json.loads(text[start:end])
            except json.JSONDecodeError:
                pass
        return None
