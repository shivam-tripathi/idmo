// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_stats_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DailyStatsModelImpl _$$DailyStatsModelImplFromJson(
        Map<String, dynamic> json) =>
    _$DailyStatsModelImpl(
      sessionCount: (json['sessionCount'] as num?)?.toInt() ?? 0,
      totalMinutes: (json['totalMinutes'] as num?)?.toDouble() ?? 0.0,
      skillsPracticed: (json['skillsPracticed'] as num?)?.toInt() ?? 0,
      objectivesMastered: (json['objectivesMastered'] as num?)?.toInt() ?? 0,
      avgEnergyLevel: (json['avgEnergyLevel'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$$DailyStatsModelImplToJson(
        _$DailyStatsModelImpl instance) =>
    <String, dynamic>{
      'sessionCount': instance.sessionCount,
      'totalMinutes': instance.totalMinutes,
      'skillsPracticed': instance.skillsPracticed,
      'objectivesMastered': instance.objectivesMastered,
      'avgEnergyLevel': instance.avgEnergyLevel,
    };
