import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/agent_response.dart';
import '../repositories/conversation_repository.dart';

/// Use case for sending a message and receiving streaming response
class SendMessageUseCase implements StreamUseCase<AgentResponse, SendMessageParams> {
  final ConversationRepository repository;

  SendMessageUseCase(this.repository);

  @override
  Stream<Either<Failure, AgentResponse>> call(SendMessageParams params) {
    return repository.sendMessage(
      sessionId: params.sessionId,
      childId: params.childId,
      message: params.message,
      messageId: params.messageId,
      characterId: params.characterId,
    );
  }
}

class SendMessageParams {
  final String sessionId;
  final String childId;
  final String message;
  final String messageId;
  final String? characterId;

  SendMessageParams({
    required this.sessionId,
    required this.childId,
    required this.message,
    required this.messageId,
    this.characterId,
  });
}
