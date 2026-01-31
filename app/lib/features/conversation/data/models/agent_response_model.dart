import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/agent_response.dart' as domain;
import '../../../../core/entities/safety_flags.dart';
import 'message_model.dart';

part 'agent_response_model.g.dart';

@JsonSerializable(explicitToJson: true)
class AgentResponseModel {
  @JsonKey(name: 'response_text')
  final String responseText;
  @JsonKey(name: 'skill_attempted')
  final SkillAttemptModel? skillAttempted;
  @JsonKey(name: 'energy_level')
  final int energyLevel;
  @JsonKey(name: 'should_assess')
  final bool shouldAssess;
  @JsonKey(name: 'safety_flags')
  final SafetyFlagsModel safetyFlags;
  @JsonKey(name: 'module_id')
  final String? moduleId;
  final String mode;
  final double confidence;
  @JsonKey(name: 'active_skills')
  final List<String> activeSkills;

  const AgentResponseModel({
    required this.responseText,
    this.skillAttempted,
    required this.energyLevel,
    required this.shouldAssess,
    required this.safetyFlags,
    this.moduleId,
    required this.mode,
    required this.confidence,
    required this.activeSkills,
  });

  factory AgentResponseModel.fromJson(Map<String, dynamic> json) =>
      _$AgentResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$AgentResponseModelToJson(this);

  /// Convert to domain entity
  domain.AgentResponse toDomain() {
    return domain.AgentResponse(
      responseText: responseText,
      skillAttempted: skillAttempted?.toDomain(),
      energyLevel: energyLevel,
      shouldAssess: shouldAssess,
      safetyFlags: safetyFlags.toDomain(),
      moduleId: moduleId,
      mode: mode,
      confidence: confidence,
      activeSkills: activeSkills,
    );
  }

  /// Convert from domain entity
  factory AgentResponseModel.fromDomain(domain.AgentResponse response) {
    return AgentResponseModel(
      responseText: response.responseText,
      skillAttempted: response.skillAttempted != null
          ? SkillAttemptModel.fromDomain(response.skillAttempted!)
          : null,
      energyLevel: response.energyLevel,
      shouldAssess: response.shouldAssess,
      safetyFlags: SafetyFlagsModel.fromDomain(response.safetyFlags),
      moduleId: response.moduleId,
      mode: response.mode,
      confidence: response.confidence,
      activeSkills: response.activeSkills,
    );
  }
}

@JsonSerializable()
class SkillAttemptModel {
  @JsonKey(name: 'skill_id')
  final String skillId;
  @JsonKey(name: 'skill_name')
  final String skillName;
  final String context;
  final double confidence;

  const SkillAttemptModel({
    required this.skillId,
    required this.skillName,
    required this.context,
    required this.confidence,
  });

  factory SkillAttemptModel.fromJson(Map<String, dynamic> json) =>
      _$SkillAttemptModelFromJson(json);

  Map<String, dynamic> toJson() => _$SkillAttemptModelToJson(this);

  domain.SkillAttempt toDomain() {
    return domain.SkillAttempt(
      skillId: skillId,
      skillName: skillName,
      context: context,
      confidence: confidence,
    );
  }

  factory SkillAttemptModel.fromDomain(domain.SkillAttempt attempt) {
    return SkillAttemptModel(
      skillId: attempt.skillId,
      skillName: attempt.skillName,
      context: attempt.context,
      confidence: attempt.confidence,
    );
  }
}
