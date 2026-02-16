import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/daily_stats.dart';

part 'reports_daily_stats_model.freezed.dart';
part 'reports_daily_stats_model.g.dart';

@freezed
class ReportsDailyStatsModel with _$ReportsDailyStatsModel {
  const factory ReportsDailyStatsModel({
    @JsonKey(name: 'session_count') @Default(0) int sessionCount,
    @JsonKey(name: 'total_minutes') @Default(0.0) double totalMinutes,
    @JsonKey(name: 'skills_practiced') @Default(0) int skillsPracticed,
    @JsonKey(name: 'objectives_mastered') @Default(0) int objectivesMastered,
    @JsonKey(name: 'avg_energy_level') @Default(0.0) double avgEnergyLevel,
  }) = _ReportsDailyStatsModel;

  factory ReportsDailyStatsModel.fromJson(Map<String, dynamic> json) =>
      _$ReportsDailyStatsModelFromJson(json);

  const ReportsDailyStatsModel._();

  DailyStats toDomain() => DailyStats(
        sessionCount: sessionCount,
        totalMinutes: totalMinutes,
        skillsPracticed: skillsPracticed,
        objectivesMastered: objectivesMastered,
        avgEnergyLevel: avgEnergyLevel,
      );
}
