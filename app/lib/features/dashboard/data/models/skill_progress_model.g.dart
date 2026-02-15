// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'skill_progress_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SkillProgressModelImpl _$$SkillProgressModelImplFromJson(
        Map<String, dynamic> json) =>
    _$SkillProgressModelImpl(
      skillId: json['skill_id'] as String,
      skillName: json['skill_name'] as String,
      demonstrations: (json['demonstrations'] as num).toInt(),
      trend: json['trend'] as String,
      examples: (json['examples'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$SkillProgressModelImplToJson(
        _$SkillProgressModelImpl instance) =>
    <String, dynamic>{
      'skill_id': instance.skillId,
      'skill_name': instance.skillName,
      'demonstrations': instance.demonstrations,
      'trend': instance.trend,
      'examples': instance.examples,
    };
