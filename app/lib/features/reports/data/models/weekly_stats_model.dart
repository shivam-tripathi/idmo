import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/weekly_stats.dart';
import 'reports_daily_stats_model.dart';

part 'weekly_stats_model.freezed.dart';
part 'weekly_stats_model.g.dart';

@freezed
class WeeklyStatsModel with _$WeeklyStatsModel {
  const factory WeeklyStatsModel({
    @JsonKey(name: 'total_sessions') @Default(0) int totalSessions,
    @JsonKey(name: 'total_minutes') @Default(0.0) double totalMinutes,
    @JsonKey(name: 'skills_practiced') @Default(0) int skillsPracticed,
    @JsonKey(name: 'objectives_completed') @Default(0) int objectivesCompleted,
    @JsonKey(name: 'avg_energy_level') @Default(0.0) double avgEnergyLevel,
    @JsonKey(name: 'daily_breakdown') @Default([]) List<ReportsDailyStatsModel> dailyBreakdown,
  }) = _WeeklyStatsModel;

  factory WeeklyStatsModel.fromJson(Map<String, dynamic> json) =>
      _$WeeklyStatsModelFromJson(json);

  const WeeklyStatsModel._();

  WeeklyStats toDomain() => WeeklyStats(
        totalSessions: totalSessions,
        totalMinutes: totalMinutes,
        skillsPracticed: skillsPracticed,
        objectivesCompleted: objectivesCompleted,
        avgEnergyLevel: avgEnergyLevel,
        dailyBreakdown: dailyBreakdown.map((e) => e.toDomain()).toList(),
      );
}
