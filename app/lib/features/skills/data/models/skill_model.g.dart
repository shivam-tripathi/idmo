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
      difficulty: (json['difficulty'] as num).toInt(),
      prerequisites: (json['prerequisites'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      examples:
          (json['examples'] as List<dynamic>).map((e) => e as String).toList(),
    );

Map<String, dynamic> _$MicroSkillModelToJson(MicroSkillModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'category': instance.category,
      'difficulty': instance.difficulty,
      'prerequisites': instance.prerequisites,
      'examples': instance.examples,
    };

SkillAttemptRecordModel _$SkillAttemptRecordModelFromJson(
        Map<String, dynamic> json) =>
    SkillAttemptRecordModel(
      id: json['id'] as String,
      skillId: json['skill_id'] as String,
      skillName: json['skill_name'] as String,
      childId: json['child_id'] as String,
      timestamp: json['timestamp'] as String,
      category: json['category'] as String,
      score: (json['score'] as num).toDouble(),
      confidence: (json['confidence'] as num).toDouble(),
      evidence: json['evidence'] as String,
      shouldUpdateLedger: json['should_update_ledger'] as bool,
    );

Map<String, dynamic> _$SkillAttemptRecordModelToJson(
        SkillAttemptRecordModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'skill_id': instance.skillId,
      'skill_name': instance.skillName,
      'child_id': instance.childId,
      'timestamp': instance.timestamp,
      'category': instance.category,
      'score': instance.score,
      'confidence': instance.confidence,
      'evidence': instance.evidence,
      'should_update_ledger': instance.shouldUpdateLedger,
    };
