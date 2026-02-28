"""Base interface for LLM service providers."""
from typing import AsyncGenerator, Optional, Dict, Any, List, Protocol
from app.schemas import ChildProfile

class BaseLLMService(Protocol):
    """Common interface for all LLM backends (Claude, Google ADK, OpenAI, etc.)."""

    async def stream_conversation(
        self,
        child_id: str,
        user_message: str,
        conversation_history: List[Dict[str, str]],
        child_profile: Optional[ChildProfile] = None,
        character_id: Optional[str] = None,
        system_prompt: Optional[str] = None,
    ) -> AsyncGenerator[str, None]:
        """Stream a conversation response from the LLM."""
        ...

    async def get_conversation_response(
        self,
        child_id: str,
        user_message: str,
        conversation_history: List[Dict[str, str]],
        child_profile: Optional[ChildProfile] = None,
        character_id: Optional[str] = None,
        system_prompt: Optional[str] = None,
    ) -> Dict[str, Any]:
        """Get a complete conversation response (non-streaming)."""
        ...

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
        """Get a complete response directly from audio input when supported."""
        ...

    async def get_completion(
        self,
        messages: List[Dict[str, str]],
        system_prompt: Optional[str] = None,
        max_tokens: Optional[int] = None,
        temperature: Optional[float] = None,
        model: Optional[str] = None,
    ) -> str:
        """Get a non-streaming raw text completion from the LLM."""
        ...

    async def build_system_prompt(
        self, 
        child_profile: Optional[ChildProfile],
        character_id: Optional[str] = None
    ) -> str:
        """Build the system prompt based on context."""
        ...

    async def run_assessment(
        self,
        child_id: str,
        skill_id: str,
        skill_name: str,
        conversation_context: List[Dict[str, str]],
    ) -> Dict[str, Any]:
        """Run a rubric-based skill assessment."""
        ...
