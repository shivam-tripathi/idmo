import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/conversation_message.dart';
import '../repositories/dashboard_repository.dart';

class GetConversationHistory implements UseCase<List<ConversationMessage>, ConversationHistoryParams> {
  final DashboardRepository repository;

  GetConversationHistory(this.repository);

  @override
  Future<Either<Failure, List<ConversationMessage>>> call(ConversationHistoryParams params) async {
    return await repository.getConversationHistory(
      childId: params.childId,
      sessionId: params.sessionId,
      limit: params.limit,
    );
  }
}

class ConversationHistoryParams {
  final String childId;
  final String sessionId;
  final int limit;

  const ConversationHistoryParams({
    required this.childId,
    required this.sessionId,
    this.limit = 200, // Increased default limit
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConversationHistoryParams &&
          runtimeType == other.runtimeType &&
          childId == other.childId &&
          sessionId == other.sessionId &&
          limit == other.limit;

  @override
  int get hashCode =>
      childId.hashCode ^ sessionId.hashCode ^ limit.hashCode;
}
