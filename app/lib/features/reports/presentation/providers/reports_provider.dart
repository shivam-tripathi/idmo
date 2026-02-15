import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/app_providers.dart';
import '../../domain/entities/weekly_report.dart';
import '../../domain/usecases/get_weekly_report.dart';
import '../../domain/usecases/list_weekly_reports.dart';
import '../../domain/usecases/export_weekly_report.dart';

// Use Case Providers

final getWeeklyReportUseCaseProvider = Provider<GetWeeklyReport>((ref) {
  final repository = ref.watch(reportsRepositoryProvider);
  return GetWeeklyReport(repository);
});

final listWeeklyReportsUseCaseProvider = Provider<ListWeeklyReports>((ref) {
  final repository = ref.watch(reportsRepositoryProvider);
  return ListWeeklyReports(repository);
});

final exportWeeklyReportUseCaseProvider = Provider<ExportWeeklyReport>((ref) {
  final repository = ref.watch(reportsRepositoryProvider);
  return ExportWeeklyReport(repository);
});

// Data Providers

/// Parameters for weekly report
@immutable
class WeeklyReportParams {
  final String childId;
  final String week;

  const WeeklyReportParams({
    required this.childId,
    required this.week,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeeklyReportParams &&
          childId == other.childId &&
          week == other.week;

  @override
  int get hashCode => childId.hashCode ^ week.hashCode;
}

/// Provider for weekly report
final weeklyReportProvider = FutureProvider.family<WeeklyReport, WeeklyReportParams>(
  (ref, params) async {
    final useCase = ref.watch(getWeeklyReportUseCaseProvider);
    final result = await useCase(
      GetWeeklyReportParams(
        childId: params.childId,
        week: params.week,
      ),
    );
    return result.fold(
      (failure) => throw Exception(failure.message),
      (report) => report,
    );
  },
);

/// Provider for reports history
final reportsHistoryProvider = FutureProvider.family<List<Map<String, dynamic>>, String>(
  (ref, childId) async {
    final useCase = ref.watch(listWeeklyReportsUseCaseProvider);
    final result = await useCase(
      ListWeeklyReportsParams(childId: childId),
    );
    return result.fold(
      (failure) => throw Exception(failure.message),
      (reports) => reports,
    );
  },
);

/// Parameters for export report action
@immutable
class ExportReportParams {
  final String childId;
  final String week;

  const ExportReportParams({
    required this.childId,
    required this.week,
  });
}

/// Provider for export report action
final exportReportProvider = FutureProvider.family<String, ExportReportParams>(
  (ref, params) async {
    final useCase = ref.watch(exportWeeklyReportUseCaseProvider);
    final result = await useCase(
      ExportWeeklyReportParams(
        childId: params.childId,
        week: params.week,
      ),
    );
    return result.fold(
      (failure) => throw Exception(failure.message),
      (exportData) {
        final downloadUrl = exportData['download_url'] as String?;
        if (downloadUrl != null) {
          return downloadUrl;
        } else {
          throw Exception('Export completed but no download URL received');
        }
      },
    );
  },
);
