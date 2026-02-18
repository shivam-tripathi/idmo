import '../../../../core/api/api_client.dart';
import '../../../../core/error/exceptions.dart';
import '../models/daily_summary_model.dart';
import '../models/session_summary_model.dart';
import '../models/highlight_model.dart';
import '../models/conversation_message_model.dart';

abstract class DashboardRemoteDataSource {
  /// Get daily summary for a specific date
  /// GET /api/v1/children/{child_id}/daily-summary?target_date={date}
  Future<DailySummaryModel> getDailySummary(String childId, DateTime date);

  /// Get session summary by ID
  /// GET /api/v1/children/{child_id}/sessions/{session_id}/summary
  Future<SessionSummaryModel> getSessionSummary(
      String childId, String sessionId);

  /// Get highlights for the past N days
  /// GET /api/v1/children/{child_id}/highlights?days={days}
  Future<List<HighlightModel>> getHighlights(String childId, int days);

  /// List sessions with optional filters
  /// GET /api/v1/children/{child_id}/sessions?character_id={id}&start_date={date}
  Future<List<SessionSummaryModel>> listSessions(
    String childId, {
    String? characterId,
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
  });

  /// Get conversation history for a session
  /// GET /api/v1/conversation/history/{session_id}?child_id={child_id}&limit={limit}
  Future<List<ConversationMessageModel>> getConversationHistory(
    String childId,
    String sessionId, {
    int limit = 100,
  });
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  final ApiClient apiClient;

  DashboardRemoteDataSourceImpl({required this.apiClient});

  String _localDateParam(DateTime value) {
    final local = value.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }

  Map<String, dynamic> _expectMap(dynamic value, String key) {
    if (value is Map<String, dynamic>) return value;
    throw ServerException('Invalid response format: missing or invalid "$key"');
  }

  List<dynamic> _expectList(dynamic value, String key) {
    if (value is List<dynamic>) return value;
    throw ServerException('Invalid response format: missing or invalid "$key"');
  }

  @override
  Future<DailySummaryModel> getDailySummary(
      String childId, DateTime date) async {
    final dateStr = _localDateParam(date); // Format: YYYY-MM-DD in user's local time
    final response = await apiClient.get(
      '/api/v1/children/$childId/daily-summary',
      queryParameters: {'target_date': dateStr},
    );

    // Backend returns: { "summary": { ... } }
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const ServerException('Invalid response format for daily summary');
    }
    final summaryData = _expectMap(data['summary'], 'summary');
    return DailySummaryModel.fromJson(summaryData);
  }

  @override
  Future<SessionSummaryModel> getSessionSummary(
      String childId, String sessionId) async {
    final response = await apiClient.get(
      '/api/v1/children/$childId/sessions/$sessionId/summary',
    );

    // Backend returns: { "summary": { ... } }
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const ServerException(
          'Invalid response format for session summary');
    }
    final summaryData = _expectMap(data['summary'], 'summary');
    return SessionSummaryModel.fromJson(summaryData);
  }

  @override
  Future<List<HighlightModel>> getHighlights(String childId, int days) async {
    final response = await apiClient.get(
      '/api/v1/children/$childId/highlights',
      queryParameters: {'days': days},
    );

    // Backend returns: { "highlights": [...], "total": N }
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const ServerException('Invalid response format for highlights');
    }
    final highlightsData = _expectList(data['highlights'], 'highlights');
    return highlightsData
        .map((json) => HighlightModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<SessionSummaryModel>> listSessions(
    String childId, {
    String? characterId,
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
  }) async {
    final queryParams = <String, dynamic>{};

    if (characterId != null) {
      queryParams['character_id'] = characterId;
    }
    if (startDate != null) {
      queryParams['start_date'] = _localDateParam(startDate); // YYYY-MM-DD local
    }
    if (endDate != null) {
      queryParams['end_date'] = _localDateParam(endDate); // YYYY-MM-DD local
    }
    if (limit != null) {
      queryParams['limit'] = limit;
    }

    final response = await apiClient.get(
      '/api/v1/children/$childId/sessions',
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );

    // Backend returns: { "sessions": [...], "total": N }
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const ServerException('Invalid response format for sessions');
    }
    final sessionsData = _expectList(data['sessions'], 'sessions');
    return sessionsData
        .map((json) =>
            SessionSummaryModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<ConversationMessageModel>> getConversationHistory(
    String childId,
    String sessionId, {
    int limit = 100,
  }) async {
    final response = await apiClient.get(
      '/api/v1/conversation/history/$sessionId',
      queryParameters: {
        'child_id': childId,
        'limit': limit,
      },
    );

    // Backend returns: { "messages": [...] }
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const ServerException(
          'Invalid response format for conversation history');
    }
    final messagesData = _expectList(data['messages'], 'messages');
    return messagesData
        .map((json) =>
            ConversationMessageModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
