import 'package:equatable/equatable.dart';
import 'win.dart';
import 'weekly_stats.dart';
import 'upcoming_item.dart';
import 'attention_item.dart';
import 'detailed_breakdown.dart';

class WeeklyReport extends Equatable {
  final String reportId;
  final String childId;
  final String week;
  final DateTime weekStart;
  final DateTime weekEnd;
  final List<Win> wins;
  final WeeklyStats activitySummary;
  final List<UpcomingItem> whatsNext;
  final List<AttentionItem> needsAttention;
  final DetailedBreakdown detailedBreakdown;
  final String? exportUrl;

  const WeeklyReport({
    required this.reportId,
    required this.childId,
    required this.week,
    required this.weekStart,
    required this.weekEnd,
    required this.wins,
    required this.activitySummary,
    required this.whatsNext,
    required this.needsAttention,
    required this.detailedBreakdown,
    this.exportUrl,
  });

  @override
  List<Object?> get props => [
        reportId,
        childId,
        week,
        weekStart,
        weekEnd,
        wins,
        activitySummary,
        whatsNext,
        needsAttention,
        detailedBreakdown,
        exportUrl,
      ];
}
