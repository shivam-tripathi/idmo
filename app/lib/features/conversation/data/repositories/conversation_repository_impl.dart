import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/agent_response.dart';
import '../../domain/entities/voice_turn_response.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/conversation_repository.dart';
import '../datasources/conversation_local_data_source.dart';
import '../datasources/conversation_remote_data_source.dart';
import '../models/message_model.dart';

class ConversationRepositoryImpl implements ConversationRepository {
  final ConversationRemoteDataSource remoteDataSource;
  final ConversationLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  ConversationRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, String>> createSession(
      String childId, String? characterId) async {
    if (await networkInfo.isConnected) {
      try {
        final sessionId =
            await remoteDataSource.createSession(childId, characterId);
        await localDataSource.cacheLastSession(childId, sessionId);
        return Right(sessionId);
      } on ServerException catch (e) {
        return Left(ConversationFailure(e.message));
      }
    } else {
      return const Left(ConversationFailure('No internet connection'));
    }
  }

  @override
  Stream<Either<Failure, AgentResponse>> sendMessage({
    required String sessionId,
    required String childId,
    required String message,
    required String messageId,
    String? characterId,
  }) async* {
    if (await networkInfo.isConnected) {
      try {
        // Use streaming API
        final responseStream = remoteDataSource.sendMessageStream(
          sessionId: sessionId,
          childId: childId,
          message: message,
          messageId: messageId,
          characterId: characterId,
        );

        await for (final responseModel in responseStream) {
          yield Right(responseModel.toDomain());
        }
      } on ServerException catch (e) {
        yield Left(StreamFailure(e.message));
      } catch (e) {
        yield Left(StreamFailure('Unexpected error: $e'));
      }
    } else {
      yield const Left(StreamFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, VoiceTurnResponse>> sendVoiceTurn({
    required String sessionId,
    required String childId,
    required String filePath,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final responseModel = await remoteDataSource.sendVoiceTurn(
          sessionId: sessionId,
          childId: childId,
          filePath: filePath,
        );
        return Right(responseModel.toDomain());
      } on ServerException catch (e) {
        return Left(ConversationFailure(e.message));
      }
    } else {
      return const Left(ConversationFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, AgentResponse>> sendMessageSync({
    required String sessionId,
    required String childId,
    required String content,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final responseModel = await remoteDataSource.sendMessageRest(
          sessionId: sessionId,
          childId: childId,
          message: content,
        );
        return Right(responseModel.toDomain());
      } on ServerException catch (e) {
        return Left(ConversationFailure(e.message));
      }
    } else {
      return const Left(ConversationFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<Message>>> getHistory({
    required String sessionId,
    int? limit,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final messageModels = await remoteDataSource.getHistory(
          sessionId: sessionId,
          limit: limit,
        );

        // Cache the messages
        await localDataSource.cacheMessages(sessionId, messageModels);

        return Right(messageModels.map((m) => m.toDomain()).toList());
      } on ServerException catch (e) {
        // Try to get from cache
        try {
          final cachedModels =
              await localDataSource.getCachedMessages(sessionId);
          return Right(cachedModels.map((m) => m.toDomain()).toList());
        } on CacheException {
          return Left(ConversationFailure(e.message));
        }
      }
    } else {
      // No network, try cache
      try {
        final cachedModels = await localDataSource.getCachedMessages(sessionId);
        return Right(cachedModels.map((m) => m.toDomain()).toList());
      } on CacheException catch (e) {
        return Left(ConversationFailure(e.message));
      }
    }
  }

  @override
  Future<Either<Failure, String?>> getLastSession(String childId) async {
    try {
      final sessionId = await localDataSource.getLastSession(childId);
      return Right(sessionId);
    } on CacheException catch (e) {
      return Left(ConversationFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteSession({
    required String sessionId,
    required String childId,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        await remoteDataSource.deleteSession(sessionId, childId);
      }
      await localDataSource.clearSession(sessionId);
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ConversationFailure(e.message));
    } on CacheException catch (e) {
      return Left(ConversationFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Conversation>> getConversation(
      String sessionId) async {
    try {
      final historyResult = await getHistory(sessionId: sessionId);
      return historyResult.fold(
        (failure) => Left(failure),
        (messages) {
          // Build conversation from messages
          final conversation = Conversation(
            id: sessionId,
            childId: messages.isNotEmpty ? messages.first.sessionId : '',
            messages: messages,
            state: ConversationState.active,
            createdAt:
                messages.isNotEmpty ? messages.first.timestamp : DateTime.now(),
            lastMessageAt:
                messages.isNotEmpty ? messages.last.timestamp : DateTime.now(),
            context: ConversationContext(
              activeSkills: [],
              currentTopic: null,
              currentModuleId: null,
              turnsSinceSkillInjection: 0,
              turnsSinceModule: 0,
              recentEnergyLevels: [],
            ),
          );
          return Right(conversation);
        },
      );
    } catch (e) {
      return Left(ConversationFailure('Failed to get conversation: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> clearHistory(String childId) async {
    try {
      await localDataSource.clearAll();
      return const Right(unit);
    } on CacheException catch (e) {
      return Left(ConversationFailure(e.message));
    }
  }
}
