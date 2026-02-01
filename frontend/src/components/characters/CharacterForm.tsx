import React, { useState, useEffect } from 'react';
import type { Character, CharacterFormData } from '@/services/api';
import { Button } from '@/components/ui/Button';
import { BasicInfoFields } from './form-fields/BasicInfoFields';
import { PersonaFields } from './form-fields/PersonaFields';
import { VoiceSelector } from './form-fields/VoiceSelector';
import { AgeBandSlider } from './form-fields/AgeBandSlider';
import { EnergyLevelSlider } from './form-fields/EnergyLevelSlider';
import { InterestsTagInput } from './form-fields/InterestsTagInput';
import { SkillsMultiSelect } from './form-fields/SkillsMultiSelect';
import { MetadataFields } from './form-fields/MetadataFields';
import { validateCharacterForm } from '@/lib/validators';

interface CharacterFormProps {
  character?: Character;
  onSubmit: (data: CharacterFormData) => Promise<void>;
  onCancel: () => void;
  isLoading?: boolean;
}

export const CharacterForm: React.FC<CharacterFormProps> = ({
  character,
  onSubmit,
  onCancel,
  isLoading = false,
}) => {
  const [formData, setFormData] = useState<CharacterFormData>({
    name: '',
    description: '',
    persona_prompt: '',
    greeting_message: '',
    avatar_url: '',
    voice_id: '',
    age_band_min: 4,
    age_band_max: 12,
    base_energy_level: 5,
    specialized_interests: [],
    preferred_skills: [],
    is_active: true,
    tags: [],
  });

  const [errors, setErrors] = useState<Record<string, string>>({});
  const [touched, setTouched] = useState<Record<string, boolean>>({});
  const [isSubmitting, setIsSubmitting] = useState(false);

  // Initialize form with character data if editing
  useEffect(() => {
    if (character) {
      setFormData({
        name: character.name,
        description: character.description,
        persona_prompt: character.persona_prompt,
        greeting_message: character.greeting_message,
        avatar_url: character.avatar_url || '',
        voice_id: character.voice_id || '',
        age_band_min: character.age_band_min,
        age_band_max: character.age_band_max,
        base_energy_level: character.base_energy_level,
        specialized_interests: character.specialized_interests,
        preferred_skills: character.preferred_skills,
        is_active: character.is_active,
        tags: character.tags,
      });
    }
  }, [character]);

  const validateForm = () => {
    const validation = validateCharacterForm(formData);
    setErrors(validation.errors);
    return validation.isValid;
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();

    if (!validateForm()) {
      return;
    }

    setIsSubmitting(true);
    try {
      await onSubmit(formData);
    } finally {
      setIsSubmitting(false);
    }
  };

  const handleBlur = (field: string) => {
    setTouched({ ...touched, [field]: true });
  };

  const displayErrors = (field: string) => {
    return touched[field] ? errors[field] : undefined;
  };

  return (
    <form onSubmit={handleSubmit} className="space-y-8">
      {/* Basic Information */}
      <BasicInfoFields
        name={formData.name}
        description={formData.description}
        greetingMessage={formData.greeting_message}
        avatarUrl={formData.avatar_url}
        onNameChange={(value) => setFormData({ ...formData, name: value })}
        onDescriptionChange={(value) => setFormData({ ...formData, description: value })}
        onGreetingChange={(value) => setFormData({ ...formData, greeting_message: value })}
        onAvatarUrlChange={(value) => setFormData({ ...formData, avatar_url: value })}
        errors={{
          name: displayErrors('name'),
          description: displayErrors('description'),
          greeting_message: displayErrors('greeting_message'),
          avatar_url: displayErrors('avatar_url'),
        }}
      />

      <hr className="border-gray-200" />

      {/* Persona & Behavior */}
      <PersonaFields
        personaPrompt={formData.persona_prompt}
        onPersonaPromptChange={(value) => setFormData({ ...formData, persona_prompt: value })}
        errors={{
          persona_prompt: displayErrors('persona_prompt'),
        }}
      />

      <hr className="border-gray-200" />

      {/* Voice Settings */}
      <div>
        <h3 className="font-semibold text-gray-900 mb-4">Voice & Audio</h3>
        <VoiceSelector
          voiceId={formData.voice_id}
          onVoiceIdChange={(value) => setFormData({ ...formData, voice_id: value })}
          errors={{
            voice_id: displayErrors('voice_id'),
          }}
        />
      </div>

      <hr className="border-gray-200" />

      {/* Character Traits */}
      <div className="space-y-6">
        <h3 className="font-semibold text-gray-900">Character Traits</h3>

        <AgeBandSlider
          minAge={formData.age_band_min}
          maxAge={formData.age_band_max}
          onMinAgeChange={(value) => setFormData({ ...formData, age_band_min: value })}
          onMaxAgeChange={(value) => setFormData({ ...formData, age_band_max: value })}
          errors={{
            age_band_min: displayErrors('age_band_min'),
            age_band_max: displayErrors('age_band_max'),
          }}
        />

        <EnergyLevelSlider
          energyLevel={formData.base_energy_level}
          onEnergyLevelChange={(value) => setFormData({ ...formData, base_energy_level: value })}
          errors={{
            base_energy_level: displayErrors('base_energy_level'),
          }}
        />
      </div>

      <hr className="border-gray-200" />

      {/* Interests & Skills */}
      <div className="space-y-6">
        <h3 className="font-semibold text-gray-900">Interests & Skills</h3>

        <InterestsTagInput
          interests={formData.specialized_interests}
          onInterestsChange={(value) => setFormData({ ...formData, specialized_interests: value })}
          errors={{
            specialized_interests: displayErrors('specialized_interests'),
          }}
        />

        <SkillsMultiSelect
          skills={formData.preferred_skills}
          onSkillsChange={(value) => setFormData({ ...formData, preferred_skills: value })}
          errors={{
            preferred_skills: displayErrors('preferred_skills'),
          }}
        />
      </div>

      <hr className="border-gray-200" />

      {/* Metadata & Status */}
      <MetadataFields
        tags={formData.tags}
        isActive={formData.is_active}
        onTagsChange={(value) => setFormData({ ...formData, tags: value })}
        onActiveChange={(value) => setFormData({ ...formData, is_active: value })}
        errors={{
          tags: displayErrors('tags'),
        }}
      />

      {/* Form Actions */}
      <div className="flex gap-3 justify-end pt-4 border-t border-gray-200">
        <Button
          type="button"
          variant="ghost"
          onClick={onCancel}
          disabled={isSubmitting || isLoading}
        >
          Cancel
        </Button>
        <Button
          type="submit"
          variant="primary"
          disabled={isSubmitting || isLoading}
          isLoading={isSubmitting || isLoading}
        >
          {character ? 'Update Character' : 'Create Character'}
        </Button>
      </div>
    </form>
  );
};
