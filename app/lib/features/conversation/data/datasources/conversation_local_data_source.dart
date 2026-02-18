import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/error/exceptions.dart';
import '../models/message_model.dart';

abstract class ConversationLocalDataSource {
  /// Cache conversation messages
  Future<void> cacheMessages(String sessionId, List<MessageModel> messages);

  /// Get cached messages
  Future<List<MessageModel>> getCachedMessages(String sessionId);

  /// Cache last session ID for a child
  Future<void> cacheLastSession(String childId, String sessionId);

  /// Get last session ID for a child
  Future<String?> getLastSession(String childId);

  /// Cache last displayed assistant message index for a session
  Future<void> cacheLastDisplayedMessageIndex(String sessionId, int index);

  /// Get last displayed assistant message index for a session
  Future<int?> getLastDisplayedMessageIndex(String sessionId);

  /// Clear cache for session
  Future<void> clearSession(String sessionId);

  /// Clear all cached conversations
  Future<void> clearAll();
}

class ConversationLocalDataSourceImpl implements ConversationLocalDataSource {
  final SharedPreferences sharedPreferences;

  static const String _messagesPrefix = 'messages_';
  static const String _lastSessionPrefix = 'last_session_';
  static const String _lastDisplayedMessageIndexPrefix = 'last_displayed_message_index_';

  ConversationLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<void> cacheMessages(String sessionId, List<MessageModel> messages) async {
    try {
      final key = _messagesPrefix + sessionId;
      final jsonList = messages.map((m) => m.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      await sharedPreferences.setString(key, jsonString);
    } catch (e) {
      throw CacheException('Failed to cache messages: $e');
    }
  }

  @override
  Future<List<MessageModel>> getCachedMessages(String sessionId) async {
    try {
      final key = _messagesPrefix + sessionId;
      final jsonString = sharedPreferences.getString(key);

      if (jsonString == null) {
        throw CacheException('No cached messages for session: $sessionId');
      }

      final jsonList = jsonDecode(jsonString) as List;
      return jsonList
          .map((json) => MessageModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw CacheException('Failed to get cached messages: $e');
    }
  }

  @override
  Future<void> cacheLastSession(String childId, String sessionId) async {
    try {
      final key = _lastSessionPrefix + childId;
      await sharedPreferences.setString(key, sessionId);
    } catch (e) {
      throw CacheException('Failed to cache last session: $e');
    }
  }

  @override
  Future<String?> getLastSession(String childId) async {
    try {
      final key = _lastSessionPrefix + childId;
      return sharedPreferences.getString(key);
    } catch (e) {
      throw CacheException('Failed to get last session: $e');
    }
  }

  @override
  Future<void> cacheLastDisplayedMessageIndex(String sessionId, int index) async {
    try {
      final key = _lastDisplayedMessageIndexPrefix + sessionId;
      await sharedPreferences.setInt(key, index);
    } catch (e) {
      throw CacheException('Failed to cache last displayed message index: $e');
    }
  }

  @override
  Future<int?> getLastDisplayedMessageIndex(String sessionId) async {
    try {
      final key = _lastDisplayedMessageIndexPrefix + sessionId;
      return sharedPreferences.getInt(key);
    } catch (e) {
      throw CacheException('Failed to get last displayed message index: $e');
    }
  }

  @override
  Future<void> clearSession(String sessionId) async {
    try {
      final key = _messagesPrefix + sessionId;
      final indexKey = _lastDisplayedMessageIndexPrefix + sessionId;
      await sharedPreferences.remove(key);
      await sharedPreferences.remove(indexKey);
    } catch (e) {
      throw CacheException('Failed to clear session: $e');
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      final keys = sharedPreferences.getKeys();
      final conversationKeys = keys.where(
        (key) =>
            key.startsWith(_messagesPrefix) ||
            key.startsWith(_lastSessionPrefix) ||
            key.startsWith(_lastDisplayedMessageIndexPrefix),
      );

      for (final key in conversationKeys) {
        await sharedPreferences.remove(key);
      }
    } catch (e) {
      throw CacheException('Failed to clear all: $e');
    }
  }
}
