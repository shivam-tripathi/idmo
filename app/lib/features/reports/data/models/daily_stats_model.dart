import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/daily_stats.dart';

part 'daily_stats_model.freezed.dart';
part 'daily_stats_model.g.dart';

@freezed
@JsonSerializable(fieldRename: FieldRename.snake)
class DailyStatsModel with _$DailyStatsModel {
  const factory DailyStatsModel({
    @Default(0) int sessionCount,
    @Default(0.0) double totalMinutes,
    @Default(0) int skillsPracticed,
    @Default(0) int objectivesMastered,
    @Default(0.0) double avgEnergyLevel,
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
