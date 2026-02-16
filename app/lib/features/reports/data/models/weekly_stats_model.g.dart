// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weekly_stats_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$WeeklyStatsModelImpl _$$WeeklyStatsModelImplFromJson(
        Map<String, dynamic> json) =>
    _$WeeklyStatsModelImpl(
      totalSessions: (json['total_sessions'] as num?)?.toInt() ?? 0,
      totalMinutes: (json['total_minutes'] as num?)?.toDouble() ?? 0.0,
      skillsPracticed: (json['skills_practiced'] as num?)?.toInt() ?? 0,
      objectivesCompleted: (json['objectives_completed'] as num?)?.toInt() ?? 0,
      avgEnergyLevel: (json['avg_energy_level'] as num?)?.toDouble() ?? 0.0,
      dailyBreakdown: (json['daily_breakdown'] as List<dynamic>?)
              ?.map((e) =>
                  ReportsDailyStatsModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$WeeklyStatsModelImplToJson(
        _$WeeklyStatsModelImpl instance) =>
    <String, dynamic>{
      'total_sessions': instance.totalSessions,
      'total_minutes': instance.totalMinutes,
      'skills_practiced': instance.skillsPracticed,
      'objectives_completed': instance.objectivesCompleted,
      'avg_energy_level': instance.avgEnergyLevel,
      'daily_breakdown': instance.dailyBreakdown,
    };
