// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'skill_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MicroSkillModel _$MicroSkillModelFromJson(Map<String, dynamic> json) =>
    MicroSkillModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      targetAge: json['target_age'] as String,
      difficultyLevel: (json['difficulty_level'] as num).toInt(),
    );

Map<String, dynamic> _$MicroSkillModelToJson(MicroSkillModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'category': instance.category,
      'target_age': instance.targetAge,
      'difficulty_level': instance.difficultyLevel,
    };

SkillAttemptRecordModel _$SkillAttemptRecordModelFromJson(
        Map<String, dynamic> json) =>
    SkillAttemptRecordModel(
      id: json['id'] as String,
      skillId: json['skill_id'] as String,
      timestamp: json['timestamp'] as String,
      assessment: json['assessment'] as String,
      score: (json['score'] as num).toDouble(),
      confidence: (json['confidence'] as num).toDouble(),
      context: json['context'] as String,
    );

Map<String, dynamic> _$SkillAttemptRecordModelToJson(
        SkillAttemptRecordModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'skill_id': instance.skillId,
      'timestamp': instance.timestamp,
      'assessment': instance.assessment,
      'score': instance.score,
      'confidence': instance.confidence,
      'context': instance.context,
    };
