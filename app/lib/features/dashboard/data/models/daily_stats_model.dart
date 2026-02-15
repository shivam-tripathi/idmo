import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/daily_stats.dart';

part 'daily_stats_model.freezed.dart';
part 'daily_stats_model.g.dart';

@freezed
class DailyStatsModel with _$DailyStatsModel {
  const factory DailyStatsModel({
    @JsonKey(name: 'session_count') @Default(0) int sessionCount,
    @JsonKey(name: 'total_minutes') @Default(0.0) double totalMinutes,
    @JsonKey(name: 'skills_practiced') @Default(0) int skillsPracticed,
    @JsonKey(name: 'objectives_mastered') @Default(0) int objectivesMastered,
    @JsonKey(name: 'avg_energy_level') @Default(0.0) double avgEnergyLevel,
  }) = _DailyStatsModel;

  factory DailyStatsModel.fromJson(Map<String, dynamic> json) =>
      _$DailyStatsModelFromJson(json);

  const DailyStatsModel._();

  DailyStats toDomain() => DailyStats(
        sessionCount: sessionCount,
        totalMinutes: totalMinutes,
        skillsPracticed: skillsPracticed,
        objectivesMastered: objectivesMastered,
        avgEnergyLevel: avgEnergyLevel,
      );
}
