// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'agent_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AgentResponseModel _$AgentResponseModelFromJson(Map<String, dynamic> json) =>
    AgentResponseModel(
      responseText: json['response_text'] as String,
      skillAttempted: json['skill_attempted'] == null
          ? null
          : SkillAttemptModel.fromJson(
              json['skill_attempted'] as Map<String, dynamic>),
      energyLevel: (json['energy_level'] as num).toInt(),
      shouldAssess: json['should_assess'] as bool,
      safetyFlags: SafetyFlagsModel.fromJson(
          json['safety_flags'] as Map<String, dynamic>),
      moduleId: json['module_id'] as String?,
      mode: json['mode'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      activeSkills: (json['active_skills'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$AgentResponseModelToJson(AgentResponseModel instance) =>
    <String, dynamic>{
      'response_text': instance.responseText,
      'skill_attempted': instance.skillAttempted?.toJson(),
      'energy_level': instance.energyLevel,
      'should_assess': instance.shouldAssess,
      'safety_flags': instance.safetyFlags.toJson(),
      'module_id': instance.moduleId,
      'mode': instance.mode,
      'confidence': instance.confidence,
      'active_skills': instance.activeSkills,
    };

SkillAttemptModel _$SkillAttemptModelFromJson(Map<String, dynamic> json) =>
    SkillAttemptModel(
      skillId: json['skill_id'] as String,
      skillName: json['skill_name'] as String,
      context: json['context'] as String,
      confidence: (json['confidence'] as num).toDouble(),
    );

Map<String, dynamic> _$SkillAttemptModelToJson(SkillAttemptModel instance) =>
    <String, dynamic>{
      'skill_id': instance.skillId,
      'skill_name': instance.skillName,
      'context': instance.context,
      'confidence': instance.confidence,
    };
