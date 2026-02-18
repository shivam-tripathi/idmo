// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'learning_track_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$LearningTrackModelImpl _$$LearningTrackModelImplFromJson(
        Map<String, dynamic> json) =>
    _$LearningTrackModelImpl(
      trackId: json['track_id'] as String,
      slug: json['slug'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      subject: json['subject'] as String,
      board: json['board'] as String?,
      gradeLevel: json['grade_level'] as String?,
      ageRange: (json['age_range'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      totalObjectives: (json['total_objectives'] as num).toInt(),
      estimatedHours: (json['estimated_hours'] as num).toDouble(),
      tags: (json['tags'] as List<dynamic>).map((e) => e as String).toList(),
      isActive: json['is_active'] as bool? ?? true,
    );

Map<String, dynamic> _$$LearningTrackModelImplToJson(
        _$LearningTrackModelImpl instance) =>
    <String, dynamic>{
      'track_id': instance.trackId,
      'slug': instance.slug,
      'title': instance.title,
      'description': instance.description,
      'subject': instance.subject,
      'board': instance.board,
      'grade_level': instance.gradeLevel,
      'age_range': instance.ageRange,
      'total_objectives': instance.totalObjectives,
      'estimated_hours': instance.estimatedHours,
      'tags': instance.tags,
      'is_active': instance.isActive,
    };
