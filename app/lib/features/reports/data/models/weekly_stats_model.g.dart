// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weekly_stats_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WeeklyStatsModel _$WeeklyStatsModelFromJson(Map<String, dynamic> json) =>
    WeeklyStatsModel(
      totalSessions: (json['total_sessions'] as num).toInt(),
      totalMinutes: (json['total_minutes'] as num).toDouble(),
      skillsPracticed: (json['skills_practiced'] as num).toInt(),
      objectivesCompleted: (json['objectives_completed'] as num).toInt(),
      avgEnergyLevel: (json['avg_energy_level'] as num).toDouble(),
      dailyBreakdown: (json['daily_breakdown'] as List<dynamic>)
          .map((e) => DailyStatsModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$WeeklyStatsModelToJson(WeeklyStatsModel instance) =>
    <String, dynamic>{
      'total_sessions': instance.totalSessions,
      'total_minutes': instance.totalMinutes,
      'skills_practiced': instance.skillsPracticed,
      'objectives_completed': instance.objectivesCompleted,
      'avg_energy_level': instance.avgEnergyLevel,
      'daily_breakdown': instance.dailyBreakdown,
    };

_$WeeklyStatsModelImpl _$$WeeklyStatsModelImplFromJson(
        Map<String, dynamic> json) =>
    _$WeeklyStatsModelImpl(
      totalSessions: (json['totalSessions'] as num?)?.toInt() ?? 0,
      totalMinutes: (json['totalMinutes'] as num?)?.toDouble() ?? 0.0,
      skillsPracticed: (json['skillsPracticed'] as num?)?.toInt() ?? 0,
      objectivesCompleted: (json['objectivesCompleted'] as num?)?.toInt() ?? 0,
      avgEnergyLevel: (json['avgEnergyLevel'] as num?)?.toDouble() ?? 0.0,
      dailyBreakdown: (json['dailyBreakdown'] as List<dynamic>?)
              ?.map((e) => DailyStatsModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$WeeklyStatsModelImplToJson(
        _$WeeklyStatsModelImpl instance) =>
    <String, dynamic>{
      'totalSessions': instance.totalSessions,
      'totalMinutes': instance.totalMinutes,
      'skillsPracticed': instance.skillsPracticed,
      'objectivesCompleted': instance.objectivesCompleted,
      'avgEnergyLevel': instance.avgEnergyLevel,
      'dailyBreakdown': instance.dailyBreakdown,
    };
