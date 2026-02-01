import React from 'react';
import { cn } from '@/lib/utils';

interface CardProps {
  children: React.ReactNode;
  className?: string;
  onClick?: () => void;
  hoverable?: boolean;
}

export const Card: React.FC<CardProps> = ({
  children,
  className,
  onClick,
  hoverable = false,
}) => {
  return (
    <div
      onClick={onClick}
      className={cn(
        'bg-white border border-gray-200 rounded-lg p-6 shadow-sm',
        hoverable && 'cursor-pointer transition-all hover:shadow-md hover:border-gray-300',
        className
      )}
    >
      {children}
    </div>
  );
};
