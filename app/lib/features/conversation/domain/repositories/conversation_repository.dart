import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/message.dart';
import '../entities/agent_response.dart';
import '../entities/voice_turn_response.dart';

/// Repository interface for conversation operations
abstract class ConversationRepository {
  /// Create a new conversation session (returns session ID)
  Future<Either<Failure, String>> createSession(
      String childId, String? characterId, String? trackId);

  /// Send a message and get streaming response
  Stream<Either<Failure, AgentResponse>> sendMessage({
    required String sessionId,
    required String childId,
    required String message,
    required String messageId,
    String? characterId,
  });

  /// Send a voice message (transcribe + respond)
  /// Either filePath (batch mode) or transcript (streaming mode) must be provided
  Future<Either<Failure, VoiceTurnResponse>> sendVoiceTurn({
    required String sessionId,
    required String childId,
    String? filePath,
    String? transcript,
  });

  /// Get conversation history (limited messages)
  Future<Either<Failure, List<Message>>> getHistory({
    required String sessionId,
    required String childId,
    int? limit,
  });

  /// Get last session ID for a child
  Future<Either<Failure, String?>> getLastSession(String childId);

  /// Delete conversation session
  Future<Either<Failure, Unit>> deleteSession({
    required String sessionId,
    required String childId,
  });

  /// Transcribe audio file to text (STT-only, no conversation response)
  /// Used as fallback when streaming STT fails or times out
  Future<Either<Failure, String>> transcribeAudio({
    required String childId,
    required String filePath,
  });
}
