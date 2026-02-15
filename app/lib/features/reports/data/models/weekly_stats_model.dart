import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/weekly_stats.dart';
import 'daily_stats_model.dart';

part 'weekly_stats_model.freezed.dart';
part 'weekly_stats_model.g.dart';

@freezed
@JsonSerializable(fieldRename: FieldRename.snake)
class WeeklyStatsModel with _$WeeklyStatsModel {
  const factory WeeklyStatsModel({
    @Default(0) int totalSessions,
    @Default(0.0) double totalMinutes,
    @Default(0) int skillsPracticed,
    @Default(0) int objectivesCompleted,
    @Default(0.0) double avgEnergyLevel,
    @Default([]) List<DailyStatsModel> dailyBreakdown,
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
