// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'skill_example_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SkillExampleModelImpl _$$SkillExampleModelImplFromJson(
        Map<String, dynamic> json) =>
    _$SkillExampleModelImpl(
      sessionId: json['session_id'] as String,
      timestamp: json['timestamp'] as String,
      context: json['context'] as String,
      childResponse: json['child_response'] as String,
      assessmentCategory: json['assessment_category'] as String,
      score: (json['score'] as num).toDouble(),
    );

Map<String, dynamic> _$$SkillExampleModelImplToJson(
        _$SkillExampleModelImpl instance) =>
    <String, dynamic>{
      'session_id': instance.sessionId,
      'timestamp': instance.timestamp,
      'context': instance.context,
      'child_response': instance.childResponse,
      'assessment_category': instance.assessmentCategory,
      'score': instance.score,
    };
