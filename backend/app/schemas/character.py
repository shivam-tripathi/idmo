from typing import Optional, List, Dict
from datetime import datetime
from pydantic import BaseModel, Field

class Character(BaseModel):
    """Schema for AI Characters (Personas) created in Admin UI."""
    id: str = Field(..., description="Unique character identifier")
    name: str = Field(..., description="Display name of the character")
    description: str = Field(..., description="Short description for the Admin UI")
    
    # Persona Details
    persona_prompt: str = Field(..., description="The system prompt snippet that defines personality")
    greeting_message: str = Field(..., description="Initial message the character says")
    
    # Visuals & Audio
    avatar_url: Optional[str] = Field(None, description="URL to character image")
    voice_id: Optional[str] = Field(None, description="ID for Text-to-Speech voice")
    ui_primary_color: Optional[str] = Field(
        None, description="Primary UX color hex (e.g. #3F51B5)"
    )
    ui_secondary_color: Optional[str] = Field(
        None, description="Secondary UX color hex (e.g. #5C6BC0)"
    )
    
    # Behavioral Config
    age_band_min: int = Field(default=6, ge=4, le=12)
    age_band_max: int = Field(default=10, ge=4, le=12)
    base_energy_level: int = Field(default=7, ge=1, le=10)
    
    # Interests/Skills Focus
    specialized_interests: List[str] = Field(default_factory=list)
    preferred_skills: List[str] = Field(default_factory=list)
    
    # Metadata
    is_active: bool = Field(default=True)
    tags: List[str] = Field(default_factory=list)

    # Timestamps
    created_at: Optional[datetime] = Field(None, description="When the character was created")
    updated_at: Optional[datetime] = Field(None, description="When the character was last updated")
    deleted_at: Optional[datetime] = Field(None, description="When the character was soft-deleted")

class CharacterCreate(BaseModel):
    """Schema for creating a new character."""
    name: str
    description: str
    persona_prompt: str
    greeting_message: str
    avatar_url: Optional[str] = None
    voice_id: Optional[str] = None
    ui_primary_color: Optional[str] = None
    ui_secondary_color: Optional[str] = None
    age_band_min: int = 6
    age_band_max: int = 10
    specialized_interests: List[str] = []
    preferred_skills: List[str] = []

class CharacterUpdate(BaseModel):
    """Schema for updating an existing character."""
    name: Optional[str] = None
    description: Optional[str] = None
    persona_prompt: Optional[str] = None
    greeting_message: Optional[str] = None
    avatar_url: Optional[str] = None
    voice_id: Optional[str] = None
    ui_primary_color: Optional[str] = None
    ui_secondary_color: Optional[str] = None
    is_active: Optional[bool] = None
