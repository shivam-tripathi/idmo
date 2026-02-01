// Voice options for TTS
export const VOICE_OPTIONS = [
  { value: 'en-US-Neural2-A', label: 'Male Voice A' },
  { value: 'en-US-Neural2-B', label: 'Female Voice B' },
  { value: 'en-US-Neural2-C', label: 'Male Voice C' },
  { value: 'en-US-Neural2-D', label: 'Female Voice D' },
  { value: 'en-US-Neural2-E', label: 'Female Voice E' },
];

// Available skills for character training
export const SKILL_OPTIONS = [
  { value: 'causal_reasoning', label: 'Causal Reasoning' },
  { value: 'pattern_recognition', label: 'Pattern Recognition' },
  { value: 'structural_thinking', label: 'Structural Thinking' },
  { value: 'hypothesis_testing', label: 'Hypothesis Testing' },
  { value: 'perspective_taking', label: 'Perspective Taking' },
  { value: 'comparison', label: 'Comparison' },
  { value: 'sequencing', label: 'Sequencing' },
  { value: 'classification', label: 'Classification' },
  { value: 'prediction', label: 'Prediction' },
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
export const AGE_BAND_MIN = 4;
export const AGE_BAND_MAX = 12;

// Energy level constraints
export const ENERGY_LEVEL_MIN = 1;
export const ENERGY_LEVEL_MAX = 10;

// Form field constraints
export const CHARACTER_NAME_MAX = 50;
export const CHARACTER_DESCRIPTION_MAX = 200;
export const PERSONA_PROMPT_MAX = 2000;
export const GREETING_MESSAGE_MAX = 200;

// Toast duration (ms)
export const TOAST_DURATION = 4000;
