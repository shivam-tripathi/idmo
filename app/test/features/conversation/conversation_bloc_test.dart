import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:dartz/dartz.dart';
import 'package:app/core/error/failures.dart';
import 'package:app/features/conversation/domain/usecases/create_session.dart';
import 'package:app/features/conversation/domain/usecases/send_message.dart';
import 'package:app/features/conversation/domain/usecases/load_history.dart';
import 'package:app/features/conversation/presentation/bloc/conversation_bloc.dart';
import 'package:app/features/conversation/presentation/bloc/conversation_event.dart';
import 'package:app/features/conversation/presentation/bloc/conversation_state.dart';

import 'conversation_bloc_test.mocks.dart';

// Generate mocks
@GenerateMocks([
  CreateSessionUseCase,
  SendMessageUseCase,
  LoadHistoryUseCase,
])
void main() {
  late ConversationBloc bloc;
  late MockCreateSessionUseCase mockCreateSession;
  late MockSendMessageUseCase mockSendMessage;
  late MockLoadHistoryUseCase mockLoadHistory;

  setUp(() {
    mockCreateSession = MockCreateSessionUseCase();
    mockSendMessage = MockSendMessageUseCase();
    mockLoadHistory = MockLoadHistoryUseCase();
    bloc = ConversationBloc(
      createSession: mockCreateSession,
      sendMessage: mockSendMessage,
      loadHistory: mockLoadHistory,
    );
  });

  tearDown(() {
    bloc.close();
  });

  group('ConversationBloc', () {
    const tChildId = 'test_child_123';
    const tCharacterId = 'sparky_001';
    const tSessionId = 'session_123';

    group('CreateSessionEvent', () {
      blocTest<ConversationBloc, ConversationState>(
        'emits [loading, sessionReady] when session creation succeeds',
        build: () {
          when(mockCreateSession(any)).thenAnswer(
            (_) async => const Right('session_123'),
          );
          return bloc;
        },
        act: (bloc) => bloc.add(const ConversationEvent.createSession(
          childId: tChildId,
          characterId: tCharacterId,
        )),
        expect: () => [
          const ConversationState.creatingSession(),
          const ConversationState.sessionReady(
            sessionId: tSessionId,
            childId: tChildId,
          ),
        ],
        verify: (_) {
          verify(mockCreateSession(CreateSessionParams(
            childId: tChildId,
            characterId: tCharacterId,
          ))).called(1);
        },
      );

      blocTest<ConversationBloc, ConversationState>(
        'emits [loading, error] when session creation fails',
        build: () {
          when(mockCreateSession(any)).thenAnswer(
            (_) async => const Left(ServerFailure('Server error')),
          );
          return bloc;
        },
        act: (bloc) => bloc.add(const ConversationEvent.createSession(
          childId: tChildId,
          characterId: tCharacterId,
        )),
        expect: () => [
          const ConversationState.creatingSession(),
          ConversationState.error(
            message: 'Server error',
            childId: tChildId,
          ),
        ],
      );

      blocTest<ConversationBloc, ConversationState>(
        'handles null characterId correctly',
        build: () {
          when(mockCreateSession(any)).thenAnswer(
            (_) async => const Right(tSessionId),
          );
          return bloc;
        },
        act: (bloc) => bloc.add(const ConversationEvent.createSession(
          childId: tChildId,
          characterId: null,
        )),
        expect: () => [
          const ConversationState.creatingSession(),
          const ConversationState.sessionReady(
            sessionId: tSessionId,
            childId: tChildId,
          ),
        ],
        verify: (_) {
          verify(mockCreateSession(CreateSessionParams(
            childId: tChildId,
            characterId: null,
          ))).called(1);
        },
      );
    });

    group('ResumeSessionEvent', () {
      blocTest<ConversationBloc, ConversationState>(
        'updates session ID and emits loadingHistory state',
        build: () => bloc,
        act: (bloc) => bloc.add(const ConversationEvent.resumeSession(
          sessionId: tSessionId,
          childId: tChildId,
        )),
        expect: () => [
          const ConversationState.loadingHistory(
            sessionId: tSessionId,
            childId: tChildId,
          ),
        ],
      );
    });
  });
}
