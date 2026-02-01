import React, { useState, useMemo } from 'react';
import { Plus } from 'lucide-react';
import type { Character, CharacterFormData } from '@/services/api';
import { Button } from '@/components/ui/Button';
import { Modal } from '@/components/ui/Modal';
import { CharacterForm } from '@/components/characters/CharacterForm';
import { CharacterList } from '@/components/characters/CharacterList';
import { CharacterSearch } from '@/components/characters/CharacterSearch';
import { CharacterFilters } from '@/components/characters/CharacterFilters';
import type { CharacterFiltersState } from '@/components/characters/CharacterFilters';
import { useCharacters } from '@/hooks/useCharacters';

const Dashboard: React.FC = () => {
  const {
    characters,
    loading,
    error,
    createCharacter,
    updateCharacter,
    deleteCharacter,
    toggleActiveCharacter,
  } = useCharacters();

  const [showModal, setShowModal] = useState(false);
  const [editingCharacter, setEditingCharacter] = useState<Character | null>(null);
  const [searchQuery, setSearchQuery] = useState('');
  const [filters, setFilters] = useState<CharacterFiltersState>({});
  const [viewMode, setViewMode] = useState<'grid' | 'list'>('grid');

  // Extract unique tags from all characters
  const availableTags = useMemo(() => {
    const tags = new Set<string>();
    characters.forEach((char) => {
      char.tags.forEach((tag) => tags.add(tag));
    });
    return Array.from(tags).sort();
  }, [characters]);

  // Filter characters based on search and filters
  const filteredCharacters = useMemo(() => {
    return characters.filter((char) => {
      // Search filter
      if (searchQuery) {
        const query = searchQuery.toLowerCase();
        const matchesSearch =
          char.name.toLowerCase().includes(query) ||
          char.description.toLowerCase().includes(query) ||
          char.tags.some((tag) => tag.toLowerCase().includes(query));
        if (!matchesSearch) return false;
      }

      // Active filter
      if (filters.activeOnly && !char.is_active) {
        return false;
      }

      // Energy level filter
      if (filters.minEnergy && char.base_energy_level < filters.minEnergy) {
        return false;
      }
      if (filters.maxEnergy && char.base_energy_level > filters.maxEnergy) {
        return false;
      }

      // Tags filter
      if (filters.tags && filters.tags.length > 0) {
        const hasTag = filters.tags.some((tag) => char.tags.includes(tag));
        if (!hasTag) return false;
      }

      return true;
    });
  }, [characters, searchQuery, filters]);

  const handleCreateNew = () => {
    setEditingCharacter(null);
    setShowModal(true);
  };

  const handleEdit = (character: Character) => {
    setEditingCharacter(character);
    setShowModal(true);
  };

  const handleFormSubmit = async (data: CharacterFormData) => {
    try {
      if (editingCharacter) {
        await updateCharacter(editingCharacter.id, data);
      } else {
        await createCharacter(data);
      }
      setShowModal(false);
      setEditingCharacter(null);
    } catch (err) {
      console.error('Error saving character:', err);
    }
  };

  const handleCloseModal = () => {
    setShowModal(false);
    setEditingCharacter(null);
  };

  return (
    <div className="min-h-screen bg-gray-50 p-8">
      <div className="max-w-7xl mx-auto">
        {/* Header */}
        <div className="flex justify-between items-center mb-8">
          <div>
            <h1 className="text-3xl font-bold text-gray-900">AI Characters</h1>
            <p className="text-gray-600 mt-1">Manage and create AI characters for your students</p>
          </div>
          <Button
            variant="primary"
            icon={<Plus size={20} />}
            onClick={handleCreateNew}
          >
            Create Character
          </Button>
        </div>

        {/* Search & Filters Row */}
        <div className="flex gap-4 mb-6">
          <div className="flex-1">
            <CharacterSearch
              onSearch={setSearchQuery}
              disabled={loading}
            />
          </div>
          <CharacterFilters
            filters={filters}
            onFiltersChange={setFilters}
            availableTags={availableTags}
            disabled={loading}
          />
        </div>

        {/* Character List */}
        <CharacterList
          characters={filteredCharacters}
          loading={loading}
          error={error || undefined}
          onEdit={handleEdit}
          onDelete={deleteCharacter}
          onToggleActive={toggleActiveCharacter}
          viewMode={viewMode}
        />
      </div>

      {/* Character Form Modal */}
      {showModal && (
        <Modal
          isOpen={showModal}
          onClose={handleCloseModal}
          title={editingCharacter ? 'Edit Character' : 'Create New Character'}
          size="xl"
        >
          <CharacterForm
            character={editingCharacter || undefined}
            onSubmit={handleFormSubmit}
            onCancel={handleCloseModal}
            isLoading={loading}
          />
        </Modal>
      )}
    </div>
  );
};

export default Dashboard;
