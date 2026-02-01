import React from 'react';
import { cn } from '@/lib/utils';

interface SliderProps {
  label: string;
  min: number;
  max: number;
  value: number;
  onChange: (value: number) => void;
  showValue?: boolean;
  step?: number;
  error?: string;
}

export const Slider: React.FC<SliderProps> = ({
  label,
  min,
  max,
  value,
  onChange,
  showValue = true,
  step = 1,
  error,
}) => {
  const percentage = ((value - min) / (max - min)) * 100;

  return (
    <div className="flex flex-col gap-2">
      <div className="flex justify-between items-center">
        <label className="text-sm font-medium text-gray-700">{label}</label>
        {showValue && (
          <span className="text-sm font-semibold text-indigo-600 bg-indigo-50 px-2 py-1 rounded">
            {value}
          </span>
        )}
      </div>
      <div className="relative pt-1">
        <input
          type="range"
          min={min}
          max={max}
          step={step}
          value={value}
          onChange={(e) => onChange(Number(e.target.value))}
          className={cn(
            'w-full h-2 bg-gray-200 rounded-lg appearance-none cursor-pointer',
            'accent-indigo-600',
            error && 'accent-red-500'
          )}
          style={{
            background: `linear-gradient(to right, ${error ? '#ef4444' : '#4f46e5'} 0%, ${error ? '#ef4444' : '#4f46e5'} ${percentage}%, #e5e7eb ${percentage}%, #e5e7eb 100%)`,
          }}
        />
      </div>
      <div className="flex justify-between text-xs text-gray-500">
        <span>{min}</span>
        <span>{max}</span>
      </div>
      {error && <p className="text-sm text-red-600">{error}</p>}
    </div>
  );
};
