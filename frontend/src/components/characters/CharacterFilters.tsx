import React, { useState } from 'react';
import { ChevronDown } from 'lucide-react';
import { Badge } from '@/components/ui/Badge';

export interface CharacterFiltersState {
  activeOnly?: boolean;
  minEnergy?: number;
  maxEnergy?: number;
  tags?: string[];
}

interface CharacterFiltersProps {
  filters: CharacterFiltersState;
  onFiltersChange: (filters: CharacterFiltersState) => void;
  availableTags?: string[];
  disabled?: boolean;
}

export const CharacterFilters: React.FC<CharacterFiltersProps> = ({
  filters,
  onFiltersChange,
  availableTags = [],
  disabled = false,
}) => {
  const [isOpen, setIsOpen] = useState(false);

  const handleToggleActive = () => {
    onFiltersChange({
      ...filters,
      activeOnly: !filters.activeOnly,
    });
  };

  const handleEnergyRangeChange = (min: number, max: number) => {
    onFiltersChange({
      ...filters,
      minEnergy: min,
      maxEnergy: max,
    });
  };

  const handleTagToggle = (tag: string) => {
    const currentTags = filters.tags || [];
    const newTags = currentTags.includes(tag)
      ? currentTags.filter((t) => t !== tag)
      : [...currentTags, tag];

    onFiltersChange({
      ...filters,
      tags: newTags.length > 0 ? newTags : undefined,
    });
  };

  const activeFilterCount = [
    filters.activeOnly ? 1 : 0,
    filters.minEnergy || filters.maxEnergy ? 1 : 0,
    filters.tags && filters.tags.length > 0 ? 1 : 0,
  ].reduce((a, b) => a + b, 0);

  return (
    <div className="relative">
      <button
        type="button"
        onClick={() => setIsOpen(!isOpen)}
        disabled={disabled}
        className={`px-4 py-2 border rounded-lg text-sm font-medium flex items-center gap-2 ${
          activeFilterCount > 0
            ? 'border-indigo-300 bg-indigo-50 text-indigo-900'
            : 'border-gray-300 bg-white text-gray-700 hover:border-gray-400'
        } transition-colors disabled:bg-gray-100 disabled:cursor-not-allowed`}
      >
        <span>Filters</span>
        {activeFilterCount > 0 && (
          <span className="inline-flex items-center justify-center w-5 h-5 text-xs font-bold rounded-full bg-indigo-600 text-white">
            {activeFilterCount}
          </span>
        )}
        <ChevronDown
          size={18}
          className={`transition-transform ${isOpen ? 'transform rotate-180' : ''}`}
        />
      </button>

      {isOpen && (
        <div className="absolute top-full right-0 mt-2 w-80 bg-white border border-gray-300 rounded-lg shadow-lg z-20 p-4 space-y-4">
          {/* Active Status Filter */}
          <div>
            <label className="flex items-center gap-2 cursor-pointer">
              <input
                type="checkbox"
                checked={filters.activeOnly || false}
                onChange={handleToggleActive}
                className="w-4 h-4 rounded border-gray-300 text-indigo-600 focus:ring-indigo-500"
              />
              <span className="text-sm font-medium text-gray-700">Active Only</span>
            </label>
            <p className="text-xs text-gray-600 ml-6 mt-1">Show only active characters</p>
          </div>

          {/* Energy Level Filter */}
          <div className="border-t border-gray-200 pt-4">
            <label className="block text-sm font-medium text-gray-700 mb-2">
              Energy Level
            </label>
            <div className="space-y-2">
              <div className="flex items-center gap-2">
                <span className="text-xs text-gray-600 w-12">Min:</span>
                <input
                  type="number"
                  min="1"
                  max="10"
                  value={filters.minEnergy || 1}
                  onChange={(e) =>
                    handleEnergyRangeChange(
                      Number(e.target.value),
                      filters.maxEnergy || 10
                    )
                  }
                  className="flex-1 px-2 py-1 border border-gray-300 rounded text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500"
                />
              </div>
              <div className="flex items-center gap-2">
                <span className="text-xs text-gray-600 w-12">Max:</span>
                <input
                  type="number"
                  min="1"
                  max="10"
                  value={filters.maxEnergy || 10}
                  onChange={(e) =>
                    handleEnergyRangeChange(
                      filters.minEnergy || 1,
                      Number(e.target.value)
                    )
                  }
                  className="flex-1 px-2 py-1 border border-gray-300 rounded text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500"
                />
              </div>
            </div>
          </div>

          {/* Tags Filter */}
          {availableTags.length > 0 && (
            <div className="border-t border-gray-200 pt-4">
              <label className="block text-sm font-medium text-gray-700 mb-2">
                Tags
              </label>
              <div className="flex flex-wrap gap-2">
                {availableTags.map((tag) => (
                  <button
                    key={tag}
                    type="button"
                    onClick={() => handleTagToggle(tag)}
                    className={`text-xs px-2 py-1 rounded transition-colors ${
                      filters.tags?.includes(tag)
                        ? 'bg-indigo-600 text-white'
                        : 'bg-gray-100 text-gray-700 hover:bg-gray-200'
                    }`}
                  >
                    {tag}
                  </button>
                ))}
              </div>
            </div>
          )}

          {/* Reset Filters */}
          {activeFilterCount > 0 && (
            <div className="border-t border-gray-200 pt-4">
              <button
                type="button"
                onClick={() =>
                  onFiltersChange({
                    activeOnly: undefined,
                    minEnergy: undefined,
                    maxEnergy: undefined,
                    tags: undefined,
                  })
                }
                className="text-sm text-indigo-600 hover:text-indigo-700 font-medium w-full text-center py-1 hover:bg-indigo-50 rounded transition-colors"
              >
                Reset Filters
              </button>
            </div>
          )}
        </div>
      )}
    </div>
  );
};
