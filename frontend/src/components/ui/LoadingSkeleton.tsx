import React from 'react';
import { cn } from '@/lib/utils';

interface LoadingSkeletonProps {
  className?: string;
  type?: 'card' | 'list' | 'text';
}

export const LoadingSkeleton: React.FC<LoadingSkeletonProps> = ({ 
  className, 
  type = 'card' 
}) => {
  if (type === 'card') {
    return (
      <div className={cn("bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden animate-pulse", className)}>
        <div className="p-6">
          <div className="flex items-center gap-4 mb-4">
            <div className="w-12 h-12 rounded-full bg-gray-200" />
            <div className="flex-1 space-y-2">
              <div className="h-4 bg-gray-200 rounded w-1/3" />
              <div className="h-3 bg-gray-200 rounded w-1/2" />
            </div>
          </div>
          <div className="space-y-2 mb-6">
            <div className="h-3 bg-gray-200 rounded w-full" />
            <div className="h-3 bg-gray-200 rounded w-full" />
          </div>
          <div className="flex justify-end gap-2 border-t pt-4">
            <div className="w-8 h-8 bg-gray-200 rounded-lg" />
            <div className="w-8 h-8 bg-gray-200 rounded-lg" />
          </div>
        </div>
      </div>
    );
  }

  if (type === 'text') {
    return (
      <div className={cn("animate-pulse", className)}>
        <div className="h-4 bg-gray-200 rounded w-full" />
      </div>
    );
  }

  return (
    <div className={cn("bg-gray-200 animate-pulse rounded", className)} />
  );
};
