import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../entities/conversation.dart';
import '../entities/message.dart';
import '../entities/agent_response.dart';

/// Repository interface for conversation operations
abstract class ConversationRepository {
  /// Create a new conversation session
  Future<Either<Failure, Conversation>> createSession(String childId);

  /// Get conversation by ID
  Future<Either<Failure, Conversation>> getConversation(String sessionId);

  /// Get all conversations for a child
  Future<Either<Failure, List<Conversation>>> getConversations(
    String childId, {
    int? limit,
  });

  /// Send a message and get streaming response
  Stream<Either<Failure, AgentResponse>> sendMessage({
    required String sessionId,
    required String childId,
    required String message,
  });

  /// Add message to conversation (local storage)
  Future<Either<Failure, Message>> addMessage({
    required String sessionId,
    required Message message,
  });

  /// Update conversation context
  Future<Either<Failure, Conversation>> updateContext({
    required String sessionId,
    required ConversationContext context,
  });

  /// Delete conversation session
  Future<Either<Failure, void>> deleteSession(String sessionId);

  /// Get conversation history (limited messages)
  Future<Either<Failure, List<Message>>> getHistory({
    required String sessionId,
    int? limit,
  });
}
