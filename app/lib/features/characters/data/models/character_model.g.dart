// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'character_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CharacterModel _$CharacterModelFromJson(Map<String, dynamic> json) =>
    CharacterModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      personaPrompt: json['persona_prompt'] as String,
      greetingMessage: json['greeting_message'] as String,
      avatarUrl: json['avatar_url'] as String?,
      voiceId: json['voice_id'] as String?,
      uiPrimaryColor: json['ui_primary_color'] as String?,
      uiSecondaryColor: json['ui_secondary_color'] as String?,
      ageBandMin: (json['age_band_min'] as num).toInt(),
      ageBandMax: (json['age_band_max'] as num).toInt(),
      baseEnergyLevel: (json['base_energy_level'] as num).toInt(),
      specializedInterests: (json['specialized_interests'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      preferredSkills: (json['preferred_skills'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      isActive: json['is_active'] as bool? ?? true,
    );

Map<String, dynamic> _$CharacterModelToJson(CharacterModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'persona_prompt': instance.personaPrompt,
      'greeting_message': instance.greetingMessage,
      'avatar_url': instance.avatarUrl,
      'voice_id': instance.voiceId,
      'ui_primary_color': instance.uiPrimaryColor,
      'ui_secondary_color': instance.uiSecondaryColor,
      'age_band_min': instance.ageBandMin,
      'age_band_max': instance.ageBandMax,
      'base_energy_level': instance.baseEnergyLevel,
      'specialized_interests': instance.specializedInterests,
      'preferred_skills': instance.preferredSkills,
      'is_active': instance.isActive,
    };
