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
  is_active: boolean;
}

export const characterService = {
  list: () => api.get<Character[]>('/admin/characters'),
  get: (id: string) => api.get<Character>(`/admin/characters/${id}`),
  create: (data: Partial<Character>) => api.post<Character>('/admin/characters', data),
  update: (id: string, data: Partial<Character>) => api.put<Character>(`/admin/characters/${id}`, data),
  delete: (id: string) => api.delete(`/admin/characters/${id}`),
};

export default api;
