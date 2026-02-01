import 'package:app/core/api/api_client.dart';
import 'package:app/core/api/api_constants.dart';
import 'package:app/core/logger/logger.dart';
import '../models/character_model.dart';

abstract class CharacterRemoteDataSource {
  /// Fetches all active characters from the backend
  /// Returns only characters with is_active=true
  Future<List<CharacterModel>> getAllCharacters();

  /// Fetches a single character by ID
  Future<CharacterModel> getCharacterById(String characterId);
}

class CharacterRemoteDataSourceImpl implements CharacterRemoteDataSource {
  final ApiClient apiClient;

  CharacterRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<CharacterModel>> getAllCharacters() async {
    try {
      logger.i('CharacterRemoteDataSource: Fetching all characters from API');

      final response = await apiClient.get(
        ApiConstants.characterLibrary,
      );

      if (response is List) {
        // Filter to only active characters
        final characters = (response as List)
            .map((json) => CharacterModel.fromJson(json as Map<String, dynamic>))
            .where((char) => char.isActive)
            .toList();

        logger.i('CharacterRemoteDataSource: Successfully fetched ${characters.length} active characters');
        return characters;
      }

      logger.w('CharacterRemoteDataSource: Unexpected response format');
      return [];
    } catch (e, stackTrace) {
      logger.e(
        'CharacterRemoteDataSource: Error fetching characters',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  @override
  Future<CharacterModel> getCharacterById(String characterId) async {
    try {
      logger.i('CharacterRemoteDataSource: Fetching character $characterId');

      final response = await apiClient.get(
        '${ApiConstants.characterLibrary}/$characterId',
      );

      final character = CharacterModel.fromJson(response as Map<String, dynamic>);

      if (!character.isActive) {
        logger.w('CharacterRemoteDataSource: Character $characterId is inactive');
      }

      logger.i('CharacterRemoteDataSource: Successfully fetched character ${character.name}');
      return character;
    } catch (e, stackTrace) {
      logger.e(
        'CharacterRemoteDataSource: Error fetching character $characterId',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}
