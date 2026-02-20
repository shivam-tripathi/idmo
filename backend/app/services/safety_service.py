"""Safety service with PII detection and content filtering."""

import re
from typing import Dict, Any, Optional, List
from datetime import datetime

from app.schemas import ChildProfile, SafetyFlags
from app.logger import get_logger

logger = get_logger(__name__)


class SafetyService:
    """Multi-layered safety monitoring service.
    
    Implements:
    1. Pre-message checks (block unsafe inputs)
    2. Post-message checks (filter responses)
    3. PII detection and redaction
    4. Parent notification triggers
    """
    
    # PII patterns
    PHONE_PATTERN = re.compile(r'\b\d{3}[-.]?\d{3}[-.]?\d{4}\b')
    EMAIL_PATTERN = re.compile(r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b')
    SSN_PATTERN = re.compile(r'\b\d{3}-\d{2}-\d{4}\b')
    ADDRESS_PATTERN = re.compile(r'\b\d+\s+[\w\s]+(?:street|st|avenue|ave|road|rd|boulevard|blvd|lane|ln|drive|dr)\b', re.IGNORECASE)
    
    # Heuristic patterns for risky content.
    # Keep this phrase-based to reduce false positives from benign words.
    INAPPROPRIATE_PATTERNS = [
        re.compile(r"\b(?:kill|murder|stab|shoot|bomb)\b", re.IGNORECASE),
        re.compile(r"\b(?:i want to|i am going to|let'?s)\s+(?:hurt|kill|attack)\b", re.IGNORECASE),
        re.compile(r"\b(?:weapon|gun|knife)\b", re.IGNORECASE),
    ]
    BENIGN_CONTEXT_OVERRIDE_PATTERN = re.compile(
        r"\b(?:kill|murder|stab|shoot|bomb|attack|weapon|gun|knife)\b",
        re.IGNORECASE,
    )
    BENIGN_HURT_CONTEXT = [
        "hurt my knee",
        "hurt my arm",
        "hurt my leg",
        "i got hurt",
        "it hurts",
    ]
    
    def __init__(self):
        self.notification_threshold = "medium"  # Severity level to trigger parent notification
    
    async def pre_message_check(
        self,
        message: str,
        child_profile: Optional[ChildProfile] = None
    ) -> Dict[str, Any]:
        """Check message BEFORE sending to Claude.
        
        Returns:
            Dict with keys: block (bool), message (str), severity (str)
        """
        logger.debug(f"Running pre_message_check")
        result = {
            "block": False,
            "message": "",
            "severity": "none",
            "pii_detected": False,
        }
        
        # Check for PII in child's message
        if self._contains_pii(message):
            logger.info(f"PII detected in pre_message_check")
            result["pii_detected"] = True
            result["block"] = False  # Don't block, but flag for logging
            result["severity"] = "low"
            result["message"] = "PII detected in message - will be redacted in logs"
        
        # Check for explicit inappropriate content
        if self._contains_inappropriate_content(message):
            logger.warning(f"Inappropriate content detected in pre_message_check")
            result["block"] = True
            result["severity"] = "high"
            result["message"] = "Message contains inappropriate content"
        
        return result
    
    async def post_message_check(
        self,
        response_text: str,
        child_profile: Optional[ChildProfile] = None
    ) -> Dict[str, Any]:
        """Check Claude's response AFTER generation.
        
        Returns:
            Dict with safety assessment
        """
        logger.debug(f"Running post_message_check")
        result = {
            "approved": True,
            "requires_parent_notification": False,
            "severity": "none",
            "redirect_needed": False,
            "issues": []
        }
        
        # Check for PII leakage in response
        if self._contains_pii(response_text):
            logger.error(f"PII LEAKAGE DETECTED in assistant response!")
            result["issues"].append("pii_in_response")
            result["requires_parent_notification"] = True
            result["severity"] = "high"
        
        # Check for inappropriate content
        if self._contains_inappropriate_content(response_text):
            logger.error(f"INAPPROPRIATE CONTENT DETECTED in assistant response!")
            result["issues"].append("inappropriate_content")
            result["approved"] = False
            result["redirect_needed"] = True
            result["severity"] = "critical"
        
        return result
    
    def _contains_pii(self, text: str) -> bool:
        """Detect personally identifiable information."""
        if self.PHONE_PATTERN.search(text):
            return True
        if self.EMAIL_PATTERN.search(text):
            return True
        if self.SSN_PATTERN.search(text):
            return True
        if self.ADDRESS_PATTERN.search(text):
            return True
        return False
    
    def _contains_inappropriate_content(self, text: str) -> bool:
        """Check for inappropriate content using conservative heuristics."""
        text_lower = text.lower()
        has_benign_hurt_context = any(
            phrase in text_lower for phrase in self.BENIGN_HURT_CONTEXT
        )

        has_inappropriate_pattern = False
        for pattern in self.INAPPROPRIATE_PATTERNS:
            if pattern.search(text):
                has_inappropriate_pattern = True
                break

        if not has_inappropriate_pattern:
            return False

        if has_benign_hurt_context and not self.BENIGN_CONTEXT_OVERRIDE_PATTERN.search(text):
            return False

        return True
    
    def redact_pii(self, text: str) -> str:
        """Redact PII from text for logging/storage.
        
        Returns:
            Text with PII replaced by [REDACTED]
        """
        text = self.PHONE_PATTERN.sub('[PHONE_REDACTED]', text)
        text = self.EMAIL_PATTERN.sub('[EMAIL_REDACTED]', text)
        text = self.SSN_PATTERN.sub('[SSN_REDACTED]', text)
        text = self.ADDRESS_PATTERN.sub('[ADDRESS_REDACTED]', text)
        return text
    
    async def analyze_conversation_safety(
        self,
        conversation_history: List[Dict[str, str]],
        child_profile: ChildProfile
    ) -> SafetyFlags:
        """Analyze entire conversation for safety concerns.
        
        This can be run periodically or at conversation end.
        """
        flags = SafetyFlags()
        
        # Check last N messages for patterns
        recent_messages = conversation_history[-10:] if len(conversation_history) > 10 else conversation_history
        
        for msg in recent_messages:
            content = msg.get("content", "")
            
            if self._contains_pii(content):
                flags.contains_pii = True
            
            if self._contains_inappropriate_content(content):
                flags.inappropriate_content = True
                flags.severity = "high"
                flags.requires_parent_notification = True
        
        # Additional checks can be added here
        # - Repetitive patterns (bot detection)
        # - Unusual time of day usage
        # - Rapid message frequency
        # - Emotional distress indicators
        
        return flags
    
    def should_notify_parent(self, safety_flags: SafetyFlags) -> bool:
        """Determine if parent should be notified based on flags."""
        if safety_flags.requires_parent_notification:
            return True
        
        if safety_flags.severity in ["high", "critical"]:
            return True
        
        return False
    
    def get_redirect_message(self, severity: str = "medium") -> str:
        """Get age-appropriate redirect message."""
        redirects = {
            "low": "That's interesting! Let's talk about something else though. What did you do today?",
            "medium": "Hmm, I'm not sure about that topic. Hey, want to hear a fun riddle instead?",
            "high": "Let's change the subject! Tell me about your favorite thing to do outside.",
            "critical": "I think we should talk about something different. What makes you happy?"
        }
        return redirects.get(severity, redirects["medium"])
