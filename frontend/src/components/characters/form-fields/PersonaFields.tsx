import React from 'react';
import { Textarea } from '@/components/ui/Textarea';
import { FIELD_CONSTRAINTS } from '@/lib/constants';

interface PersonaFieldsProps {
  personaPrompt: string;
  onPersonaPromptChange: (value: string) => void;
  errors?: {
    persona_prompt?: string;
  };
}

export const PersonaFields: React.FC<PersonaFieldsProps> = ({
  personaPrompt,
  onPersonaPromptChange,
  errors,
}) => {
  return (
    <div className="space-y-4">
      <h3 className="font-semibold text-gray-900">Persona & Behavior</h3>

      <Textarea
        label="Persona Prompt"
        placeholder="Detailed system prompt describing the character's personality, speaking style, teaching approach, and interactions with students..."
        value={personaPrompt}
        onChange={(e) => onPersonaPromptChange(e.target.value)}
        maxLength={FIELD_CONSTRAINTS.persona_prompt.max}
        error={errors?.persona_prompt}
        helperText={`Provide detailed instructions for how this character should behave and respond. ${FIELD_CONSTRAINTS.persona_prompt.min}-${FIELD_CONSTRAINTS.persona_prompt.max} characters.`}
        required
      />

      <div className="text-xs text-gray-600 bg-blue-50 p-3 rounded border border-blue-200">
        <p className="font-medium mb-1">💡 Tips for effective personas:</p>
        <ul className="list-disc list-inside space-y-1">
          <li>Define communication style (friendly, encouraging, challenging)</li>
          <li>Specify teaching methodology (Socratic, storytelling, hands-on)</li>
          <li>Include personality traits and quirks</li>
          <li>Mention topics of expertise and interests</li>
          <li>Define how the character responds to different student levels</li>
        </ul>
      </div>
    </div>
  );
};
