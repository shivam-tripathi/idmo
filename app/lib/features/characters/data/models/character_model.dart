import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/character.dart';

part 'character_model.g.dart';

@JsonSerializable()
class CharacterModel {
  final String id;
  final String name;
  final String description;
  @JsonKey(name: 'persona_prompt')
  final String personaPrompt;
  @JsonKey(name: 'greeting_message')
  final String greetingMessage;
  @JsonKey(name: 'avatar_url')
  final String? avatarUrl;
  @JsonKey(name: 'voice_id')
  final String? voiceId;
  @JsonKey(name: 'ui_primary_color')
  final String? uiPrimaryColor;
  @JsonKey(name: 'ui_secondary_color')
  final String? uiSecondaryColor;
  @JsonKey(name: 'age_band_min')
  final int ageBandMin;
  @JsonKey(name: 'age_band_max')
  final int ageBandMax;
  @JsonKey(name: 'base_energy_level')
  final int baseEnergyLevel;
  @JsonKey(name: 'specialized_interests')
  final List<String> specializedInterests;
  @JsonKey(name: 'preferred_skills')
  final List<String> preferredSkills;
  @JsonKey(name: 'is_active')
  final bool isActive;

  const CharacterModel({
    required this.id,
    required this.name,
    required this.description,
    required this.personaPrompt,
    required this.greetingMessage,
    this.avatarUrl,
    this.voiceId,
    this.uiPrimaryColor,
    this.uiSecondaryColor,
    required this.ageBandMin,
    required this.ageBandMax,
    required this.baseEnergyLevel,
    required this.specializedInterests,
    required this.preferredSkills,
    this.isActive = true,
  });

  factory CharacterModel.fromJson(Map<String, dynamic> json) =>
      _$CharacterModelFromJson(json);

  Map<String, dynamic> toJson() => _$CharacterModelToJson(this);

  /// Convert model to domain entity
  Character toDomain() {
    return Character(
      id: id,
      name: name,
      description: description,
      personaPrompt: personaPrompt,
      greetingMessage: greetingMessage,
      avatarUrl: avatarUrl,
      voiceId: voiceId,
      uiPrimaryColor: uiPrimaryColor,
      uiSecondaryColor: uiSecondaryColor,
      ageBandMin: ageBandMin,
      ageBandMax: ageBandMax,
      baseEnergyLevel: baseEnergyLevel,
      specializedInterests: specializedInterests,
      preferredSkills: preferredSkills,
      isActive: isActive,
    );
  }

  /// Convert domain entity to model
  factory CharacterModel.fromDomain(Character character) {
    return CharacterModel(
      id: character.id,
      name: character.name,
      description: character.description,
      personaPrompt: character.personaPrompt,
      greetingMessage: character.greetingMessage,
      avatarUrl: character.avatarUrl,
      voiceId: character.voiceId,
      uiPrimaryColor: character.uiPrimaryColor,
      uiSecondaryColor: character.uiSecondaryColor,
      ageBandMin: character.ageBandMin,
      ageBandMax: character.ageBandMax,
      baseEnergyLevel: character.baseEnergyLevel,
      specializedInterests: character.specializedInterests,
      preferredSkills: character.preferredSkills,
      isActive: character.isActive,
    );
  }
}
