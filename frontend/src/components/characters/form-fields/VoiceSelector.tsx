import React from 'react';
import { VOICE_OPTIONS } from '@/lib/constants';

interface VoiceSelectorProps {
  voiceId?: string;
  onVoiceIdChange: (value: string) => void;
  errors?: {
    voice_id?: string;
  };
}

export const VoiceSelector: React.FC<VoiceSelectorProps> = ({
  voiceId,
  onVoiceIdChange,
  errors,
}) => {
  return (
    <div className="space-y-2">
      <label className="block text-sm font-medium text-gray-700">
        Voice <span className="text-gray-500 text-xs">(optional)</span>
      </label>

      <select
        value={voiceId || ''}
        onChange={(e) => onVoiceIdChange(e.target.value)}
        className={`w-full px-3 py-2 border rounded-lg bg-white text-sm ${
          errors?.voice_id
            ? 'border-red-300 bg-red-50'
            : 'border-gray-300'
        } focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-transparent`}
      >
        <option value="">No voice (text only)</option>
        {VOICE_OPTIONS.map((option) => (
          <option key={option.value} value={option.value}>
            {option.label}
          </option>
        ))}
      </select>

      {errors?.voice_id && (
        <p className="text-xs text-red-600">{errors.voice_id}</p>
      )}

      <p className="text-xs text-gray-600">
        Select a text-to-speech voice for this character. Students can enable/disable audio in settings.
      </p>
    </div>
  );
};
