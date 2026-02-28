import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/entities/safety_flags.dart';
import '../../../../core/utils/logger.dart';
import '../../domain/entities/message.dart';
import '../../domain/entities/agent_response.dart';
import '../../domain/usecases/create_session.dart';
import '../../domain/usecases/send_message.dart';
import '../../domain/usecases/load_history.dart';
import 'conversation_event.dart';
import 'conversation_state.dart';

/// Bloc for managing conversation state
class ConversationBloc extends Bloc<ConversationEvent, ConversationState> {
  final CreateSessionUseCase createSession;
  final SendMessageUseCase sendMessage;
  final LoadHistoryUseCase loadHistory;

  String? _currentSessionId;
  String? _currentChildId;
  String? _currentCharacterId;
  List<Message> _currentMessages = [];
  StreamSubscription? _streamSubscription;
  final Map<String, int> _assistantIndexBySourceId = {};
  AgentResponse? _lastAgentResponse;

  ConversationBloc({
    required this.createSession,
    required this.sendMessage,
    required this.loadHistory,
  }) : super(const ConversationState.initial()) {
    on<CreateSessionEvent>(_onCreateSession);
    on<SendMessageEvent>(_onSendMessage);
    on<LoadHistoryEvent>(_onLoadHistory);
    on<ResumeSessionEvent>(_onResumeSession);
    on<DeleteSessionEvent>(_onDeleteSession);
    on<RetryEvent>(_onRetry);
    on<ClearErrorEvent>(_onClearError);
    on<VoiceResponseReceivedEvent>(_onVoiceResponseReceived);
    on<ApplyAlignmentEvent>(_onApplyAlignment);
  }

  Future<void> _onCreateSession(
    CreateSessionEvent event,
    Emitter<ConversationState> emit,
  ) async {
    emit(const ConversationState.creatingSession());

    final result = await createSession(CreateSessionParams(
      childId: event.childId,
      characterId: event.characterId,
      trackId: event.trackId,
    ));

    result.fold(
      (failure) => emit(ConversationState.error(
        message: failure.message,
      )),
      (sessionId) {
        _currentSessionId = sessionId;
        _currentChildId = event.childId;
        _currentCharacterId = event.characterId;
        _currentMessages = [];
        _assistantIndexBySourceId.clear();
        _lastAgentResponse = null;
        emit(ConversationState.sessionReady(
          sessionId: sessionId,
          childId: event.childId,
        ));
      },
    );
  }

  Future<void> _onSendMessage(
    SendMessageEvent event,
    Emitter<ConversationState> emit,
  ) async {
    if (_currentSessionId == null || _currentChildId == null) {
      emit(const ConversationState.error(
        message: 'No active session. Please create a session first.',
      ));
      return;
    }

    // Add user message to local state immediately
    final userMessage = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sessionId: _currentSessionId!,
      role: MessageRole.user,
      content: event.message,
      timestamp: DateTime.now(),
    );
    _currentMessages = [..._currentMessages, userMessage];

    emit(ConversationState.sendingMessage(
      sessionId: _currentSessionId!,
      childId: _currentChildId!,
      messages: _currentMessages,
      pendingMessage: event.message,
    ));

    // Cancel any existing stream subscription
    await _streamSubscription?.cancel();

    // Track the source messageId for correlation (e.g., voice messages)
    final sourceMessageId = event.messageId;

    // Start streaming response
    final messageStream = sendMessage(SendMessageParams(
      sessionId: _currentSessionId!,
      childId: _currentChildId!,
      message: event.message,
      messageId: userMessage.id,
      characterId: event.characterId ?? _currentCharacterId,
    ));

    String streamingText = '';
    double? lastEnergyLevel;
    AgentResponse? lastResponse;
    bool streamDone = false;
    bool finalEmitted = false;

    AppLogger.i('[Bloc] Subscribing to message stream');
    _streamSubscription = messageStream.listen(
      (either) {
        AppLogger.d('[Bloc] Received stream event');
        either.fold(
          (failure) {
            AppLogger.e('[Bloc] Stream failure: ${failure.message}');
            if (!emit.isDone) {
              emit(ConversationState.error(
                message: failure.message,
                sessionId: _currentSessionId,
                childId: _currentChildId,
                messages: _currentMessages,
              ));
            }
          },
          (agentResponse) {
            lastResponse = agentResponse;
            // Update streaming text
            streamingText = agentResponse.responseText;
            lastEnergyLevel = agentResponse.energyLevel.toDouble();

            AppLogger.d(
                '[Bloc] Got response text (${streamingText.length} chars), emitting streaming state');
            if (!emit.isDone) {
              final nextState = ConversationState.streaming(
                sessionId: _currentSessionId!,
                childId: _currentChildId!,
                messages: _currentMessages,
                streamingText: streamingText,
                energyLevel: lastEnergyLevel,
              );
              AppLogger.d('[Bloc] Emitting: $nextState');
              emit(nextState);
            }

            // If this response has high confidence (>0.7), it's likely the final complete response
            // Add the message immediately instead of waiting for onDone
            if (!finalEmitted &&
                agentResponse.confidence > 0.7 &&
                streamingText.isNotEmpty &&
                !emit.isDone) {
              AppLogger.i(
                  '[Bloc] High confidence response, adding message immediately');
              final assistantMessage = Message(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                sessionId: _currentSessionId!,
                role: MessageRole.assistant,
                content: streamingText,
                timestamp: DateTime.now(),
                metadata: MessageMetadata(
                  energyLevel: lastEnergyLevel?.toInt(),
                  activeSkills: agentResponse.activeSkills,
                ),
              );
              _currentMessages = [..._currentMessages, assistantMessage];
              finalEmitted = true;

              _lastAgentResponse = agentResponse;
              emit(ConversationState.messageSuccess(
                sessionId: _currentSessionId!,
                childId: _currentChildId!,
                messages: _currentMessages,
                lastResponse: agentResponse,
                sourceMessageId: sourceMessageId,
              ));
              _recordAssistantIndexForSource(sourceMessageId);
            }
          },
        );
      },
      onDone: () {
        streamDone = true;
        AppLogger.i(
            '[Bloc] Stream onDone called, streamingText length=${streamingText.length}');
        final finalText = streamingText.isNotEmpty
            ? streamingText
            : (lastResponse?.responseText ?? '');

        // Streaming complete - add assistant message to history
        if (finalText.isNotEmpty && !emit.isDone && !finalEmitted) {
          final assistantMessage = Message(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            sessionId: _currentSessionId!,
            role: MessageRole.assistant,
            content: finalText,
            timestamp: DateTime.now(),
            metadata: MessageMetadata(
              energyLevel: lastEnergyLevel?.toInt(),
              activeSkills: lastResponse?.activeSkills ?? [],
            ),
          );
          _currentMessages = [..._currentMessages, assistantMessage];
          finalEmitted = true;

          AppLogger.i(
              '[Bloc] Emitting messageSuccess with ${_currentMessages.length} messages');
          _lastAgentResponse = lastResponse;
          emit(ConversationState.messageSuccess(
            sessionId: _currentSessionId!,
            childId: _currentChildId!,
            messages: _currentMessages,
            lastResponse: lastResponse,
            sourceMessageId: sourceMessageId,
          ));
          _recordAssistantIndexForSource(sourceMessageId);
        } else {
          AppLogger.w(
              '[Bloc] onDone called with empty response; clearing loading state');
          if (!emit.isDone) {
            _lastAgentResponse = lastResponse;
            emit(ConversationState.messageSuccess(
              sessionId: _currentSessionId!,
              childId: _currentChildId!,
              messages: _currentMessages,
              lastResponse: lastResponse,
              sourceMessageId: sourceMessageId,
            ));
            _recordAssistantIndexForSource(sourceMessageId);
          }
        }
      },
      onError: (error) {
        streamDone = true;
        AppLogger.e('[Bloc] Stream error: $error');
        if (!emit.isDone) {
          emit(ConversationState.error(
            message: 'Stream error: $error',
            sessionId: _currentSessionId,
            childId: _currentChildId,
            messages: _currentMessages,
          ));
        }
      },
    );

    // Keep the handler alive until the stream completes so emit stays valid.
    await _streamSubscription?.asFuture<void>().catchError((_) {});
    AppLogger.i('[Bloc] Message stream completed');
    if (!emit.isDone && !streamDone) {
      AppLogger.w(
          '[Bloc] Stream completed without onDone; forcing success state');
      final finalText = streamingText.isNotEmpty
          ? streamingText
          : (lastResponse?.responseText ?? '');
      if (finalText.isNotEmpty && !finalEmitted) {
        final assistantMessage = Message(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          sessionId: _currentSessionId!,
          role: MessageRole.assistant,
          content: finalText,
          timestamp: DateTime.now(),
          metadata: MessageMetadata(
            energyLevel: lastEnergyLevel?.toInt(),
            activeSkills: lastResponse?.activeSkills ?? [],
          ),
        );
        _currentMessages = [..._currentMessages, assistantMessage];
        finalEmitted = true;
      }
      _lastAgentResponse = lastResponse;
      emit(ConversationState.messageSuccess(
        sessionId: _currentSessionId!,
        childId: _currentChildId!,
        messages: _currentMessages,
        lastResponse: lastResponse,
        sourceMessageId: sourceMessageId,
      ));
      _recordAssistantIndexForSource(sourceMessageId);
    }
  }

  Future<void> _onLoadHistory(
    LoadHistoryEvent event,
    Emitter<ConversationState> emit,
  ) async {
    if (_currentSessionId == null) {
      emit(const ConversationState.error(
        message: 'No active session to load history for.',
      ));
      return;
    }
    if (_currentChildId == null) {
      emit(const ConversationState.error(
        message: 'No child context to load history for.',
      ));
      return;
    }

    emit(ConversationState.loadingHistory(
      sessionId: _currentSessionId!,
      childId: _currentChildId!,
    ));

    final result = await loadHistory(LoadHistoryParams(
      sessionId: _currentSessionId!,
      childId: _currentChildId!,
      limit: event.limit,
    ));

    result.fold(
      (failure) => emit(ConversationState.error(
        message: failure.message,
        sessionId: _currentSessionId,
        childId: _currentChildId,
      )),
      (messages) {
        _currentMessages = messages;
        _assistantIndexBySourceId.clear();
        emit(ConversationState.historyLoaded(
          sessionId: _currentSessionId!,
          childId: _currentChildId!,
          messages: messages,
        ));
      },
    );
  }

  Future<void> _onResumeSession(
    ResumeSessionEvent event,
    Emitter<ConversationState> emit,
  ) async {
    _currentSessionId = event.sessionId;
    _currentChildId = event.childId;
    _currentCharacterId = event.characterId ?? _currentCharacterId;
    _assistantIndexBySourceId.clear();
    _lastAgentResponse = null;
    emit(ConversationState.loadingHistory(
      sessionId: event.sessionId,
      childId: _currentChildId ?? 'unknown',
    ));

    add(LoadHistoryEvent(limit: 50));
  }

  Future<void> _onDeleteSession(
    DeleteSessionEvent event,
    Emitter<ConversationState> emit,
  ) async {
    await _streamSubscription?.cancel();

    _currentSessionId = null;
    _currentChildId = null;
    _currentMessages = [];
    _assistantIndexBySourceId.clear();
    _lastAgentResponse = null;

    emit(const ConversationState.initial());
  }

  Future<void> _onRetry(
    RetryEvent event,
    Emitter<ConversationState> emit,
  ) async {
    final lastUserMessage = _currentMessages.lastWhere(
      (msg) => msg.role == MessageRole.user,
      orElse: () => Message(
        id: '',
        sessionId: _currentSessionId ?? '',
        role: MessageRole.user,
        content: '',
        timestamp: DateTime.now(),
      ),
    );

    if (lastUserMessage.content.isNotEmpty) {
      add(SendMessageEvent(message: lastUserMessage.content));
    }
  }

  void _onClearError(
    ClearErrorEvent event,
    Emitter<ConversationState> emit,
  ) {
    if (_currentSessionId != null && _currentChildId != null) {
      if (_currentMessages.isEmpty) {
        emit(ConversationState.sessionReady(
          sessionId: _currentSessionId!,
          childId: _currentChildId!,
        ));
      } else {
        emit(ConversationState.historyLoaded(
          sessionId: _currentSessionId!,
          childId: _currentChildId!,
          messages: _currentMessages,
        ));
      }
    } else {
      emit(const ConversationState.initial());
    }
  }

  void _onVoiceResponseReceived(
    VoiceResponseReceivedEvent event,
    Emitter<ConversationState> emit,
  ) {
    if (_currentSessionId == null || _currentChildId == null) {
      emit(const ConversationState.error(
        message: 'No active session. Please create a session first.',
      ));
      return;
    }

    final userMessage = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sessionId: _currentSessionId!,
      role: MessageRole.user,
      content: event.transcript,
      timestamp: DateTime.now(),
    );

    final mode = _parseConversationMode(event.mode);
    final skillAttempted = event.skillAttempted;
    final skillAttempt = _buildSkillAttempt(skillAttempted);
    final safetyFlags = _parseSafetyFlags(event.safetyFlags);

    final metadata = MessageMetadata(
      mode: mode,
      energyLevel: event.energyLevel,
      shouldAssess: event.shouldAssess,
      activeSkills: event.activeSkills,
      skillAttemptId: skillAttempted?['skill_id'] as String?,
      safetyFlags: safetyFlags,
      alignment: event.alignment,
    );

    final assistantMessage = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sessionId: _currentSessionId!,
      role: MessageRole.assistant,
      content: event.responseText,
      timestamp: DateTime.now(),
      metadata: metadata,
    );

    _currentMessages = [..._currentMessages, userMessage, assistantMessage];

    _lastAgentResponse = AgentResponse(
      responseText: event.responseText,
      skillAttempted: skillAttempt,
      energyLevel: event.energyLevel ?? 5,
      shouldAssess: event.shouldAssess ?? false,
      safetyFlags: safetyFlags ?? const SafetyFlags.safe(),
      mode: event.mode ?? 'free_conversation',
      confidence: 1.0,
      activeSkills: event.activeSkills ?? const [],
    );

    emit(ConversationState.messageSuccess(
      sessionId: _currentSessionId!,
      childId: _currentChildId!,
      messages: _currentMessages,
      lastResponse: _lastAgentResponse,
    ));
  }

  void _recordAssistantIndexForSource(String? sourceMessageId) {
    if (sourceMessageId == null) return;
    final index = _currentMessages.lastIndexWhere(
      (msg) => msg.role == MessageRole.assistant,
    );
    if (index >= 0) {
      _assistantIndexBySourceId[sourceMessageId] = index;
    }
  }

  void _onApplyAlignment(
    ApplyAlignmentEvent event,
    Emitter<ConversationState> emit,
  ) {
    if (_currentMessages.isEmpty ||
        _currentSessionId == null ||
        _currentChildId == null) {
      return;
    }

    // Only apply alignment to the assistant message explicitly correlated to
    // this source message. If the assistant turn has not been finalized/mapped
    // yet, skip this update to avoid mutating a previous turn.
    final assistantIndex = _assistantIndexBySourceId[event.sourceMessageId];
    if (assistantIndex == null ||
        assistantIndex < 0 ||
        assistantIndex >= _currentMessages.length) {
      return;
    }

    final existing = _currentMessages[assistantIndex];
    if (existing.role != MessageRole.assistant) return;

    final oldMetadata = existing.metadata;
    final existingAlignment = oldMetadata?.alignment;
    if (existingAlignment == event.alignment) {
      // Avoid re-emitting identical state for duplicate alignment payloads.
      return;
    }
    final metadata = MessageMetadata(
      skillAttemptId: oldMetadata?.skillAttemptId,
      energyLevel: oldMetadata?.energyLevel,
      mode: oldMetadata?.mode,
      shouldAssess: oldMetadata?.shouldAssess,
      activeSkills: oldMetadata?.activeSkills,
      safetyFlags: oldMetadata?.safetyFlags,
      alignment: event.alignment,
    );
    _currentMessages[assistantIndex] = existing.copyWith(metadata: metadata);

    emit(ConversationState.messageSuccess(
      sessionId: _currentSessionId!,
      childId: _currentChildId!,
      messages: [..._currentMessages],
      lastResponse: _lastAgentResponse,
      sourceMessageId: event.sourceMessageId,
    ));
  }

  ConversationMode? _parseConversationMode(String? mode) {
    if (mode == null || mode.isEmpty) return null;
    switch (mode) {
      case 'free_conversation':
      case 'freeConversation':
        return ConversationMode.freeConversation;
      case 'prepared_module':
      case 'preparedModule':
        return ConversationMode.preparedModule;
      case 'assessment':
        return ConversationMode.assessment;
      case 'safety_redirect':
      case 'safetyRedirect':
        return ConversationMode.safetyRedirect;
      case 'academic_focused':
      case 'academicFocused':
        return ConversationMode.academicFocused;
      default:
        return ConversationMode.freeConversation;
    }
  }

  SkillAttempt? _buildSkillAttempt(Map<String, dynamic>? raw) {
    if (raw == null) return null;
    final skillId = raw['skill_id'] as String?;
    final skillName = raw['skill_name'] as String?;
    if (skillId == null || skillName == null) return null;
    return SkillAttempt(
      skillId: skillId,
      skillName: skillName,
      context: (raw['context'] as String?) ?? '',
      confidence: (raw['confidence'] as num?)?.toDouble() ?? 0.0,
    );
  }

  SafetyFlags? _parseSafetyFlags(Map<String, dynamic>? raw) {
    if (raw == null) return null;
    return SafetyFlags(
      containsPii: (raw['contains_pii'] as bool?) ?? false,
      requiresParentNotification:
          (raw['requires_parent_notification'] as bool?) ?? false,
      inappropriateContent: (raw['inappropriate_content'] as bool?) ?? false,
      redirectNeeded: (raw['redirect_needed'] as bool?) ?? false,
      severity: (raw['severity'] as String?) ?? 'none',
    );
  }

  @override
  Future<void> close() {
    _streamSubscription?.cancel();
    return super.close();
  }
}
