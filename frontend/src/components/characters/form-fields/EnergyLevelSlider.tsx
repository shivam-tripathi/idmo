import React from 'react';
import { ENERGY_LEVEL } from '@/lib/constants';

interface EnergyLevelSliderProps {
  energyLevel: number;
  onEnergyLevelChange: (value: number) => void;
  errors?: {
    base_energy_level?: string;
  };
}

export const EnergyLevelSlider: React.FC<EnergyLevelSliderProps> = ({
  energyLevel,
  onEnergyLevelChange,
  errors,
}) => {
  const percent = ((energyLevel - ENERGY_LEVEL.min) / (ENERGY_LEVEL.max - ENERGY_LEVEL.min)) * 100;

  const getEnergyLabel = (level: number) => {
    if (level <= 3) return 'Low';
    if (level <= 5) return 'Moderate';
    if (level <= 7) return 'High';
    return 'Very High';
  };

  const getEnergyColor = (level: number) => {
    if (level <= 3) return 'from-blue-400 to-blue-600';
    if (level <= 5) return 'from-yellow-400 to-yellow-600';
    if (level <= 7) return 'from-orange-400 to-orange-600';
    return 'from-red-400 to-red-600';
  };

  return (
    <div className="space-y-4">
      <div>
        <label className="block text-sm font-medium text-gray-700 mb-2">
          Base Energy Level
        </label>
        <p className="text-xs text-gray-600">
          How energetic and enthusiastic should this character be? {ENERGY_LEVEL.min}-{ENERGY_LEVEL.max}
        </p>
      </div>

      <div className="space-y-3">
        {/* Energy visualization bar */}
        <div className="relative h-8 bg-gradient-to-r from-gray-200 via-gray-300 to-gray-200 rounded-lg overflow-hidden">
          <div
            className={`absolute h-full bg-gradient-to-r ${getEnergyColor(energyLevel)} transition-all duration-200`}
            style={{ width: `${percent}%` }}
          />
          <div className="absolute inset-0 flex items-center justify-center">
            <span className="text-sm font-bold text-white drop-shadow-md">
              {getEnergyLabel(energyLevel)}
            </span>
          </div>
        </div>

        {/* Slider input */}
        <div className="flex items-end gap-3">
          <div className="flex-1">
            <input
              type="range"
              min={ENERGY_LEVEL.min}
              max={ENERGY_LEVEL.max}
              value={energyLevel}
              onChange={(e) => onEnergyLevelChange(Number(e.target.value))}
              className="w-full h-2 bg-gray-300 rounded-lg appearance-none cursor-pointer accent-indigo-600"
            />
          </div>
          <div className="text-center">
            <span className="inline-block bg-indigo-100 text-indigo-900 px-3 py-1 rounded font-semibold text-sm min-w-12">
              {energyLevel}/10
            </span>
          </div>
        </div>

        {/* Energy descriptions */}
        <div className="grid grid-cols-4 gap-2 text-xs">
          <div className="text-center p-2 rounded bg-blue-50 text-blue-700">
            <p className="font-medium">Low</p>
            <p className="text-blue-600">1-3</p>
          </div>
          <div className="text-center p-2 rounded bg-yellow-50 text-yellow-700">
            <p className="font-medium">Moderate</p>
            <p className="text-yellow-600">4-6</p>
          </div>
          <div className="text-center p-2 rounded bg-orange-50 text-orange-700">
            <p className="font-medium">High</p>
            <p className="text-orange-600">7-8</p>
          </div>
          <div className="text-center p-2 rounded bg-red-50 text-red-700">
            <p className="font-medium">Very High</p>
            <p className="text-red-600">9-10</p>
          </div>
        </div>
      </div>

      {errors?.base_energy_level && (
        <p className="text-xs text-red-600">{errors.base_energy_level}</p>
      )}
    </div>
  );
};
