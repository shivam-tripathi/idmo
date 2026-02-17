import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/daily_summary.dart';
import '../entities/session_summary.dart';
import '../entities/highlight.dart';
import '../entities/conversation_message.dart';

abstract class DashboardRepository {
  /// Get daily summary for a specific date
  Future<Either<Failure, DailySummary>> getDailySummary(
      String childId, DateTime date);

  /// Get session summary by ID
  Future<Either<Failure, SessionSummary>> getSessionSummary(
      String childId, String sessionId);

  /// Get highlights for the past N days
  Future<Either<Failure, List<Highlight>>> getHighlights(
      String childId, int days);

  /// List sessions with optional filters
  Future<Either<Failure, List<SessionSummary>>> listSessions(
    String childId, {
    String? characterId,
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
  });

  /// Get conversation history for a session
  Future<Either<Failure, List<ConversationMessage>>> getConversationHistory({
    required String childId,
    required String sessionId,
    int limit = 100,
  });
}
