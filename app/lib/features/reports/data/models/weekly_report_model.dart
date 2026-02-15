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
@JsonSerializable(fieldRename: FieldRename.snake)
class WeeklyReportModel with _$WeeklyReportModel {
  const factory WeeklyReportModel({
    required String reportId,
    required String childId,
    required String week,
    required DateTime weekStart,
    required DateTime weekEnd,
    @Default([]) List<WinModel> wins,
    required WeeklyStatsModel activitySummary,
    @Default([]) List<UpcomingItemModel> whatsNext,
    @Default([]) List<AttentionItemModel> needsAttention,
    required DetailedBreakdownModel detailedBreakdown,
    String? exportUrl,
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
