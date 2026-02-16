// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_stats_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DailyStatsModel _$DailyStatsModelFromJson(Map<String, dynamic> json) =>
    DailyStatsModel(
      sessionCount: (json['session_count'] as num).toInt(),
      totalMinutes: (json['total_minutes'] as num).toDouble(),
      skillsPracticed: (json['skills_practiced'] as num).toInt(),
      objectivesMastered: (json['objectives_mastered'] as num).toInt(),
      avgEnergyLevel: (json['avg_energy_level'] as num).toDouble(),
    );

Map<String, dynamic> _$DailyStatsModelToJson(DailyStatsModel instance) =>
    <String, dynamic>{
      'session_count': instance.sessionCount,
      'total_minutes': instance.totalMinutes,
      'skills_practiced': instance.skillsPracticed,
      'objectives_mastered': instance.objectivesMastered,
      'avg_energy_level': instance.avgEnergyLevel,
    };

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
