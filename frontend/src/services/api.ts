import axios from 'axios';

const api = axios.create({
  baseURL: '/api/v1',
});

export interface Character {
  id: string;
  name: string;
  description: string;
  persona_prompt: string;
  greeting_message: string;
  avatar_url?: string;
  voice_id?: string;
  age_band_min: number;
  age_band_max: number;
  base_energy_level: number;
  specialized_interests: string[];
  preferred_skills: string[];
  is_active: boolean;
  tags: string[];
  created_at?: string;
  updated_at?: string;
  deleted_at?: string;
}

export interface CharacterFormData {
  name: string;
  description: string;
  persona_prompt: string;
  greeting_message: string;
  avatar_url?: string;
  voice_id?: string;
  age_band_min: number;
  age_band_max: number;
  base_energy_level: number;
  specialized_interests: string[];
  preferred_skills: string[];
  is_active: boolean;
  tags: string[];
}

export const characterService = {
  list: () => api.get<Character[]>('/admin/characters'),
  get: (id: string) => api.get<Character>(`/admin/characters/${id}`),
  create: (data: Omit<CharacterFormData, 'id'>) =>
    api.post<Character>('/admin/characters', data),
  update: (id: string, data: Partial<CharacterFormData>) =>
    api.put<Character>(`/admin/characters/${id}`, data),
  delete: (id: string) => api.delete(`/admin/characters/${id}`),
  toggleActive: (id: string, is_active: boolean) =>
    api.put<Character>(`/admin/characters/${id}`, { is_active }),
};

export default api;
