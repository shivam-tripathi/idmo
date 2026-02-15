// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weekly_stats_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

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
