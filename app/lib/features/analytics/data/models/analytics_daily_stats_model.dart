import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/daily_stats.dart';

part 'analytics_daily_stats_model.freezed.dart';
part 'analytics_daily_stats_model.g.dart';

@freezed
class AnalyticsDailyStatsModel with _$AnalyticsDailyStatsModel {
  const factory AnalyticsDailyStatsModel({
    @JsonKey(name: 'session_count') @Default(0) int sessionCount,
    @JsonKey(name: 'total_minutes') @Default(0.0) double totalMinutes,
    @JsonKey(name: 'skills_practiced') @Default(0) int skillsPracticed,
    @JsonKey(name: 'objectives_mastered') @Default(0) int objectivesMastered,
    @JsonKey(name: 'avg_energy_level') @Default(0.0) double avgEnergyLevel,
  }) = _AnalyticsDailyStatsModel;

  factory AnalyticsDailyStatsModel.fromJson(Map<String, dynamic> json) =>
      _$AnalyticsDailyStatsModelFromJson(json);

  const AnalyticsDailyStatsModel._();

  DailyStats toDomain() => DailyStats(
        sessionCount: sessionCount,
        totalMinutes: totalMinutes,
        skillsPracticed: skillsPracticed,
        objectivesMastered: objectivesMastered,
        avgEnergyLevel: avgEnergyLevel,
      );
}
