import { z } from 'zod';
import {
  CHARACTER_NAME_MAX,
  CHARACTER_DESCRIPTION_MAX,
  PERSONA_PROMPT_MAX,
  GREETING_MESSAGE_MAX,
  AGE_BAND_MIN,
  AGE_BAND_MAX,
  ENERGY_LEVEL_MIN,
  ENERGY_LEVEL_MAX,
} from './constants';

export const characterFormSchema = z.object({
  name: z
    .string()
    .min(1, 'Character name is required')
    .max(CHARACTER_NAME_MAX, `Name must be ${CHARACTER_NAME_MAX} characters or less`)
    .trim(),

  description: z
    .string()
    .min(10, 'Description must be at least 10 characters')
    .max(CHARACTER_DESCRIPTION_MAX, `Description must be ${CHARACTER_DESCRIPTION_MAX} characters or less`)
    .trim(),

  persona_prompt: z
    .string()
    .min(20, 'Persona prompt must be at least 20 characters')
    .max(PERSONA_PROMPT_MAX, `Persona prompt must be ${PERSONA_PROMPT_MAX} characters or less`)
    .trim(),

  greeting_message: z
    .string()
    .min(5, 'Greeting message must be at least 5 characters')
    .max(GREETING_MESSAGE_MAX, `Greeting message must be ${GREETING_MESSAGE_MAX} characters or less`)
    .trim(),

  avatar_url: z
    .string()
    .url('Avatar URL must be a valid URL')
    .optional()
    .or(z.literal('')),

  voice_id: z
    .string()
    .min(1, 'Voice ID is required')
    .optional(),

  age_band_min: z
    .number()
    .int('Age must be a whole number')
    .min(AGE_BAND_MIN, `Minimum age must be at least ${AGE_BAND_MIN}`)
    .max(AGE_BAND_MAX, `Minimum age must not exceed ${AGE_BAND_MAX}`),

  age_band_max: z
    .number()
    .int('Age must be a whole number')
    .min(AGE_BAND_MIN, `Maximum age must be at least ${AGE_BAND_MIN}`)
    .max(AGE_BAND_MAX, `Maximum age must not exceed ${AGE_BAND_MAX}`),

  base_energy_level: z
    .number()
    .int('Energy level must be a whole number')
    .min(ENERGY_LEVEL_MIN, `Energy level must be at least ${ENERGY_LEVEL_MIN}`)
    .max(ENERGY_LEVEL_MAX, `Energy level must not exceed ${ENERGY_LEVEL_MAX}`),

  specialized_interests: z
    .array(z.string())
    .min(1, 'At least one interest is required')
    .nonempty('Interests array cannot be empty'),

  preferred_skills: z
    .array(z.string())
    .min(1, 'At least one skill is required')
    .nonempty('Skills array cannot be empty'),

  is_active: z.boolean().default(true),

  tags: z
    .array(z.string())
    .default([]),
}).refine(
  (data) => data.age_band_min <= data.age_band_max,
  {
    message: 'Minimum age must be less than or equal to maximum age',
    path: ['age_band_min'],
  }
);

export type CharacterFormData = z.infer<typeof characterFormSchema>;

// Validation error type
export type ValidationError = {
  [K in keyof CharacterFormData]?: string;
};

// Helper function to validate form data
export const validateCharacterForm = (data: unknown): ValidationError => {
  try {
    characterFormSchema.parse(data);
    return {};
  } catch (error) {
    if (error instanceof z.ZodError) {
      return error.flatten().fieldErrors as ValidationError;
    }
    return { name: 'An error occurred during validation' };
  }
};
