import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/weekly_report.dart';

abstract class ReportsRepository {
  /// Get weekly report for a specific week
  /// [week] should be in ISO week format: 2025-W07
  Future<Either<Failure, WeeklyReport>> getWeeklyReport(
    String childId,
    String week,
  );

  /// List historical weekly reports
  /// Returns a simplified list of report summaries
  Future<Either<Failure, List<Map<String, dynamic>>>> listWeeklyReports(
    String childId, {
    int limit = 12,
  });

  /// Export weekly report as PDF
  /// Returns export status and download URL when ready
  Future<Either<Failure, Map<String, dynamic>>> exportWeeklyReport(
    String childId,
    String week,
  );
}
