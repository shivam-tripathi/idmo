import { useState, useCallback, useEffect } from 'react';
import type { Character, CharacterFormData } from '@/services/api';
import { validateCharacterForm } from '@/lib/validators';

interface UseCharacterFormReturn {
  formData: CharacterFormData;
  errors: Record<string, string>;
  touched: Record<string, boolean>;
  setFieldValue: (field: keyof CharacterFormData, value: any) => void;
  setFieldTouched: (field: keyof CharacterFormData, isTouched: boolean) => void;
  validate: () => boolean;
  reset: () => void;
  setInitialValues: (character: Character) => void;
}

const INITIAL_FORM_DATA: CharacterFormData = {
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
};

export const useCharacterForm = (): UseCharacterFormReturn => {
  const [formData, setFormData] = useState<CharacterFormData>(INITIAL_FORM_DATA);
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [touched, setTouched] = useState<Record<string, boolean>>({});

  const setFieldValue = useCallback((field: keyof CharacterFormData, value: any) => {
    setFormData((prev) => ({
      ...prev,
      [field]: value,
    }));
    // Clear error for this field when user starts typing
    if (errors[field]) {
      setErrors((prev) => {
        const newErrors = { ...prev };
        delete newErrors[field];
        return newErrors;
      });
    }
  }, [errors]);

  const setFieldTouched = useCallback((field: keyof CharacterFormData, isTouched: boolean) => {
    setTouched((prev) => ({
      ...prev,
      [field]: isTouched,
    }));
  }, []);

  const validate = useCallback(() => {
    const validation = validateCharacterForm(formData);
    setErrors(validation.errors);
    return validation.isValid;
  }, [formData]);

  const reset = useCallback(() => {
    setFormData(INITIAL_FORM_DATA);
    setErrors({});
    setTouched({});
  }, []);

  const setInitialValues = useCallback((character: Character) => {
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
    setErrors({});
    setTouched({});
  }, []);

  return {
    formData,
    errors,
    touched,
    setFieldValue,
    setFieldTouched,
    validate,
    reset,
    setInitialValues,
  };
};
