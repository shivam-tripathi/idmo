import { useState, useEffect, useCallback } from 'react';
import { characterService } from '@/services/api';
import type { Character, CharacterFormData } from '@/services/api';
import { initialFilters } from '@/lib/constants';

interface UseCharactersReturn {
  characters: Character[];
  loading: boolean;
  error: string | null;
  createCharacter: (data: CharacterFormData) => Promise<void>;
  updateCharacter: (id: string, data: Partial<CharacterFormData>) => Promise<void>;
  deleteCharacter: (id: string) => Promise<void>;
  toggleActiveCharacter: (id: string, isActive: boolean) => Promise<void>;
  refetch: () => Promise<void>;
}

export const useCharacters = (): UseCharactersReturn => {
  const [characters, setCharacters] = useState<Character[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  // Fetch characters on mount
  const fetchCharacters = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);
      const response = await characterService.list();
      setCharacters(response.data);
    } catch (err) {
      const message = err instanceof Error ? err.message : 'Failed to load characters';
      setError(message);
      toast.error(message);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchCharacters();
  }, [fetchCharacters]);

  const createCharacter = useCallback(async (data: CharacterFormData) => {
    const loadingToast = toast.loading('Creating character...');
    try {
      const response = await characterService.create(data);
      // Optimistically add to list
      setCharacters((prev) => [response.data, ...prev]);
      toast.success('Character created successfully', { id: loadingToast });
    } catch (err) {
      const message = err instanceof Error ? err.message : 'Failed to create character';
      toast.error(message, { id: loadingToast });
      throw err;
    }
  }, []);

  const updateCharacter = useCallback(async (id: string, data: Partial<CharacterFormData>) => {
    const loadingToast = toast.loading('Updating character...');
    try {
      // Optimistically update in list
      const updatedChar = await characterService.update(id, data);
      setCharacters((prev) =>
        prev.map((char) => (char.id === id ? updatedChar.data : char))
      );
      toast.success('Character updated successfully', { id: loadingToast });
    } catch (err) {
      const message = err instanceof Error ? err.message : 'Failed to update character';
      toast.error(message, { id: loadingToast });
      throw err;
    }
  }, []);

  const deleteCharacter = useCallback(async (id: string) => {
    const loadingToast = toast.loading('Deleting character...');
    try {
      await characterService.delete(id);
      // Optimistically remove from list
      setCharacters((prev) => prev.filter((char) => char.id !== id));
      toast.success('Character deleted successfully', { id: loadingToast });
    } catch (err) {
      const message = err instanceof Error ? err.message : 'Failed to delete character';
      toast.error(message, { id: loadingToast });
      throw err;
    }
  }, []);

  const toggleActiveCharacter = useCallback(async (id: string, isActive: boolean) => {
    const loadingToast = toast.loading(
      isActive ? 'Activating character...' : 'Deactivating character...'
    );
    try {
      const response = await characterService.toggleActive(id, isActive);
      // Optimistically update in list
      setCharacters((prev) =>
        prev.map((char) => (char.id === id ? response.data : char))
      );
      toast.success(
        isActive ? 'Character activated' : 'Character deactivated',
        { id: loadingToast }
      );
    } catch (err) {
      const message = err instanceof Error ? err.message : 'Failed to update character';
      toast.error(message, { id: loadingToast });
      throw err;
    }
  }, []);

  const refetch = useCallback(async () => {
    await fetchCharacters();
  }, [fetchCharacters]);

  return {
    characters,
    loading,
    error,
    createCharacter,
    updateCharacter,
    deleteCharacter,
    toggleActiveCharacter,
    refetch,
  };
};
