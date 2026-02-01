import React, { useState } from 'react';
import { AGE_BAND } from '@/lib/constants';

interface AgeBandSliderProps {
  minAge: number;
  maxAge: number;
  onMinAgeChange: (value: number) => void;
  onMaxAgeChange: (value: number) => void;
  errors?: {
    age_band_min?: string;
    age_band_max?: string;
  };
}

export const AgeBandSlider: React.FC<AgeBandSliderProps> = ({
  minAge,
  maxAge,
  onMinAgeChange,
  onMaxAgeChange,
  errors,
}) => {
  const handleMinChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const value = Number(e.target.value);
    if (value <= maxAge) {
      onMinAgeChange(value);
    }
  };

  const handleMaxChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const value = Number(e.target.value);
    if (value >= minAge) {
      onMaxAgeChange(value);
    }
  };

  const minPercent = ((minAge - AGE_BAND.min) / (AGE_BAND.max - AGE_BAND.min)) * 100;
  const maxPercent = ((maxAge - AGE_BAND.min) / (AGE_BAND.max - AGE_BAND.min)) * 100;

  return (
    <div className="space-y-4">
      <div>
        <label className="block text-sm font-medium text-gray-700 mb-2">
          Target Age Band (years)
        </label>
        <p className="text-xs text-gray-600 mb-4">
          Specify the age range this character is designed for
        </p>
      </div>

      <div className="space-y-3">
        {/* Range visualization */}
        <div className="relative h-8 bg-gradient-to-r from-gray-100 to-gray-200 rounded-lg overflow-hidden">
          <div
            className="absolute h-full bg-gradient-to-r from-indigo-400 to-indigo-600"
            style={{
              left: `${minPercent}%`,
              right: `${100 - maxPercent}%`,
            }}
          />
          <div className="absolute top-1/2 left-0 w-full -translate-y-1/2 flex justify-between px-3 text-xs font-semibold text-gray-700 pointer-events-none">
            <span>{AGE_BAND.min}</span>
            <span>{AGE_BAND.max}</span>
          </div>
        </div>

        {/* Min Age Input */}
        <div className="flex items-end gap-3">
          <div className="flex-1">
            <label className="block text-xs font-medium text-gray-700 mb-1">
              Minimum Age
            </label>
            <input
              type="range"
              min={AGE_BAND.min}
              max={AGE_BAND.max}
              value={minAge}
              onChange={handleMinChange}
              className="w-full h-2 bg-gray-300 rounded-lg appearance-none cursor-pointer accent-indigo-600"
            />
          </div>
          <div className="text-center">
            <span className="inline-block bg-indigo-100 text-indigo-900 px-3 py-1 rounded font-semibold text-sm min-w-12">
              {minAge}
            </span>
          </div>
        </div>

        {/* Max Age Input */}
        <div className="flex items-end gap-3">
          <div className="flex-1">
            <label className="block text-xs font-medium text-gray-700 mb-1">
              Maximum Age
            </label>
            <input
              type="range"
              min={AGE_BAND.min}
              max={AGE_BAND.max}
              value={maxAge}
              onChange={handleMaxChange}
              className="w-full h-2 bg-gray-300 rounded-lg appearance-none cursor-pointer accent-indigo-600"
            />
          </div>
          <div className="text-center">
            <span className="inline-block bg-indigo-100 text-indigo-900 px-3 py-1 rounded font-semibold text-sm min-w-12">
              {maxAge}
            </span>
          </div>
        </div>
      </div>

      {/* Error Messages */}
      {(errors?.age_band_min || errors?.age_band_max) && (
        <div className="text-xs text-red-600 space-y-1">
          {errors.age_band_min && <p>• {errors.age_band_min}</p>}
          {errors.age_band_max && <p>• {errors.age_band_max}</p>}
        </div>
      )}
    </div>
  );
};
