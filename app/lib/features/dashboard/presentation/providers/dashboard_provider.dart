import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/app_providers.dart';
import '../../domain/entities/daily_summary.dart';
import '../../domain/entities/highlight.dart';
import '../../domain/entities/session_summary.dart';
import '../../domain/entities/conversation_message.dart';
import '../../domain/usecases/get_daily_summary.dart';
import '../../domain/usecases/get_highlights.dart';
import '../../domain/usecases/get_session_detail.dart';
import '../../domain/usecases/list_sessions.dart';
import '../../domain/usecases/get_conversation_history.dart'
    show GetConversationHistory, ConversationHistoryParams;

// Infrastructure providers are imported from app_providers.dart
// (apiClientProvider, dashboardRepositoryProvider)

// Use Case Providers

/// Provider for GetDailySummary use case
final getDailySummaryUseCaseProvider = Provider<GetDailySummary>((ref) {
  final repository = ref.watch(dashboardRepositoryProvider);
  return GetDailySummary(repository);
});

/// Provider for GetSessionDetail use case
final getSessionDetailUseCaseProvider = Provider<GetSessionDetail>((ref) {
  final repository = ref.watch(dashboardRepositoryProvider);
  return GetSessionDetail(repository);
});

/// Provider for GetHighlights use case
final getHighlightsUseCaseProvider = Provider<GetHighlights>((ref) {
  final repository = ref.watch(dashboardRepositoryProvider);
  return GetHighlights(repository);
});

/// Provider for ListSessions use case
final listSessionsUseCaseProvider = Provider<ListSessions>((ref) {
  final repository = ref.watch(dashboardRepositoryProvider);
  return ListSessions(repository);
});

/// Provider for GetConversationHistory use case
final getConversationHistoryUseCaseProvider = Provider<GetConversationHistory>((ref) {
  final repository = ref.watch(dashboardRepositoryProvider);
  return GetConversationHistory(repository);
});

// Data Providers

/// Parameters for daily summary
class DailySummaryParams {
  final String childId;
  final DateTime date;

  DailySummaryParams({
    required this.childId,
    required this.date,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailySummaryParams &&
          runtimeType == other.runtimeType &&
          childId == other.childId &&
          date.year == other.date.year &&
          date.month == other.date.month &&
          date.day == other.date.day;

  @override
  int get hashCode => childId.hashCode ^ date.year ^ date.month ^ date.day;
}

/// Provider for daily summary
final dailySummaryProvider = FutureProvider.family<DailySummary, DailySummaryParams>(
  (ref, params) async {
    final useCase = ref.watch(getDailySummaryUseCaseProvider);
    final result = await useCase(
      childId: params.childId,
      date: params.date,
    );
    return result.fold(
      (failure) => throw Exception(failure.message),
      (summary) => summary,
    );
  },
);

/// Parameters for session detail
class SessionDetailParams {
  final String childId;
  final String sessionId;

  SessionDetailParams({
    required this.childId,
    required this.sessionId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SessionDetailParams &&
          runtimeType == other.runtimeType &&
          childId == other.childId &&
          sessionId == other.sessionId;

  @override
  int get hashCode => childId.hashCode ^ sessionId.hashCode;
}

/// Provider for session detail
final sessionDetailProvider = FutureProvider.family<SessionSummary, SessionDetailParams>(
  (ref, params) async {
    final useCase = ref.watch(getSessionDetailUseCaseProvider);
    final result = await useCase(
      childId: params.childId,
      sessionId: params.sessionId,
    );
    return result.fold(
      (failure) => throw Exception(failure.message),
      (session) => session,
    );
  },
);

/// Parameters for highlights
class HighlightsParams {
  final String childId;
  final int days;

  HighlightsParams({
    required this.childId,
    required this.days,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HighlightsParams &&
          runtimeType == other.runtimeType &&
          childId == other.childId &&
          days == other.days;

  @override
  int get hashCode => childId.hashCode ^ days.hashCode;
}

/// Provider for highlights
final highlightsProvider = FutureProvider.family<List<Highlight>, HighlightsParams>(
  (ref, params) async {
    final useCase = ref.watch(getHighlightsUseCaseProvider);
    final result = await useCase(
      childId: params.childId,
      days: params.days,
    );
    return result.fold(
      (failure) => throw Exception(failure.message),
      (highlights) => highlights,
    );
  },
);

/// Parameters for sessions list
class SessionsListParams {
  final String childId;
  final String? characterId;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? limit;

  SessionsListParams({
    required this.childId,
    this.characterId,
    this.startDate,
    this.endDate,
    this.limit,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SessionsListParams &&
          runtimeType == other.runtimeType &&
          childId == other.childId &&
          characterId == other.characterId &&
          startDate == other.startDate &&
          endDate == other.endDate &&
          limit == other.limit;

  @override
  int get hashCode =>
      childId.hashCode ^
      (characterId?.hashCode ?? 0) ^
      (startDate?.hashCode ?? 0) ^
      (endDate?.hashCode ?? 0) ^
      (limit?.hashCode ?? 0);
}

/// Provider for sessions list
final sessionsListProvider = FutureProvider.family<List<SessionSummary>, SessionsListParams>(
  (ref, params) async {
    final useCase = ref.watch(listSessionsUseCaseProvider);
    final result = await useCase(
      childId: params.childId,
      characterId: params.characterId,
      startDate: params.startDate,
      endDate: params.endDate,
      limit: params.limit,
    );
    return result.fold(
      (failure) => throw Exception(failure.message),
      (sessions) => sessions,
    );
  },
);

/// Provider for conversation history
final conversationHistoryProvider = FutureProvider.family<List<ConversationMessage>, ConversationHistoryParams>(
  (ref, params) async {
    final useCase = ref.watch(getConversationHistoryUseCaseProvider);
    final result = await useCase(
      ConversationHistoryParams(
        childId: params.childId,
        sessionId: params.sessionId,
        limit: params.limit,
      ),
    );
    return result.fold(
      (failure) => throw Exception(failure.message),
      (messages) => messages,
    );
  },
);
