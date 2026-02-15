// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_summary_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SessionSummaryModelImpl _$$SessionSummaryModelImplFromJson(
        Map<String, dynamic> json) =>
    _$SessionSummaryModelImpl(
      sessionId: json['session_id'] as String,
      childId: json['child_id'] as String,
      characterId: json['character_id'] as String,
      startedAt: DateTime.parse(json['started_at'] as String),
      endedAt: json['ended_at'] == null
          ? null
          : DateTime.parse(json['ended_at'] as String),
      durationMinutes: (json['duration_minutes'] as num).toDouble(),
      messageCount: (json['message_count'] as num).toInt(),
      conversationSummary: json['conversation_summary'] as String,
      keyMoments: (json['key_moments'] as List<dynamic>?)
              ?.map((e) => KeyMomentModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      skillsPracticed: (json['skills_practiced'] as List<dynamic>?)
              ?.map(
                  (e) => SkillProgressModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      academicSnapshot: json['academic_snapshot'] == null
          ? null
          : AcademicSnapshotModel.fromJson(
              json['academic_snapshot'] as Map<String, dynamic>),
      energyTrend: (json['energy_trend'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
      generatedAt: DateTime.parse(json['generated_at'] as String),
    );

Map<String, dynamic> _$$SessionSummaryModelImplToJson(
        _$SessionSummaryModelImpl instance) =>
    <String, dynamic>{
      'session_id': instance.sessionId,
      'child_id': instance.childId,
      'character_id': instance.characterId,
      'started_at': instance.startedAt.toIso8601String(),
      'ended_at': instance.endedAt?.toIso8601String(),
      'duration_minutes': instance.durationMinutes,
      'message_count': instance.messageCount,
      'conversation_summary': instance.conversationSummary,
      'key_moments': instance.keyMoments,
      'skills_practiced': instance.skillsPracticed,
      'academic_snapshot': instance.academicSnapshot,
      'energy_trend': instance.energyTrend,
      'generated_at': instance.generatedAt.toIso8601String(),
    };
