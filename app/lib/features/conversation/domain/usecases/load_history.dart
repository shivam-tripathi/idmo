import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/message.dart';
import '../repositories/conversation_repository.dart';

/// Use case for loading conversation history
class LoadHistoryUseCase implements UseCase<List<Message>, LoadHistoryParams> {
  final ConversationRepository repository;

  LoadHistoryUseCase(this.repository);

  @override
  Future<Either<Failure, List<Message>>> call(LoadHistoryParams params) {
    return repository.getHistory(
      sessionId: params.sessionId,
      childId: params.childId,
      limit: params.limit,
    );
  }
}

class LoadHistoryParams {
  final String sessionId;
  final String childId;
  final int? limit;

  LoadHistoryParams({
    required this.sessionId,
    required this.childId,
    this.limit,
  });
}
