import 'package:dartz/dartz.dart';
import 'package:app/core/error/failures.dart';
import '../entities/character.dart';

abstract class CharacterRepository {
  /// Fetches all active characters
  ///
  /// Implements cache-first strategy:
  /// - Try cache first
  /// - If offline, return cache
  /// - If online and cache stale (>30 min), fetch remote
  /// - Filter to active characters only
  Future<Either<Failure, List<Character>>> getAllCharacters();

  /// Fetches a single character by ID
  ///
  /// Returns [Character] if found and active
  /// Returns [Failure] if not found or offline without cache
  Future<Either<Failure, Character>> getCharacterById(String characterId);

  /// Checks if the local cache is still valid (< 30 minutes old)
  Future<Either<Failure, bool>> isCacheValid();
}
