import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/voice_turn_response.dart';

part 'conversation_event.freezed.dart';

/// Events for conversation bloc
@freezed
class ConversationEvent with _$ConversationEvent {
  /// Create a new conversation session
  const factory ConversationEvent.createSession({
    required String childId,
    String? characterId,
    String? trackId,
  }) = CreateSessionEvent;

  /// Send a message in current session
  const factory ConversationEvent.sendMessage({
    required String message,
    String? characterId,
    String? messageId,  // Optional correlation ID for voice messages
  }) = SendMessageEvent;

  /// Load conversation history
  const factory ConversationEvent.loadHistory({
    int? limit,
  }) = LoadHistoryEvent;

  /// Resume existing session
  const factory ConversationEvent.resumeSession({
    required String sessionId,
    required String childId,
    String? characterId,
  }) = ResumeSessionEvent;

  /// Delete current session
  const factory ConversationEvent.deleteSession() = DeleteSessionEvent;

  /// Retry after error
  const factory ConversationEvent.retry() = RetryEvent;

  /// Clear error state
  const factory ConversationEvent.clearError() = ClearErrorEvent;

  /// Receive a voice response and update messages
  const factory ConversationEvent.voiceResponseReceived({
    required String transcript,
    required String responseText,
    // Agent state fields (Bug #2 & #3 fix)
    String? mode,
    int? energyLevel,
    bool? shouldAssess,
    List<String>? activeSkills,
    Map<String, dynamic>? skillAttempted,
    Map<String, dynamic>? safetyFlags,
    WordAlignment? alignment,
  }) = VoiceResponseReceivedEvent;

  /// Apply alignment data to the assistant message for a given source message ID
  const factory ConversationEvent.applyAlignment({
    required String sourceMessageId,
    required WordAlignment alignment,
  }) = ApplyAlignmentEvent;
}
