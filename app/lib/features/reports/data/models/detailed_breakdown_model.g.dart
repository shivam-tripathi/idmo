// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'detailed_breakdown_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DetailedBreakdownModel _$DetailedBreakdownModelFromJson(
        Map<String, dynamic> json) =>
    DetailedBreakdownModel(
      sessions: (json['sessions'] as List<dynamic>)
          .map((e) => SessionSummaryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      skillBreakdown: json['skill_breakdown'] as Map<String, dynamic>,
      trackProgress: json['track_progress'] as Map<String, dynamic>,
    );

Map<String, dynamic> _$DetailedBreakdownModelToJson(
        DetailedBreakdownModel instance) =>
    <String, dynamic>{
      'sessions': instance.sessions,
      'skill_breakdown': instance.skillBreakdown,
      'track_progress': instance.trackProgress,
    };

_$DetailedBreakdownModelImpl _$$DetailedBreakdownModelImplFromJson(
        Map<String, dynamic> json) =>
    _$DetailedBreakdownModelImpl(
      sessions: (json['sessions'] as List<dynamic>?)
              ?.map((e) =>
                  SessionSummaryModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      skillBreakdown:
          json['skillBreakdown'] as Map<String, dynamic>? ?? const {},
      trackProgress: json['trackProgress'] as Map<String, dynamic>? ?? const {},
    );

Map<String, dynamic> _$$DetailedBreakdownModelImplToJson(
        _$DetailedBreakdownModelImpl instance) =>
    <String, dynamic>{
      'sessions': instance.sessions,
      'skillBreakdown': instance.skillBreakdown,
      'trackProgress': instance.trackProgress,
    };
