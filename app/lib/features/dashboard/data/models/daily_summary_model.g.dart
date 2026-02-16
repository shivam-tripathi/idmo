// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_summary_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DailySummaryModelImpl _$$DailySummaryModelImplFromJson(
        Map<String, dynamic> json) =>
    _$DailySummaryModelImpl(
      date: DateTime.parse(json['date'] as String),
      childId: json['child_id'] as String,
      sessions: (json['sessions'] as List<dynamic>?)
              ?.map((e) =>
                  SessionSummaryModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      highlights: (json['highlights'] as List<dynamic>?)
              ?.map((e) => HighlightModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      stats: DashboardDailyStatsModel.fromJson(
          json['stats'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$DailySummaryModelImplToJson(
        _$DailySummaryModelImpl instance) =>
    <String, dynamic>{
      'date': instance.date.toIso8601String(),
      'child_id': instance.childId,
      'sessions': instance.sessions,
      'highlights': instance.highlights,
      'stats': instance.stats,
    };
