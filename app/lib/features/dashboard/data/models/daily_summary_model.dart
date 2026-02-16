import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/daily_summary.dart';
import 'session_summary_model.dart';
import 'highlight_model.dart';
import 'dashboard_daily_stats_model.dart';

part 'daily_summary_model.freezed.dart';
part 'daily_summary_model.g.dart';

@freezed
class DailySummaryModel with _$DailySummaryModel {
  const factory DailySummaryModel({
    required DateTime date,
    @JsonKey(name: 'child_id') required String childId,
    @Default([]) List<SessionSummaryModel> sessions,
    @Default([]) List<HighlightModel> highlights,
    required DashboardDailyStatsModel stats,
  }) = _DailySummaryModel;

  factory DailySummaryModel.fromJson(Map<String, dynamic> json) =>
      _$DailySummaryModelFromJson(json);

  const DailySummaryModel._();

  DailySummary toDomain() => DailySummary(
        date: date,
        childId: childId,
        sessions: sessions.map((s) => s.toDomain()).toList(),
        highlights: highlights.map((h) => h.toDomain()).toList(),
        stats: stats.toDomain(),
      );
}
