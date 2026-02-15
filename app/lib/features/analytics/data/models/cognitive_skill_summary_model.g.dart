// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cognitive_skill_summary_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CognitiveSkillSummaryModelImpl _$$CognitiveSkillSummaryModelImplFromJson(
        Map<String, dynamic> json) =>
    _$CognitiveSkillSummaryModelImpl(
      skillId: json['skill_id'] as String,
      skillName: json['skill_name'] as String,
      description: json['description'] as String,
      currentLevel: (json['current_level'] as num).toInt(),
      progress: (json['progress'] as num).toDouble(),
      trend: json['trend'] as String,
      isActive: json['is_active'] as bool,
      attempts: (json['attempts'] as num).toInt(),
      successRate: (json['success_rate'] as num).toDouble(),
      lastPracticed: json['last_practiced'] as String?,
    );

Map<String, dynamic> _$$CognitiveSkillSummaryModelImplToJson(
        _$CognitiveSkillSummaryModelImpl instance) =>
    <String, dynamic>{
      'skill_id': instance.skillId,
      'skill_name': instance.skillName,
      'description': instance.description,
      'current_level': instance.currentLevel,
      'progress': instance.progress,
      'trend': instance.trend,
      'is_active': instance.isActive,
      'attempts': instance.attempts,
      'success_rate': instance.successRate,
      'last_practiced': instance.lastPracticed,
    };
