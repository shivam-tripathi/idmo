// Voice options for TTS
export const VOICE_OPTIONS = [
  { value: 'en-US-Neural2-A', label: 'Male Voice A' },
  { value: 'en-US-Neural2-B', label: 'Female Voice B' },
  { value: 'en-US-Neural2-C', label: 'Male Voice C' },
  { value: 'en-US-Neural2-D', label: 'Female Voice D' },
  { value: 'en-US-Neural2-E', label: 'Female Voice E' },
];

// Available skills for character training (as strings for form components)
export const SKILL_OPTIONS = [
  'causal_reasoning',
  'pattern_recognition',
  'structural_thinking',
  'hypothesis_testing',
  'perspective_taking',
  'comparison',
  'sequencing',
  'classification',
  'prediction',
];

// Common interests for characters
export const INTEREST_OPTIONS = [
  'space',
  'robots',
  'planets',
  'animals',
  'forests',
  'nature',
  'technology',
  'adventure',
  'science',
  'exploration',
  'mysteries',
  'storytelling',
];

// Age band constraints
export const AGE_BAND = {
  min: 4,
  max: 12,
};

// Energy level constraints
export const ENERGY_LEVEL = {
  min: 1,
  max: 10,
};

// Form field constraints
export const FIELD_CONSTRAINTS = {
  name: { min: 1, max: 50 },
  description: { min: 10, max: 200 },
  persona_prompt: { min: 20, max: 2000 },
  greeting_message: { min: 5, max: 200 },
  avatar_url: { min: 0, max: 500 },
};

// Backwards compatibility exports (deprecated, use FIELD_CONSTRAINTS instead)
export const CHARACTER_NAME_MAX = 50;
export const CHARACTER_DESCRIPTION_MAX = 200;
export const PERSONA_PROMPT_MAX = 2000;
export const GREETING_MESSAGE_MAX = 200;

// Toast duration (ms)
export const TOAST_DURATION = 4000;

// Initial state for character filters
export const initialFilters = {
  search: '',
  activeOnly: false,
  minEnergy: 1,
  maxEnergy: 10,
  tags: [],
};

// Initial state for character form
export const initialFormData = {
  name: '',
  description: '',
  persona_prompt: '',
  greeting_message: '',
  avatar_url: '',
  voice_id: 'en-US-Neural2-A',
  age_band_min: 6,
  age_band_max: 10,
  base_energy_level: 7,
  specialized_interests: [],
  preferred_skills: [],
  is_active: true,
  tags: [],
};
