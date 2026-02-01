import { z } from 'zod';
import {
  FIELD_CONSTRAINTS,
  AGE_BAND,
  ENERGY_LEVEL,
} from './constants';

export const characterFormSchema = z.object({
  name: z
    .string()
    .min(FIELD_CONSTRAINTS.name.min, 'Character name is required')
    .max(FIELD_CONSTRAINTS.name.max, `Name must be ${FIELD_CONSTRAINTS.name.max} characters or less`)
    .trim(),

  description: z
    .string()
    .min(FIELD_CONSTRAINTS.description.min, `Description must be at least ${FIELD_CONSTRAINTS.description.min} characters`)
    .max(FIELD_CONSTRAINTS.description.max, `Description must be ${FIELD_CONSTRAINTS.description.max} characters or less`)
    .trim(),

  persona_prompt: z
    .string()
    .min(FIELD_CONSTRAINTS.persona_prompt.min, `Persona prompt must be at least ${FIELD_CONSTRAINTS.persona_prompt.min} characters`)
    .max(FIELD_CONSTRAINTS.persona_prompt.max, `Persona prompt must be ${FIELD_CONSTRAINTS.persona_prompt.max} characters or less`)
    .trim(),

  greeting_message: z
    .string()
    .min(FIELD_CONSTRAINTS.greeting_message.min, `Greeting message must be at least ${FIELD_CONSTRAINTS.greeting_message.min} characters`)
    .max(FIELD_CONSTRAINTS.greeting_message.max, `Greeting message must be ${FIELD_CONSTRAINTS.greeting_message.max} characters or less`)
    .trim(),

  avatar_url: z
    .string()
    .url('Avatar URL must be a valid URL')
    .optional()
    .or(z.literal('')),

  voice_id: z
    .string()
    .optional()
    .or(z.literal('')),

  age_band_min: z
    .number()
    .int('Age must be a whole number')
    .min(AGE_BAND.min, `Minimum age must be at least ${AGE_BAND.min}`)
    .max(AGE_BAND.max, `Minimum age must not exceed ${AGE_BAND.max}`),

  age_band_max: z
    .number()
    .int('Age must be a whole number')
    .min(AGE_BAND.min, `Maximum age must be at least ${AGE_BAND.min}`)
    .max(AGE_BAND.max, `Maximum age must not exceed ${AGE_BAND.max}`),

  base_energy_level: z
    .number()
    .int('Energy level must be a whole number')
    .min(ENERGY_LEVEL.min, `Energy level must be at least ${ENERGY_LEVEL.min}`)
    .max(ENERGY_LEVEL.max, `Energy level must not exceed ${ENERGY_LEVEL.max}`),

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

// Helper function to validate form data (returns error object for backward compatibility)
export const validateCharacterForm = (
  data: unknown
): { errors: ValidationError; isValid: boolean } => {
  try {
    characterFormSchema.parse(data);
    return { errors: {}, isValid: true };
  } catch (error) {
    if (error instanceof z.ZodError) {
      const fieldErrors = error.flatten().fieldErrors as Record<string, string[]>;
      // Convert array of errors to single string per field
      const errorObject: ValidationError = {};
      for (const [key, messages] of Object.entries(fieldErrors)) {
        errorObject[key as keyof ValidationError] = messages[0] || 'Invalid value';
      }
      return { errors: errorObject, isValid: false };
    }
    return {
      errors: { name: 'An error occurred during validation' },
      isValid: false,
    };
  }
};
