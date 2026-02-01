import 'package:app/core/api/api_client.dart';
import 'package:app/core/api/api_constants.dart';
import 'package:app/core/utils/logger.dart';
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
      AppLogger.i('CharacterRemoteDataSource: Fetching all characters from API');

      final response = await apiClient.get(
        ApiConstants.characterLibrary,
      );

      if (response.data is List) {
        // Filter to only active characters
        final characters = (response.data as List)
            .map((json) => CharacterModel.fromJson(json as Map<String, dynamic>))
            .where((char) => char.isActive)
            .toList();

        AppLogger.i('CharacterRemoteDataSource: Successfully fetched ${characters.length} active characters');
        return characters;
      }

      AppLogger.w('CharacterRemoteDataSource: Unexpected response format: ${response.data.runtimeType}');
      return [];
    } catch (e, stackTrace) {
      AppLogger.e(
        'CharacterRemoteDataSource: Error fetching characters',
        e,
        stackTrace,
      );
      rethrow;
    }
  }

  @override
  Future<CharacterModel> getCharacterById(String characterId) async {
    try {
      AppLogger.i('CharacterRemoteDataSource: Fetching character $characterId');

      final response = await apiClient.get(
        '${ApiConstants.characterLibrary}/$characterId',
      );

      final character = CharacterModel.fromJson(response.data as Map<String, dynamic>);

      if (!character.isActive) {
        AppLogger.w('CharacterRemoteDataSource: Character $characterId is inactive');
      }

      AppLogger.i('CharacterRemoteDataSource: Successfully fetched character ${character.name}');
      return character;
    } catch (e, stackTrace) {
      AppLogger.e(
        'CharacterRemoteDataSource: Error fetching character $characterId',
        e,
        stackTrace,
      );
      rethrow;
    }
  }
}
