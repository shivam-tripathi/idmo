import React from 'react';
import { AlertCircle, Users } from 'lucide-react';
import type { Character } from '@/services/api';
import { CharacterCard } from './CharacterCard';
import { LoadingSkeleton } from '../ui/LoadingSkeleton';

interface CharacterListProps {
  characters: Character[];
  loading: boolean;
  error?: string;
  onEdit: (character: Character) => void;
  onDelete: (id: string) => void;
  onToggleActive: (id: string, active: boolean) => void;
  viewMode?: 'grid' | 'list';
}

export const CharacterList: React.FC<CharacterListProps> = ({
  characters,
  loading,
  error,
  onEdit,
  onDelete,
  onToggleActive,
  viewMode = 'grid',
}) => {
  if (loading && characters.length === 0) {
    return (
      <div className={`grid gap-6 ${viewMode === 'grid' ? 'grid-cols-1 md:grid-cols-2 lg:grid-cols-3' : 'grid-cols-1'}`}>
        {[1, 2, 3, 4, 5, 6].map((i) => (
          <LoadingSkeleton key={i} type="card" />
        ))}
      </div>
    );
  }

  if (error) {
    return (
      <div className="bg-red-50 border border-red-200 rounded-lg p-6 flex items-start gap-3">
        <AlertCircle className="text-red-600 mt-0.5 flex-shrink-0" size={24} />
        <div>
          <h3 className="font-semibold text-red-900">Error Loading Characters</h3>
          <p className="text-red-700 text-sm mt-1">{error}</p>
        </div>
      </div>
    );
  }

  if (characters.length === 0) {
    return (
      <div className="text-center py-12">
        <Users size={48} className="mx-auto text-gray-400 mb-4" />
        <h3 className="text-lg font-semibold text-gray-900">No Characters Yet</h3>
        <p className="text-gray-600 mt-1">Create your first character to get started.</p>
      </div>
    );
  }

  return (
    <div
      className={`grid gap-6 ${
        viewMode === 'grid'
          ? 'grid-cols-1 md:grid-cols-2 lg:grid-cols-3'
          : 'grid-cols-1'
      }`}
    >
      {characters.map((character) => (
        <CharacterCard
          key={character.id}
          character={character}
          onEdit={onEdit}
          onDelete={onDelete}
          onToggleActive={onToggleActive}
          isLoading={loading}
        />
      ))}
    </div>
  );
};
