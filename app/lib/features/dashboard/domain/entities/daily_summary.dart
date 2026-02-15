import 'package:equatable/equatable.dart';
import 'session_summary.dart';
import 'highlight.dart';
import 'daily_stats.dart';

class DailySummary extends Equatable {
  final DateTime date;
  final String childId;
  final List<SessionSummary> sessions;
  final List<Highlight> highlights;
  final DailyStats stats;

  const DailySummary({
    required this.date,
    required this.childId,
    required this.sessions,
    required this.highlights,
    required this.stats,
  });

  @override
  List<Object?> get props => [
        date,
        childId,
        sessions,
        highlights,
        stats,
      ];
}
