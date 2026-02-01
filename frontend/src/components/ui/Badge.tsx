import React from 'react';
import { cn } from '@/lib/utils';
import { X } from 'lucide-react';

interface BadgeProps {
  label: string;
  variant?: 'default' | 'secondary' | 'accent' | 'danger';
  onRemove?: () => void;
  className?: string;
}

export const Badge: React.FC<BadgeProps> = ({
  label,
  variant = 'default',
  onRemove,
  className,
}) => {
  const variants = {
    default: 'bg-gray-100 text-gray-800 border-gray-300',
    secondary: 'bg-indigo-100 text-indigo-800 border-indigo-300',
    accent: 'bg-blue-100 text-blue-800 border-blue-300',
    danger: 'bg-red-100 text-red-800 border-red-300',
  };

  return (
    <span
      className={cn(
        'inline-flex items-center gap-1.5 px-2.5 py-1 text-sm font-medium border rounded-full',
        variants[variant],
        className
      )}
    >
      {label}
      {onRemove && (
        <button
          type="button"
          onClick={onRemove}
          className="ml-0.5 inline-flex rounded-full p-0.5 hover:bg-black hover:bg-opacity-10 focus:outline-none focus:ring-2 focus:ring-offset-1"
          aria-label={`Remove ${label}`}
        >
          <X size={12} />
        </button>
      )}
    </span>
  );
};
