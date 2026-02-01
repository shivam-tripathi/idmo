import React, { useEffect, useState } from 'react';
import { characterService } from '../services/api';
import type { Character } from '../services/api';
import { Plus, Trash2, Edit2, User } from 'lucide-react';

const Dashboard: React.FC = () => {
  const [characters, setCharacters] = useState<Character[]>([]);
  const [loading, setLoading] = useState(true);
  const [showModal, setShowModal] = useState(false);
  const [editingChar, setEditingChar] = useState<Character | null>(null);

  const [formData, setFormData] = useState({
    name: '',
    description: '',
    persona_prompt: '',
    greeting_message: '',
    avatar_url: '',
  });

  const fetchCharacters = async () => {
    try {
      const response = await characterService.list();
      setCharacters(response.data);
    } catch (error) {
      console.error('Error fetching characters:', error);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchCharacters();
  }, []);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      if (editingChar) {
        await characterService.update(editingChar.id, formData);
      } else {
        await characterService.create(formData);
      }
      setShowModal(false);
      setEditingChar(null);
      setFormData({ name: '', description: '', persona_prompt: '', greeting_message: '', avatar_url: '' });
      fetchCharacters();
    } catch (error) {
      console.error('Error saving character:', error);
    }
  };

  const handleDelete = async (id: string) => {
    if (window.confirm('Are you sure you want to delete this character?')) {
      try {
        await characterService.delete(id);
        fetchCharacters();
      } catch (error) {
        console.error('Error deleting character:', error);
      }
    }
  };

  const handleEdit = (char: Character) => {
    setEditingChar(char);
    setFormData({
      name: char.name,
      description: char.description,
      persona_prompt: char.persona_prompt,
      greeting_message: char.greeting_message,
      avatar_url: char.avatar_url || '',
    });
    setShowModal(true);
  };

  return (
    <div className="min-h-screen bg-gray-50 p-8">
      <div className="max-w-6xl mx-auto">
        <div className="flex justify-between items-center mb-8">
          <h1 className="text-3xl font-bold text-gray-900">AI Characters</h1>
          <button
            onClick={() => {
              setEditingChar(null);
              setFormData({ name: '', description: '', persona_prompt: '', greeting_message: '', avatar_url: '' });
              setShowModal(true);
            }}
            className="bg-indigo-600 text-white px-4 py-2 rounded-lg flex items-center gap-2 hover:bg-indigo-700 transition-colors"
          >
            <Plus size={20} />
            Create Character
          </button>
        </div>

        {loading ? (
          <div className="text-center py-12">Loading characters...</div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            {characters.map((char) => (
              <div key={char.id} className="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden hover:shadow-md transition-shadow">
                <div className="p-6">
                  <div className="flex items-center gap-4 mb-4">
                    {char.avatar_url ? (
                      <img src={char.avatar_url} alt={char.name} className="w-12 h-12 rounded-full bg-gray-100" />
                    ) : (
                      <div className="w-12 h-12 rounded-full bg-indigo-100 flex items-center justify-center text-indigo-600">
                        <User size={24} />
                      </div>
                    )}
                    <div>
                      <h3 className="text-lg font-semibold text-gray-900">{char.name}</h3>
                      <p className="text-sm text-gray-500 line-clamp-1">{char.description}</p>
                    </div>
                  </div>
                  <div className="space-y-2 mb-6">
                    <p className="text-sm text-gray-600 italic">"{char.greeting_message}"</p>
                  </div>
                  <div className="flex justify-end gap-2 border-t pt-4">
                    <button
                      onClick={() => handleEdit(char)}
                      className="p-2 text-gray-600 hover:bg-gray-100 rounded-lg transition-colors"
                    >
                      <Edit2 size={18} />
                    </button>
                    <button
                      onClick={() => handleDelete(char.id)}
                      className="p-2 text-red-600 hover:bg-red-50 rounded-lg transition-colors"
                    >
                      <Trash2 size={18} />
                    </button>
                  </div>
                </div>
              </div>
            ))}
          </div>
        )}

        {showModal && (
          <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50">
            <div className="bg-white rounded-2xl max-w-2xl w-full max-h-[90vh] overflow-y-auto">
              <div className="p-6 border-b">
                <h2 className="text-2xl font-bold text-gray-900">
                  {editingChar ? 'Edit Character' : 'New Character'}
                </h2>
              </div>
              <form onSubmit={handleSubmit} className="p-6 space-y-4">
                <div className="grid grid-cols-2 gap-4">
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-1">Name</label>
                    <input
                      type="text"
                      required
                      value={formData.name}
                      onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                      className="w-full px-4 py-2 border rounded-lg focus:ring-2 focus:ring-indigo-500 focus:outline-none"
                      placeholder="e.g. Sparky"
                    />
                  </div>
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-1">Avatar URL</label>
                    <input
                      type="text"
                      value={formData.avatar_url}
                      onChange={(e) => setFormData({ ...formData, avatar_url: e.target.value })}
                      className="w-full px-4 py-2 border rounded-lg focus:ring-2 focus:ring-indigo-500 focus:outline-none"
                      placeholder="Image URL"
                    />
                  </div>
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">Short Description</label>
                  <input
                    type="text"
                    required
                    value={formData.description}
                    onChange={(e) => setFormData({ ...formData, description: e.target.value })}
                    className="w-full px-4 py-2 border rounded-lg focus:ring-2 focus:ring-indigo-500 focus:outline-none"
                    placeholder="Briefly describe the character's role"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">Greeting Message</label>
                  <input
                    type="text"
                    required
                    value={formData.greeting_message}
                    onChange={(e) => setFormData({ ...formData, greeting_message: e.target.value })}
                    className="w-full px-4 py-2 border rounded-lg focus:ring-2 focus:ring-indigo-500 focus:outline-none"
                    placeholder="Hello! I'm Sparky..."
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">Persona Prompt</label>
                  <textarea
                    required
                    rows={4}
                    value={formData.persona_prompt}
                    onChange={(e) => setFormData({ ...formData, persona_prompt: e.target.value })}
                    className="w-full px-4 py-2 border rounded-lg focus:ring-2 focus:ring-indigo-500 focus:outline-none"
                    placeholder="Define the AI's personality, tone, and behavioral rules..."
                  />
                </div>
                <div className="flex justify-end gap-3 pt-4 border-t">
                  <button
                    type="button"
                    onClick={() => setShowModal(false)}
                    className="px-4 py-2 text-gray-700 hover:bg-gray-100 rounded-lg transition-colors"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    className="px-6 py-2 bg-indigo-600 text-white rounded-lg hover:bg-indigo-700 transition-colors"
                  >
                    {editingChar ? 'Save Changes' : 'Create Character'}
                  </button>
                </div>
              </form>
            </div>
          </div>
        )}
      </div>
    </div>
  );
};

export default Dashboard;
