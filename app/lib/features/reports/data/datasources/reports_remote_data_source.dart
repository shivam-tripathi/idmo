import '../../../../core/api/api_client.dart';
import '../../../../core/error/exceptions.dart';
import '../models/weekly_report_model.dart';

abstract class ReportsRemoteDataSource {
  /// Get weekly report for a specific week
  /// [week] should be in ISO week format: 2025-W07
  Future<WeeklyReportModel> getWeeklyReport(String childId, String week);

  /// List historical weekly reports
  /// Returns a simplified list of report summaries
  Future<List<Map<String, dynamic>>> listWeeklyReports(
    String childId, {
    int limit = 12,
  });

  /// Export weekly report as PDF
  /// Returns export status and download URL when ready
  Future<Map<String, dynamic>> exportWeeklyReport(String childId, String week);
}

class ReportsRemoteDataSourceImpl implements ReportsRemoteDataSource {
  final ApiClient apiClient;

  ReportsRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<WeeklyReportModel> getWeeklyReport(String childId, String week) async {
    final response = await apiClient.get(
      '/api/v1/analytics/children/$childId/weekly-report',
      queryParameters: {'week': week},
    );
    if (response.data is! Map<String, dynamic>) {
      throw const ServerException('Invalid response format for weekly report');
    }
    return WeeklyReportModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<Map<String, dynamic>>> listWeeklyReports(
    String childId, {
    int limit = 12,
  }) async {
    final response = await apiClient.get(
      '/api/v1/analytics/children/$childId/weekly-reports',
      queryParameters: {'limit': limit},
    );
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const ServerException(
          'Invalid response format for weekly reports list');
    }
    final reports = data['reports'];
    if (reports is! List<dynamic>) {
      throw const ServerException(
          'Invalid response format: missing or invalid "reports"');
    }
    return reports.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const ServerException('Invalid report item format in list');
      }
      return item;
    }).toList();
  }

  @override
  Future<Map<String, dynamic>> exportWeeklyReport(
    String childId,
    String week,
  ) async {
    final response = await apiClient.post(
      '/api/v1/analytics/children/$childId/weekly-report/$week/export',
    );
    if (response.data is! Map<String, dynamic>) {
      throw const ServerException('Invalid response format for export request');
    }
    return response.data as Map<String, dynamic>;
  }
}
