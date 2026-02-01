import React, { useState } from 'react';
import { Badge } from '@/components/ui/Badge';
import { Toggle } from '@/components/ui/Toggle';

interface MetadataFieldsProps {
  tags: string[];
  isActive: boolean;
  onTagsChange: (tags: string[]) => void;
  onActiveChange: (active: boolean) => void;
  errors?: {
    tags?: string;
  };
}

export const MetadataFields: React.FC<MetadataFieldsProps> = ({
  tags,
  isActive,
  onTagsChange,
  onActiveChange,
  errors,
}) => {
  const [tagInput, setTagInput] = useState('');

  const handleAddTag = () => {
    if (tagInput.trim() && !tags.includes(tagInput.trim())) {
      onTagsChange([...tags, tagInput.trim()]);
      setTagInput('');
    }
  };

  const handleRemoveTag = (tag: string) => {
    onTagsChange(tags.filter((t) => t !== tag));
  };

  const handleKeyDown = (e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'Enter') {
      e.preventDefault();
      handleAddTag();
    }
  };

  return (
    <div className="space-y-6">
      <h3 className="font-semibold text-gray-900">Metadata & Status</h3>

      {/* Active Status Toggle */}
      <div>
        <Toggle
          label="Active"
          checked={isActive}
          onChange={onActiveChange}
          helperText={
            isActive
              ? 'This character is available for students'
              : 'This character is not available for students'
          }
        />
      </div>

      {/* Tags */}
      <div className="space-y-3">
        <label className="block text-sm font-medium text-gray-700">
          Tags <span className="text-gray-500 text-xs">(optional)</span>
        </label>

        {/* Current tags as badges */}
        {tags.length > 0 && (
          <div className="flex flex-wrap gap-2">
            {tags.map((tag) => (
              <Badge
                key={tag}
                label={tag}
                variant="default"
                onRemove={() => handleRemoveTag(tag)}
              />
            ))}
          </div>
        )}

        {/* Tag input */}
        <div className="flex gap-2">
          <input
            type="text"
            value={tagInput}
            onChange={(e) => setTagInput(e.target.value)}
            onKeyDown={handleKeyDown}
            placeholder="e.g., adventure, puzzle, science..."
            className="flex-1 px-3 py-2 border border-gray-300 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
          />
          <button
            type="button"
            onClick={handleAddTag}
            disabled={!tagInput.trim()}
            className="px-4 py-2 bg-indigo-600 text-white rounded-lg text-sm font-medium hover:bg-indigo-700 disabled:bg-gray-300 disabled:cursor-not-allowed transition-colors"
          >
            Add
          </button>
        </div>

        {errors?.tags && (
          <p className="text-xs text-red-600">{errors.tags}</p>
        )}

        <p className="text-xs text-gray-600">
          Add tags to help categorize and organize characters. Press Enter or click Add.
        </p>
      </div>
    </div>
  );
};
