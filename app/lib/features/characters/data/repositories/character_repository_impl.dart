import 'package:dartz/dartz.dart';
import 'package:app/core/error/failures.dart';
import 'package:app/core/error/exceptions.dart';
import 'package:app/core/logger/logger.dart';
import 'package:app/core/network/network_info.dart';
import '../../domain/entities/character.dart';
import '../../domain/repositories/character_repository.dart';
import '../datasources/character_local_data_source.dart';
import '../datasources/character_remote_data_source.dart';

class CharacterRepositoryImpl implements CharacterRepository {
  final CharacterRemoteDataSource remoteDataSource;
  final CharacterLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  // Cache TTL: 30 minutes
  static const Duration cacheTTL = Duration(minutes: 30);

  CharacterRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Character>>> getAllCharacters() async {
    if (await networkInfo.isConnected) {
      try {
        logger.i('CharacterRepositoryImpl: Fetching characters from remote');

        final remoteCharacters = await remoteDataSource.getAllCharacters();
        await localDataSource.cacheCharacters(remoteCharacters);

        final characters = remoteCharacters.map((model) => model.toDomain()).toList();

        logger.i('CharacterRepositoryImpl: Successfully fetched ${characters.length} characters');
        return Right(characters);
      } on ServerException catch (e) {
        logger.e('CharacterRepositoryImpl: Server error fetching characters', error: e);
        return Left(ServerFailure(e.message));
      } on NetworkException catch (e) {
        logger.e('CharacterRepositoryImpl: Network error fetching characters', error: e);
        return Left(NetworkFailure(e.message));
      }
    } else {
      try {
        logger.i('CharacterRepositoryImpl: Offline - fetching from cache');

        final cachedCharacters = await localDataSource.getCachedCharacters();
        final characters = cachedCharacters.map((model) => model.toDomain()).toList();

        if (characters.isEmpty) {
          logger.w('CharacterRepositoryImpl: No cached characters available');
          return Left(CacheFailure('No cached characters available'));
        }

        logger.i('CharacterRepositoryImpl: Retrieved ${characters.length} characters from cache');
        return Right(characters);
      } catch (e) {
        logger.e('CharacterRepositoryImpl: Error retrieving cached characters', error: e);
        return Left(CacheFailure('Error retrieving cached characters'));
      }
    }
  }

  @override
  Future<Either<Failure, Character>> getCharacterById(String characterId) async {
    if (await networkInfo.isConnected) {
      try {
        logger.i('CharacterRepositoryImpl: Fetching character $characterId from remote');

        final remoteCharacter = await remoteDataSource.getCharacterById(characterId);
        final character = remoteCharacter.toDomain();

        logger.i('CharacterRepositoryImpl: Successfully fetched character ${character.name}');
        return Right(character);
      } on ServerException catch (e) {
        logger.e('CharacterRepositoryImpl: Server error fetching character', error: e);
        return Left(ServerFailure(e.message));
      } on NetworkException catch (e) {
        logger.e('CharacterRepositoryImpl: Network error fetching character', error: e);
        return Left(NetworkFailure(e.message));
      }
    } else {
      try {
        logger.i('CharacterRepositoryImpl: Offline - fetching character from cache');

        final cachedCharacters = await localDataSource.getCachedCharacters();
        final character = cachedCharacters.firstWhere(
          (char) => char.id == characterId,
          orElse: () => throw Exception('Character not found in cache'),
        );

        logger.i('CharacterRepositoryImpl: Retrieved character from cache');
        return Right(character.toDomain());
      } catch (e) {
        logger.e('CharacterRepositoryImpl: Error retrieving cached character', error: e);
        return Left(CacheFailure('Character not found'));
      }
    }
  }

  @override
  Future<Either<Failure, bool>> isCacheValid() async {
    try {
      final lastUpdate = await localDataSource.getLastCharacterUpdate();

      if (lastUpdate == null) {
        logger.i('CharacterRepositoryImpl: No cache available');
        return const Right(false);
      }

      final now = DateTime.now();
      final isValid = now.difference(lastUpdate) < cacheTTL;

      logger.i('CharacterRepositoryImpl: Cache valid: $isValid');
      return Right(isValid);
    } catch (e) {
      logger.e('CharacterRepositoryImpl: Error checking cache validity', error: e);
      return Left(CacheFailure('Error checking cache validity'));
    }
  }
}
