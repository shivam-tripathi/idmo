import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:dartz/dartz.dart';
import 'package:app/core/error/failures.dart';
import 'package:app/features/conversation/domain/repositories/conversation_repository.dart';
import 'package:app/features/conversation/domain/usecases/create_session.dart';

import 'create_session_usecase_test.mocks.dart';

@GenerateMocks([ConversationRepository])
void main() {
  late CreateSessionUseCase useCase;
  late MockConversationRepository mockRepository;

  setUp(() {
    mockRepository = MockConversationRepository();
    useCase = CreateSessionUseCase(mockRepository);
  });

  const tChildId = 'test_child_123';
  const tCharacterId = 'sparky_001';
  const tSessionId = 'session_456';

  group('CreateSessionUseCase', () {
    test('should return session ID when repository succeeds', () async {
      // Arrange
      when(mockRepository.createSession(tChildId, tCharacterId, null))
          .thenAnswer((_) async => const Right(tSessionId));

      // Act
      final result = await useCase(CreateSessionParams(
        childId: tChildId,
        characterId: tCharacterId,
      ));

      // Assert
      expect(result, const Right(tSessionId));
      verify(mockRepository.createSession(tChildId, tCharacterId, null));
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return failure when repository fails', () async {
      // Arrange
      const failure = ServerFailure('Server error');
      when(mockRepository.createSession(tChildId, tCharacterId, null))
          .thenAnswer((_) async => const Left(failure));

      // Act
      final result = await useCase(CreateSessionParams(
        childId: tChildId,
        characterId: tCharacterId,
      ));

      // Assert
      expect(result, const Left(failure));
      verify(mockRepository.createSession(tChildId, tCharacterId, null));
      verifyNoMoreInteractions(mockRepository);
    });

    test('should handle null characterId', () async {
      // Arrange
      when(mockRepository.createSession(tChildId, null, null))
          .thenAnswer((_) async => const Right(tSessionId));

      // Act
      final result = await useCase(CreateSessionParams(
        childId: tChildId,
        characterId: null,
      ));

      // Assert
      expect(result, const Right(tSessionId));
      verify(mockRepository.createSession(tChildId, null, null));
      verifyNoMoreInteractions(mockRepository);
    });

    test('should call repository with correct parameters', () async {
      // Arrange
      when(mockRepository.createSession(any, any, any))
          .thenAnswer((_) async => const Right(tSessionId));

      // Act
      await useCase(CreateSessionParams(
        childId: tChildId,
        characterId: tCharacterId,
      ));

      // Assert
      verify(mockRepository.createSession(tChildId, tCharacterId, null));
    });
  });
}
