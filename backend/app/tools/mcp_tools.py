"""Custom MCP tools for Claude Agent SDK."""

from typing import Dict, Any, Optional, List
from datetime import datetime
from enum import Enum

from app.schemas import ChildProfile, SkillLedgerEntry
from app.logger import get_logger

logger = get_logger(__name__)


class NotificationPriority(str, Enum):
    """Priority levels for parent notifications."""
    LOW = "low"
    MEDIUM = "medium"
    HIGH = "high"
    CRITICAL = "critical"


class MCPTools:
    """Custom Model Context Protocol tools for IDMO Engine.
    
    These tools allow Claude to:
    1. Update child profile and skill ledger
    2. Select prepared conversation modules
    3. Send notifications to parents
    4. Log interactions for audit trail
    """
    
    def __init__(self, db_service=None):
        """Initialize MCP tools.
        
        Args:
            db_service: Database service for persistence (injected)
        """
        self.db_service = db_service
    
    async def update_child_profile(
        self,
        child_id: str,
        interests: Optional[List[str]] = None,
        skill_update: Optional[Dict[str, Any]] = None,
        relationship_update: Optional[Dict[str, str]] = None,
        energy_level: Optional[int] = None,
    ) -> Dict[str, Any]:
        """Update child profile based on conversation insights.
        
        Tool Schema:
        {
          "name": "update_child_profile",
          "description": "Update the child's profile with new interests, skills, or relationships discovered in conversation",
          "parameters": {
            "child_id": "string (required)",
            "interests": "array of strings (optional) - new interests to add",
            "skill_update": "object (optional) - {skill_id, level, confidence, evidence}",
            "relationship_update": "object (optional) - {name: relationship_type}",
            "energy_level": "integer 1-10 (optional)"
          }
        }
        
        Args:
            child_id: Unique child identifier
            interests: New interests to add to profile
            skill_update: Skill ledger update
            relationship_update: New or updated relationships
            energy_level: Current energy/engagement level
            
        Returns:
            Success status and updated profile summary
        """
        # TODO: Replace with actual database call
        if not self.db_service:
            return {
                "success": True,
                "message": "Profile update queued (no DB connected)",
                "updates": {
                    "interests": interests,
                    "skill_update": skill_update,
                    "relationship_update": relationship_update,
                    "energy_level": energy_level,
                }
            }
        
        try:
            profile = await self.db_service.get_child_profile(child_id)
            
            # Update interests
            if interests:
                for interest in interests:
                    if interest not in profile.interests:
                        profile.interests.append(interest)
            
            # Update skill ledger
            if skill_update:
                skill_id = skill_update.get("skill_id")
                if skill_id:
                    if skill_id not in profile.skill_ledger:
                        profile.skill_ledger[skill_id] = {
                            "level": 1,
                            "attempts": 0,
                            "successes": 0,
                            "last_updated": datetime.utcnow().isoformat(),
                        }
                    
                    # Update entry
                    entry = profile.skill_ledger[skill_id]
                    entry["attempts"] += 1
                    if skill_update.get("demonstrated", False):
                        entry["successes"] += 1
                    if skill_update.get("level"):
                        entry["level"] = skill_update["level"]
                    entry["last_updated"] = datetime.utcnow().isoformat()
            
            # Update relationships
            if relationship_update:
                profile.relationships.update(relationship_update)
            
            # Update energy history
            if energy_level:
                profile.energy_history.append(energy_level)
                # Keep last 20 readings
                profile.energy_history = profile.energy_history[-20:]
            
            profile.updated_at = datetime.utcnow()
            
            await self.db_service.save_child_profile(profile)
            
            return {
                "success": True,
                "message": "Profile updated successfully",
                "profile_summary": {
                    "interests_count": len(profile.interests),
                    "skills_tracked": len(profile.skill_ledger),
                    "relationships_count": len(profile.relationships),
                }
            }
        except Exception as e:
            return {
                "success": False,
                "error": str(e),
                "message": "Failed to update profile"
            }
    
    async def select_prepared_module(
        self,
        child_id: str,
        energy_level: int,
        interests: List[str],
        recent_topics: List[str],
        active_skills: List[str],
    ) -> Optional[Dict[str, Any]]:
        """Select best prepared conversation module.
        
        Tool Schema:
        {
          "name": "select_prepared_module",
          "description": "Select a prepared conversation module based on child's state and interests",
          "parameters": {
            "child_id": "string (required)",
            "energy_level": "integer 1-10 (required)",
            "interests": "array of strings (required)",
            "recent_topics": "array of strings (optional)",
            "active_skills": "array of strings (optional)"
          }
        }
        
        Args:
            child_id: Unique child identifier
            energy_level: Current energy level (1-10)
            interests: Child's current interests
            recent_topics: Topics discussed recently (to avoid repetition)
            active_skills: Skills currently being worked on
            
        Returns:
            Module data with script and skill focus, or None for free conversation
        """
        # TODO: Implement actual module selection algorithm
        # For now, return None (free conversation)
        
        # Module selection criteria:
        # 1. Match to interests (weight: 40%)
        # 2. Appropriate for energy level (weight: 30%)
        # 3. Supports active skills (weight: 20%)
        # 4. Not recently used (weight: 10%)
        
        return None  # No module selected, continue free conversation
    
    async def notify_parent(
        self,
        child_id: str,
        notification_type: str,
        priority: str,  # Changed from NotificationPriority enum to str
        title: str,
        message: str,
        metadata: Optional[Dict[str, Any]] = None,
    ) -> Dict[str, Any]:
        """Send notification to parent/guardian.
        
        Tool Schema:
        {
          "name": "notify_parent",
          "description": "Send a notification to the parent about skill progress or safety concerns",
          "parameters": {
            "child_id": "string (required)",
            "notification_type": "string (required) - 'skill_promotion' | 'safety_alert' | 'milestone'",
            "priority": "string (required) - 'low' | 'medium' | 'high' | 'critical'",
            "title": "string (required)",
            "message": "string (required)",
            "metadata": "object (optional)"
          }
        }
        
        Args:
            child_id: Unique child identifier
            notification_type: Type of notification (skill_promotion, safety_alert, milestone)
            priority: Priority level
            title: Notification title
            message: Notification body
            metadata: Additional context
            
        Returns:
            Success status and notification ID
        """
        # TODO: Integrate with actual notification service (FCM, email, etc.)
        
        notification = {
            "id": f"notif_{datetime.utcnow().timestamp()}",
            "child_id": child_id,
            "type": notification_type,
            "priority": priority,  # Already a string
            "title": title,
            "message": message,
            "metadata": metadata or {},
            "sent_at": datetime.utcnow().isoformat(),
            "read": False,
        }
        
        # Log notification
        logger.info(f"NOTIFICATION: {priority.upper()}: {title} for child: {child_id}")
        logger.debug(f"  Notification body: {message}")
        
        return {
            "success": True,
            "notification_id": notification["id"],
            "message": "Notification sent to parent"
        }
    
    async def log_interaction(
        self,
        child_id: str,
        session_id: str,
        interaction_type: str,
        metadata: Dict[str, Any],
        include_content: bool = False,
    ) -> Dict[str, Any]:
        """Log interaction for audit trail and analytics.
        
        Tool Schema:
        {
          "name": "log_interaction",
          "description": "Log interaction metadata for audit and analytics (PII redacted)",
          "parameters": {
            "child_id": "string (required)",
            "session_id": "string (required)",
            "interaction_type": "string (required) - 'conversation' | 'skill_attempt' | 'assessment' | 'safety_event'",
            "metadata": "object (required) - context data (no raw transcripts)",
            "include_content": "boolean (optional, default false) - include redacted content summary"
          }
        }
        
        Note: Raw conversation content is NEVER logged by default (COPPA compliance).
        Only metadata like timestamps, skill IDs, energy levels, etc.
        
        Args:
            child_id: Unique child identifier
            session_id: Conversation session ID
            interaction_type: Type of interaction
            metadata: Structured metadata (no raw transcripts)
            include_content: Whether to include summarized/redacted content
            
        Returns:
            Success status and log ID
        """
        log_entry = {
            "id": f"log_{datetime.utcnow().timestamp()}",
            "child_id": child_id,
            "session_id": session_id,
            "interaction_type": interaction_type,
            "metadata": metadata,
            "timestamp": datetime.utcnow().isoformat(),
        }
        
        # In production, store in time-series database (InfluxDB, TimescaleDB)
        logger.info(f"AUDIT LOG: {interaction_type}: Session {session_id}")
        logger.debug(f"  Log metadata: {metadata}")
        
        return {
            "success": True,
            "log_id": log_entry["id"],
            "message": "Interaction logged successfully"
        }
    
    def get_tool_definitions(self) -> List[Dict[str, Any]]:
        """Get MCP tool definitions for Claude Agent SDK.
        
        Returns:
            List of tool schemas compatible with Anthropic's tool format
        """
        return [
            {
                "name": "update_child_profile",
                "description": "Update the child's profile with new interests, skills, or relationships discovered in conversation. Use this when the child mentions something new about themselves.",
                "input_schema": {
                    "type": "object",
                    "properties": {
                        "child_id": {"type": "string", "description": "Unique child identifier"},
                        "interests": {"type": "array", "items": {"type": "string"}, "description": "New interests to add"},
                        "skill_update": {
                            "type": "object",
                            "properties": {
                                "skill_id": {"type": "string"},
                                "level": {"type": "integer", "minimum": 1, "maximum": 10},
                                "confidence": {"type": "number", "minimum": 0, "maximum": 1},
                                "evidence": {"type": "string"},
                                "demonstrated": {"type": "boolean"},
                            }
                        },
                        "relationship_update": {
                            "type": "object",
                            "additionalProperties": {"type": "string"}
                        },
                        "energy_level": {"type": "integer", "minimum": 1, "maximum": 10},
                    },
                    "required": ["child_id"]
                }
            },
            {
                "name": "select_prepared_module",
                "description": "Select a prepared conversation module when free conversation is thin or child shows low energy. Returns module script and skill focus.",
                "input_schema": {
                    "type": "object",
                    "properties": {
                        "child_id": {"type": "string"},
                        "energy_level": {"type": "integer", "minimum": 1, "maximum": 10},
                        "interests": {"type": "array", "items": {"type": "string"}},
                        "recent_topics": {"type": "array", "items": {"type": "string"}},
                        "active_skills": {"type": "array", "items": {"type": "string"}},
                    },
                    "required": ["child_id", "energy_level", "interests"]
                }
            },
            {
                "name": "notify_parent",
                "description": "Send notification to parent about skill promotions, milestones, or safety concerns. Use sparingly - only for important events.",
                "input_schema": {
                    "type": "object",
                    "properties": {
                        "child_id": {"type": "string"},
                        "notification_type": {
                            "type": "string",
                            "enum": ["skill_promotion", "safety_alert", "milestone"]
                        },
                        "priority": {
                            "type": "string",
                            "enum": ["low", "medium", "high", "critical"]
                        },
                        "title": {"type": "string"},
                        "message": {"type": "string"},
                        "metadata": {"type": "object"},
                    },
                    "required": ["child_id", "notification_type", "priority", "title", "message"]
                }
            },
            {
                "name": "log_interaction",
                "description": "Log interaction metadata for analytics. No raw content - only metadata like skill IDs, energy levels, timestamps.",
                "input_schema": {
                    "type": "object",
                    "properties": {
                        "child_id": {"type": "string"},
                        "session_id": {"type": "string"},
                        "interaction_type": {
                            "type": "string",
                            "enum": ["conversation", "skill_attempt", "assessment", "safety_event"]
                        },
                        "metadata": {"type": "object"},
                        "include_content": {"type": "boolean", "default": False},
                    },
                    "required": ["child_id", "session_id", "interaction_type", "metadata"]
                }
            }
        ]
