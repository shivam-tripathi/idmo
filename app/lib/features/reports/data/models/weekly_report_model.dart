import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/weekly_report.dart';
import 'win_model.dart';
import 'weekly_stats_model.dart';
import 'upcoming_item_model.dart';
import 'attention_item_model.dart';
import 'detailed_breakdown_model.dart';

part 'weekly_report_model.freezed.dart';
part 'weekly_report_model.g.dart';

@freezed
class WeeklyReportModel with _$WeeklyReportModel {
  const factory WeeklyReportModel({
    @JsonKey(name: 'report_id') required String reportId,
    @JsonKey(name: 'child_id') required String childId,
    required String week,
    @JsonKey(name: 'week_start') required DateTime weekStart,
    @JsonKey(name: 'week_end') required DateTime weekEnd,
    @Default([]) List<WinModel> wins,
    @JsonKey(name: 'activity_summary') required WeeklyStatsModel activitySummary,
    @JsonKey(name: 'whats_next') @Default([]) List<UpcomingItemModel> whatsNext,
    @JsonKey(name: 'needs_attention') @Default([]) List<AttentionItemModel> needsAttention,
    @JsonKey(name: 'detailed_breakdown') required DetailedBreakdownModel detailedBreakdown,
    @JsonKey(name: 'export_url') String? exportUrl,
  }) = _WeeklyReportModel;

  factory WeeklyReportModel.fromJson(Map<String, dynamic> json) =>
      _$WeeklyReportModelFromJson(json);

  const WeeklyReportModel._();

  WeeklyReport toDomain() => WeeklyReport(
        reportId: reportId,
        childId: childId,
        week: week,
        weekStart: weekStart,
        weekEnd: weekEnd,
        wins: wins.map((e) => e.toDomain()).toList(),
        activitySummary: activitySummary.toDomain(),
        whatsNext: whatsNext.map((e) => e.toDomain()).toList(),
        needsAttention: needsAttention.map((e) => e.toDomain()).toList(),
        detailedBreakdown: detailedBreakdown.toDomain(),
        exportUrl: exportUrl,
      );
}
