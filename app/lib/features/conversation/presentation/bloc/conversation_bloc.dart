import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/message.dart';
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
  List<Message> _currentMessages = [];
  StreamSubscription? _streamSubscription;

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
  }

  Future<void> _onCreateSession(
    CreateSessionEvent event,
    Emitter<ConversationState> emit,
  ) async {
    emit(const ConversationState.creatingSession());

    final result = await createSession(event.childId);

    result.fold(
      (failure) => emit(ConversationState.error(
        message: failure.message,
      )),
      (sessionId) {
        _currentSessionId = sessionId;
        _currentChildId = event.childId;
        _currentMessages = [];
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

    // Start streaming response
    final messageStream = sendMessage(SendMessageParams(
      sessionId: _currentSessionId!,
      childId: _currentChildId!,
      message: event.message,
    ));

    String streamingText = '';
    double? lastEnergyLevel;

    _streamSubscription = messageStream.listen(
      (either) {
        either.fold(
          (failure) {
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
            // Update streaming text
            streamingText = agentResponse.responseText;
            lastEnergyLevel = agentResponse.energyLevel.toDouble();

            if (!emit.isDone) {
              emit(ConversationState.streaming(
                sessionId: _currentSessionId!,
                childId: _currentChildId!,
                messages: _currentMessages,
                streamingText: streamingText,
                energyLevel: lastEnergyLevel,
              ));
            }
          },
        );
      },
      onDone: () {
        // Streaming complete - add assistant message to history
        if (streamingText.isNotEmpty && !emit.isDone) {
          final assistantMessage = Message(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            sessionId: _currentSessionId!,
            role: MessageRole.assistant,
            content: streamingText,
            timestamp: DateTime.now(),
            metadata: MessageMetadata(
              energyLevel: lastEnergyLevel?.toInt(),
              activeSkills: [],
            ),
          );
          _currentMessages = [..._currentMessages, assistantMessage];

          emit(ConversationState.messageSuccess(
            sessionId: _currentSessionId!,
            childId: _currentChildId!,
            messages: _currentMessages,
            lastResponse: null,
          ));
        }
      },
      onError: (error) {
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
  }

  Future<void> _onLoadHistory(
    LoadHistoryEvent event,
    Emitter<ConversationState> emit,
  ) async {
    if (_currentSessionId == null || _currentChildId == null) {
      emit(const ConversationState.error(
        message: 'No active session to load history for.',
      ));
      return;
    }

    emit(ConversationState.loadingHistory(
      sessionId: _currentSessionId!,
      childId: _currentChildId!,
    ));

    final result = await loadHistory(LoadHistoryParams(
      sessionId: _currentSessionId!,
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
    _currentSessionId = event.sessionId;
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

  @override
  Future<void> close() {
    _streamSubscription?.cancel();
    return super.close();
  }
}
