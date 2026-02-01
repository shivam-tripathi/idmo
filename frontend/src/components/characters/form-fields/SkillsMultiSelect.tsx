import React, { useState } from 'react';
import { ChevronDown } from 'lucide-react';
import { Badge } from '@/components/ui/Badge';
import { SKILL_OPTIONS } from '@/lib/constants';

interface SkillsMultiSelectProps {
  skills: string[];
  onSkillsChange: (skills: string[]) => void;
  errors?: {
    preferred_skills?: string;
  };
}

export const SkillsMultiSelect: React.FC<SkillsMultiSelectProps> = ({
  skills,
  onSkillsChange,
  errors,
}) => {
  const [isOpen, setIsOpen] = useState(false);

  const toggleSkill = (skill: string) => {
    if (skills.includes(skill)) {
      onSkillsChange(skills.filter((s) => s !== skill));
    } else {
      onSkillsChange([...skills, skill]);
    }
  };

  const handleRemoveSkill = (skill: string) => {
    onSkillsChange(skills.filter((s) => s !== skill));
  };

  return (
    <div className="space-y-3">
      <label className="block text-sm font-medium text-gray-700">
        Preferred Skills
        <span className="text-gray-500 text-xs ml-1">(at least 1)</span>
      </label>

      {/* Selected skills as badges */}
      {skills.length > 0 && (
        <div className="flex flex-wrap gap-2">
          {skills.map((skill) => (
            <Badge
              key={skill}
              label={skill}
              variant="secondary"
              onRemove={() => handleRemoveSkill(skill)}
            />
          ))}
        </div>
      )}

      {/* Dropdown trigger */}
      <div className="relative">
        <button
          type="button"
          onClick={() => setIsOpen(!isOpen)}
          className={`w-full px-3 py-2 border rounded-lg text-sm font-medium flex items-center justify-between bg-white ${
            errors?.preferred_skills
              ? 'border-red-300 bg-red-50'
              : 'border-gray-300 hover:border-gray-400'
          } transition-colors`}
        >
          <span className="text-gray-700">
            {skills.length === 0
              ? 'Select skills...'
              : `${skills.length} selected`}
          </span>
          <ChevronDown
            size={18}
            className={`text-gray-600 transition-transform ${
              isOpen ? 'transform rotate-180' : ''
            }`}
          />
        </button>

        {/* Dropdown menu */}
        {isOpen && (
          <div className="absolute top-full left-0 right-0 mt-1 bg-white border border-gray-300 rounded-lg shadow-lg z-10 max-h-64 overflow-y-auto">
            {SKILL_OPTIONS.map((skill) => (
              <label
                key={skill}
                className="flex items-center gap-3 px-3 py-2 hover:bg-indigo-50 cursor-pointer border-b border-gray-100 last:border-0"
              >
                <input
                  type="checkbox"
                  checked={skills.includes(skill)}
                  onChange={() => toggleSkill(skill)}
                  className="w-4 h-4 rounded border-gray-300 text-indigo-600 focus:ring-indigo-500 cursor-pointer"
                />
                <span className="text-sm text-gray-700 flex-1">{skill}</span>
              </label>
            ))}
          </div>
        )}
      </div>

      {/* Error Messages */}
      {errors?.preferred_skills && (
        <p className="text-xs text-red-600">{errors.preferred_skills}</p>
      )}

      {/* Info box */}
      <div className="text-xs text-gray-600 bg-blue-50 p-3 rounded border border-blue-200">
        <p className="font-medium mb-2">Available skills:</p>
        <div className="flex flex-wrap gap-2">
          {SKILL_OPTIONS.map((skill) => (
            <span key={skill} className="text-blue-700 bg-blue-100 px-2 py-1 rounded text-xs">
              {skill}
            </span>
          ))}
        </div>
      </div>
    </div>
  );
};
