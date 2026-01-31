import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/conversation.dart';
import '../repositories/conversation_repository.dart';

/// Use case for creating a new conversation session
class CreateSessionUseCase implements UseCase<Conversation, String> {
  final ConversationRepository repository;

  CreateSessionUseCase(this.repository);

  @override
  Future<Either<Failure, Conversation>> call(String childId) {
    return repository.createSession(childId);
  }
}
