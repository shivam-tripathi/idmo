// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_daily_stats_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AnalyticsDailyStatsModelImpl _$$AnalyticsDailyStatsModelImplFromJson(
        Map<String, dynamic> json) =>
    _$AnalyticsDailyStatsModelImpl(
      sessionCount: (json['session_count'] as num?)?.toInt() ?? 0,
      totalMinutes: (json['total_minutes'] as num?)?.toDouble() ?? 0.0,
      skillsPracticed: (json['skills_practiced'] as num?)?.toInt() ?? 0,
      objectivesMastered: (json['objectives_mastered'] as num?)?.toInt() ?? 0,
      avgEnergyLevel: (json['avg_energy_level'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$$AnalyticsDailyStatsModelImplToJson(
        _$AnalyticsDailyStatsModelImpl instance) =>
    <String, dynamic>{
      'session_count': instance.sessionCount,
      'total_minutes': instance.totalMinutes,
      'skills_practiced': instance.skillsPracticed,
      'objectives_mastered': instance.objectivesMastered,
      'avg_energy_level': instance.avgEnergyLevel,
    };
