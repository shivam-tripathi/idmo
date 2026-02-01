import React from 'react';
import { Edit2, Trash2, User, Activity, Brain, Star, Tag } from 'lucide-react';
import type { Character } from '@/services/api';
import { Badge } from '../ui/Badge';
import { Button } from '../ui/Button';
import { Card } from '../ui/Card';
import { Toggle } from '../ui/Toggle';
import { cn } from '@/lib/utils';

interface CharacterCardProps {
  character: Character;
  onEdit: (character: Character) => void;
  onDelete: (id: string) => void;
  onToggleActive: (id: string, active: boolean) => void;
  isLoading?: boolean;
}

export const CharacterCard: React.FC<CharacterCardProps> = ({
  character,
  onEdit,
  onDelete,
  onToggleActive,
  isLoading = false,
}) => {
  const handleDelete = () => {
    if (confirm(`Delete character "${character.name}"? This cannot be undone.`)) {
      onDelete(character.id);
    }
  };

  return (
    <Card className="flex flex-col gap-4 hover:shadow-lg transition-shadow">
      {/* Avatar */}
      <div className="flex items-center justify-center h-32 bg-gradient-to-br from-indigo-100 to-indigo-50 rounded-lg overflow-hidden">
        {character.avatar_url ? (
          <img
            src={character.avatar_url}
            alt={character.name}
            className="w-full h-full object-cover"
          />
        ) : (
          <div className="flex items-center justify-center w-full h-full bg-indigo-200">
            <span className="text-indigo-700 text-4xl font-bold">
              {character.name.charAt(0).toUpperCase()}
            </span>
          </div>
        )}
      </div>

      {/* Content */}
      <div className="flex-1">
        <h3 className="text-lg font-semibold text-gray-900">{character.name}</h3>
        <p className="text-sm text-gray-600 mt-1 line-clamp-2">{character.description}</p>

        {/* Badges */}
        <div className="flex flex-wrap gap-2 mt-3">
          <Badge
            label={`${character.age_band_min}-${character.age_band_max} yrs`}
            variant="secondary"
          />
          <Badge
            label={`Energy: ${character.base_energy_level}/10`}
            variant={
              character.base_energy_level >= 8
                ? 'accent'
                : character.base_energy_level >= 5
                ? 'secondary'
                : 'default'
            }
          />
          {character.is_active ? (
            <Badge label="Active" variant="secondary" />
          ) : (
            <Badge label="Inactive" variant="danger" />
          )}
        </div>

        {/* Greeting Preview */}
        <div className="mt-3 p-2 bg-gray-50 rounded text-sm text-gray-700 italic border-l-2 border-indigo-300">
          "{character.greeting_message}"
        </div>

        {/* Skills & Interests */}
        {(character.specialized_interests.length > 0 ||
          character.preferred_skills.length > 0) && (
          <div className="mt-3 space-y-2">
            {character.specialized_interests.length > 0 && (
              <div>
                <p className="text-xs font-medium text-gray-600">Interests:</p>
                <div className="flex flex-wrap gap-1 mt-1">
                  {character.specialized_interests.slice(0, 3).map((interest) => (
                    <Badge
                      key={interest}
                      label={interest}
                      variant="default"
                      className="text-xs"
                    />
                  ))}
                  {character.specialized_interests.length > 3 && (
                    <span className="text-xs text-gray-500">
                      +{character.specialized_interests.length - 3} more
                    </span>
                  )}
                </div>
              </div>
            )}
          </div>
        )}
      </div>

      {/* Active Toggle */}
      <div className="pt-3 border-t border-gray-200">
        <Toggle
          label="Active"
          checked={character.is_active}
          onChange={(active) => onToggleActive(character.id, active)}
          disabled={isLoading}
        />
      </div>

      {/* Actions */}
      <div className="flex gap-2">
        <Button
          variant="secondary"
          size="sm"
          icon={<Edit2 size={16} />}
          onClick={() => onEdit(character)}
          disabled={isLoading}
          className="flex-1"
        >
          Edit
        </Button>
        <Button
          variant="danger"
          size="sm"
          icon={<Trash2 size={16} />}
          onClick={handleDelete}
          disabled={isLoading}
          className="flex-1"
        >
          Delete
        </Button>
      </div>

      {/* Metadata */}
      {character.updated_at && (
        <div className="text-xs text-gray-500">
          Updated: {new Date(character.updated_at).toLocaleDateString()}
        </div>
      )}
    </Card>
  );
};
