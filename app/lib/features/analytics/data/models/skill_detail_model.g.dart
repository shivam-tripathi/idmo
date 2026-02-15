// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'skill_detail_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SkillDetailModelImpl _$$SkillDetailModelImplFromJson(
        Map<String, dynamic> json) =>
    _$SkillDetailModelImpl(
      skillId: json['skill_id'] as String,
      skillName: json['skill_name'] as String,
      description: json['description'] as String,
      currentLevel: (json['current_level'] as num).toInt(),
      levelProgression: (json['level_progression'] as List<dynamic>)
          .map((e) => LevelChangeModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      successRate: (json['success_rate'] as num).toDouble(),
      recentExamples: (json['recent_examples'] as List<dynamic>)
          .map((e) => SkillExampleModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      assessmentHistory: (json['assessment_history'] as List<dynamic>)
          .map(
              (e) => AssessmentSummaryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextMilestone: json['next_milestone'] as String,
      estimatedTimeToNext: (json['estimated_time_to_next'] as num?)?.toInt(),
    );

Map<String, dynamic> _$$SkillDetailModelImplToJson(
        _$SkillDetailModelImpl instance) =>
    <String, dynamic>{
      'skill_id': instance.skillId,
      'skill_name': instance.skillName,
      'description': instance.description,
      'current_level': instance.currentLevel,
      'level_progression': instance.levelProgression,
      'success_rate': instance.successRate,
      'recent_examples': instance.recentExamples,
      'assessment_history': instance.assessmentHistory,
      'next_milestone': instance.nextMilestone,
      'estimated_time_to_next': instance.estimatedTimeToNext,
    };
