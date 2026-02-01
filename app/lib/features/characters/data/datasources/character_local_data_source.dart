import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app/core/utils/logger.dart';
import '../models/character_model.dart';

abstract class CharacterLocalDataSource {
  /// Caches a list of characters locally
  Future<void> cacheCharacters(List<CharacterModel> characters);

  /// Retrieves cached characters from local storage
  Future<List<CharacterModel>> getCachedCharacters();

  /// Gets the timestamp of last successful character fetch
  Future<DateTime?> getLastCharacterUpdate();

  /// Clears cached characters
  Future<void> clearCache();
}

class CharacterLocalDataSourceImpl implements CharacterLocalDataSource {
  static const String _charactersKey = 'CACHED_CHARACTERS';
  static const String _lastUpdateKey = 'LAST_CHARACTER_UPDATE';

  final SharedPreferences sharedPreferences;

  CharacterLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<void> cacheCharacters(List<CharacterModel> characters) async {
    try {
      AppLogger.i('CharacterLocalDataSource: Caching ${characters.length} characters');

      final jsonList = characters.map((char) => jsonEncode(char.toJson())).toList();
      await sharedPreferences.setStringList(_charactersKey, jsonList);

      // Store timestamp
      await sharedPreferences.setString(
        _lastUpdateKey,
        DateTime.now().toIso8601String(),
      );

      AppLogger.i('CharacterLocalDataSource: Successfully cached characters');
    } catch (e, stackTrace) {
      AppLogger.e(
        'CharacterLocalDataSource: Error caching characters',
        e,
        stackTrace,
      );
      rethrow;
    }
  }

  @override
  Future<List<CharacterModel>> getCachedCharacters() async {
    try {
      AppLogger.i('CharacterLocalDataSource: Retrieving cached characters');

      final jsonList = sharedPreferences.getStringList(_charactersKey);

      if (jsonList == null || jsonList.isEmpty) {
        AppLogger.w('CharacterLocalDataSource: No cached characters found');
        return [];
      }

      final characters = jsonList
          .map((json) => CharacterModel.fromJson(
                jsonDecode(json) as Map<String, dynamic>,
              ))
          .toList();

      AppLogger.i('CharacterLocalDataSource: Retrieved ${characters.length} cached characters');
      return characters;
    } catch (e, stackTrace) {
      AppLogger.e(
        'CharacterLocalDataSource: Error retrieving cached characters',
        e,
        stackTrace,
      );
      rethrow;
    }
  }

  @override
  Future<DateTime?> getLastCharacterUpdate() async {
    try {
      final timestamp = sharedPreferences.getString(_lastUpdateKey);
      if (timestamp == null) {
        return null;
      }
      return DateTime.parse(timestamp);
    } catch (e, stackTrace) {
      AppLogger.e(
        'CharacterLocalDataSource: Error getting last update timestamp',
        e,
        stackTrace,
      );
      return null;
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      AppLogger.i('CharacterLocalDataSource: Clearing cache');
      await sharedPreferences.remove(_charactersKey);
      await sharedPreferences.remove(_lastUpdateKey);
      AppLogger.i('CharacterLocalDataSource: Cache cleared');
    } catch (e, stackTrace) {
      AppLogger.e(
        'CharacterLocalDataSource: Error clearing cache',
        e,
        stackTrace,
      );
      rethrow;
    }
  }
}
