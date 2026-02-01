import React from 'react';
import { Input } from '@/components/ui/Input';
import { Textarea } from '@/components/ui/Textarea';
import { FIELD_CONSTRAINTS } from '@/lib/constants';

interface BasicInfoFieldsProps {
  name: string;
  description: string;
  greetingMessage: string;
  avatarUrl?: string;
  onNameChange: (value: string) => void;
  onDescriptionChange: (value: string) => void;
  onGreetingChange: (value: string) => void;
  onAvatarUrlChange: (value: string) => void;
  errors?: {
    name?: string;
    description?: string;
    greeting_message?: string;
    avatar_url?: string;
  };
}

export const BasicInfoFields: React.FC<BasicInfoFieldsProps> = ({
  name,
  description,
  greetingMessage,
  avatarUrl,
  onNameChange,
  onDescriptionChange,
  onGreetingChange,
  onAvatarUrlChange,
  errors,
}) => {
  return (
    <div className="space-y-4">
      <h3 className="font-semibold text-gray-900">Basic Information</h3>

      <Input
        label="Character Name"
        placeholder="e.g., Sparky"
        value={name}
        onChange={(e) => onNameChange(e.target.value)}
        maxLength={FIELD_CONSTRAINTS.name.max}
        error={errors?.name}
        required
      />

      <Textarea
        label="Description"
        placeholder="Brief description of the character's personality and role"
        value={description}
        onChange={(e) => onDescriptionChange(e.target.value)}
        maxLength={FIELD_CONSTRAINTS.description.max}
        error={errors?.description}
        required
      />

      <Textarea
        label="Greeting Message"
        placeholder="e.g., 'Hey there! Ready for an adventure?'"
        value={greetingMessage}
        onChange={(e) => onGreetingChange(e.target.value)}
        maxLength={FIELD_CONSTRAINTS.greeting_message.max}
        error={errors?.greeting_message}
        required
      />

      <Input
        label="Avatar URL"
        placeholder="https://example.com/avatar.jpg"
        value={avatarUrl || ''}
        onChange={(e) => onAvatarUrlChange(e.target.value)}
        error={errors?.avatar_url}
        helperText="Optional. Should be a valid image URL"
      />
    </div>
  );
};
