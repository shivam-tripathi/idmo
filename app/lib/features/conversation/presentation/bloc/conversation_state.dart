import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/agent_response.dart';
import '../../domain/entities/message.dart';

part 'conversation_state.freezed.dart';

/// States for conversation bloc
@freezed
class ConversationState with _$ConversationState {
  /// Initial state - no session
  const factory ConversationState.initial() = _Initial;

  /// Creating new session
  const factory ConversationState.creatingSession() = _CreatingSession;

  /// Session ready, no messages yet
  const factory ConversationState.sessionReady({
    required String sessionId,
    required String childId,
  }) = _SessionReady;

  /// Loading message history
  const factory ConversationState.loadingHistory({
    required String sessionId,
    required String childId,
  }) = _LoadingHistory;

  /// Sending message (waiting for response)
  const factory ConversationState.sendingMessage({
    required String sessionId,
    required String childId,
    required List<Message> messages,
    required String pendingMessage,
  }) = _SendingMessage;

  /// Streaming response from agent (real-time updates)
  const factory ConversationState.streaming({
    required String sessionId,
    required String childId,
    required List<Message> messages,
    required String streamingText,
    required double? energyLevel,
  }) = _Streaming;

  /// Message sent successfully
  const factory ConversationState.messageSuccess({
    required String sessionId,
    required String childId,
    required List<Message> messages,
    required AgentResponse? lastResponse,
    String? sourceMessageId,  // Correlation ID from original send event
  }) = _MessageSuccess;

  /// History loaded successfully
  const factory ConversationState.historyLoaded({
    required String sessionId,
    required String childId,
    required List<Message> messages,
  }) = _HistoryLoaded;

  /// Error occurred
  const factory ConversationState.error({
    required String message,
    String? sessionId,
    String? childId,
    List<Message>? messages,
  }) = _Error;
}

/// Extension for convenience methods
extension ConversationStateX on ConversationState {
  /// Check if currently streaming
  bool get isStreaming => maybeMap(
        streaming: (_) => true,
        orElse: () => false,
      );

  /// Check if sending message
  bool get isSending => maybeMap(
        sendingMessage: (_) => true,
        orElse: () => false,
      );

  /// Check if loading
  bool get isLoading => maybeMap(
        creatingSession: (_) => true,
        loadingHistory: (_) => true,
        sendingMessage: (_) => true,
        orElse: () => false,
      );

  /// Get current session ID if available
  String? get sessionId => maybeMap(
        sessionReady: (state) => state.sessionId,
        loadingHistory: (state) => state.sessionId,
        sendingMessage: (state) => state.sessionId,
        streaming: (state) => state.sessionId,
        messageSuccess: (state) => state.sessionId,
        historyLoaded: (state) => state.sessionId,
        error: (state) => state.sessionId,
        orElse: () => null,
      );

  /// Get current child ID if available
  String? get childId => maybeMap(
        sessionReady: (state) => state.childId,
        loadingHistory: (state) => state.childId,
        sendingMessage: (state) => state.childId,
        streaming: (state) => state.childId,
        messageSuccess: (state) => state.childId,
        historyLoaded: (state) => state.childId,
        error: (state) => state.childId,
        orElse: () => null,
      );

  /// Get current messages if available
  List<Message>? get messages => maybeMap(
        sendingMessage: (state) => state.messages,
        streaming: (state) => state.messages,
        messageSuccess: (state) => state.messages,
        historyLoaded: (state) => state.messages,
        error: (state) => state.messages,
        orElse: () => null,
      );
}
