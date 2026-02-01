import React, { useState } from 'react';
import { X } from 'lucide-react';
import { Badge } from '@/components/ui/Badge';
import { INTEREST_OPTIONS } from '@/lib/constants';

interface InterestsTagInputProps {
  interests: string[];
  onInterestsChange: (interests: string[]) => void;
  errors?: {
    specialized_interests?: string;
  };
}

export const InterestsTagInput: React.FC<InterestsTagInputProps> = ({
  interests,
  onInterestsChange,
  errors,
}) => {
  const [inputValue, setInputValue] = useState('');
  const [showSuggestions, setShowSuggestions] = useState(false);

  const availableInterests = INTEREST_OPTIONS.filter(
    (interest) => !interests.includes(interest)
  );

  const handleAddInterest = (interest: string) => {
    onInterestsChange([...interests, interest]);
    setInputValue('');
    setShowSuggestions(false);
  };

  const handleRemoveInterest = (interest: string) => {
    onInterestsChange(interests.filter((i) => i !== interest));
  };

  const handleKeyDown = (e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'Enter' && inputValue.trim()) {
      e.preventDefault();
      if (!interests.includes(inputValue.trim())) {
        handleAddInterest(inputValue.trim());
      }
    }
  };

  const filteredSuggestions = availableInterests.filter((interest) =>
    interest.toLowerCase().includes(inputValue.toLowerCase())
  );

  return (
    <div className="space-y-3">
      <label className="block text-sm font-medium text-gray-700">
        Specialized Interests
        <span className="text-gray-500 text-xs ml-1">(at least 1)</span>
      </label>

      {/* Current interests as badges */}
      {interests.length > 0 && (
        <div className="flex flex-wrap gap-2">
          {interests.map((interest) => (
            <Badge
              key={interest}
              label={interest}
              variant="accent"
              onRemove={() => handleRemoveInterest(interest)}
            />
          ))}
        </div>
      )}

      {/* Input field */}
      <div className="relative">
        <input
          type="text"
          value={inputValue}
          onChange={(e) => {
            setInputValue(e.target.value);
            setShowSuggestions(true);
          }}
          onKeyDown={handleKeyDown}
          onFocus={() => setShowSuggestions(true)}
          placeholder="Type an interest and press Enter..."
          className={`w-full px-3 py-2 border rounded-lg text-sm ${
            errors?.specialized_interests
              ? 'border-red-300 bg-red-50'
              : 'border-gray-300'
          } focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-transparent`}
        />

        {/* Suggestions dropdown */}
        {showSuggestions && filteredSuggestions.length > 0 && (
          <div className="absolute top-full left-0 right-0 mt-1 bg-white border border-gray-300 rounded-lg shadow-lg z-10 max-h-48 overflow-y-auto">
            {filteredSuggestions.map((interest) => (
              <button
                key={interest}
                type="button"
                onClick={() => handleAddInterest(interest)}
                className="w-full text-left px-3 py-2 hover:bg-indigo-50 text-sm text-gray-700 border-b border-gray-100 last:border-0"
              >
                {interest}
              </button>
            ))}
          </div>
        )}
      </div>

      {/* Error Messages */}
      {errors?.specialized_interests && (
        <p className="text-xs text-red-600">{errors.specialized_interests}</p>
      )}

      {/* Suggestions info */}
      {interests.length === 0 && (
        <div className="text-xs text-gray-600 bg-gray-50 p-3 rounded border border-gray-200">
          <p className="font-medium mb-2">Popular interests:</p>
          <div className="flex flex-wrap gap-2">
            {INTEREST_OPTIONS.slice(0, 6).map((interest) => (
              <button
                key={interest}
                type="button"
                onClick={() => handleAddInterest(interest)}
                className="text-indigo-600 hover:text-indigo-700 hover:underline text-xs"
              >
                {interest}
              </button>
            ))}
            {INTEREST_OPTIONS.length > 6 && (
              <span className="text-gray-500 text-xs">
                +{INTEREST_OPTIONS.length - 6} more
              </span>
            )}
          </div>
        </div>
      )}
    </div>
  );
};
