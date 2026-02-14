import 'package:equatable/equatable.dart';

/// Character entity for student experience
class Character extends Equatable {
  final String id;
  final String name;
  final String description;
  final String personaPrompt;
  final String greetingMessage;
  final String? avatarUrl;
  final String? voiceId;
  final String? uiPrimaryColor;
  final String? uiSecondaryColor;
  final int ageBandMin;
  final int ageBandMax;
  final int baseEnergyLevel;
  final List<String> specializedInterests;
  final List<String> preferredSkills;
  final bool isActive;

  const Character({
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

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        personaPrompt,
        greetingMessage,
        avatarUrl,
        voiceId,
        uiPrimaryColor,
        uiSecondaryColor,
        ageBandMin,
        ageBandMax,
        baseEnergyLevel,
        specializedInterests,
        preferredSkills,
        isActive,
      ];
}
