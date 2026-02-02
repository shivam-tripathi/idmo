import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/voice_turn_response.dart';
import '../repositories/conversation_repository.dart';

/// Use case for sending a voice message and receiving response
class SendVoiceTurnUseCase implements UseCase<VoiceTurnResponse, SendVoiceTurnParams> {
  final ConversationRepository repository;

  SendVoiceTurnUseCase(this.repository);

  @override
  Future<Either<Failure, VoiceTurnResponse>> call(SendVoiceTurnParams params) {
    return repository.sendVoiceTurn(
      sessionId: params.sessionId,
      childId: params.childId,
      filePath: params.filePath,
    );
  }
}

class SendVoiceTurnParams {
  final String sessionId;
  final String childId;
  final String filePath;

  SendVoiceTurnParams({
    required this.sessionId,
    required this.childId,
    required this.filePath,
  });
}
