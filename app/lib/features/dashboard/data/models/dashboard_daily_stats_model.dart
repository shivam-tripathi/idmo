import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/daily_stats.dart';

part 'dashboard_daily_stats_model.freezed.dart';
part 'dashboard_daily_stats_model.g.dart';

@freezed
class DashboardDailyStatsModel with _$DashboardDailyStatsModel {
  const factory DashboardDailyStatsModel({
    @JsonKey(name: 'session_count') @Default(0) int sessionCount,
    @JsonKey(name: 'total_minutes') @Default(0.0) double totalMinutes,
    @JsonKey(name: 'skills_practiced') @Default(0) int skillsPracticed,
    @JsonKey(name: 'objectives_mastered') @Default(0) int objectivesMastered,
    @JsonKey(name: 'avg_energy_level') @Default(0.0) double avgEnergyLevel,
  }) = _DashboardDailyStatsModel;

  factory DashboardDailyStatsModel.fromJson(Map<String, dynamic> json) =>
      _$DashboardDailyStatsModelFromJson(json);

  const DashboardDailyStatsModel._();

  DailyStats toDomain() => DailyStats(
        sessionCount: sessionCount,
        totalMinutes: totalMinutes,
        skillsPracticed: skillsPracticed,
        objectivesMastered: objectivesMastered,
        avgEnergyLevel: avgEnergyLevel,
      );
}
