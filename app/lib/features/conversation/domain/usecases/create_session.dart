import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../repositories/conversation_repository.dart';

/// Use case for creating a new conversation session
class CreateSessionUseCase implements UseCase<String, CreateSessionParams> {
  final ConversationRepository repository;

  CreateSessionUseCase(this.repository);

  @override
  Future<Either<Failure, String>> call(CreateSessionParams params) {
    return repository.createSession(
      params.childId,
      params.characterId,
      params.trackId,
    );
  }
}

/// Parameters for creating a session
class CreateSessionParams {
  final String childId;
  final String? characterId;
  final String? trackId;

  CreateSessionParams({
    required this.childId,
    this.characterId,
    this.trackId,
  });
}
