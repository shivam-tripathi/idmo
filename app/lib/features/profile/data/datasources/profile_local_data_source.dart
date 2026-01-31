import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/error/exceptions.dart';
import '../models/child_profile_model.dart';

abstract class ProfileLocalDataSource {
  /// Cache profile
  Future<void> cacheProfile(ChildProfileModel profile);

  /// Get cached profile
  Future<ChildProfileModel> getCachedProfile(String childId);

  /// Clear cached profile
  Future<void> clearProfile(String childId);

  /// Cache interests
  Future<void> cacheInterests(String childId, List<InterestModel> interests);

  /// Get last profile update timestamp
  Future<DateTime?> getLastProfileUpdate(String childId);

  /// Set last profile update timestamp
  Future<void> setLastProfileUpdate(String childId, DateTime timestamp);
}

class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  final SharedPreferences sharedPreferences;

  static const String _profilePrefix = 'profile_';
  static const String _interestsPrefix = 'interests_';
  static const String _updatePrefix = 'profile_update_';

  ProfileLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<void> cacheProfile(ChildProfileModel profile) async {
    try {
      final key = _profilePrefix + profile.id;
      final jsonString = jsonEncode(profile.toJson());
      await sharedPreferences.setString(key, jsonString);
      await setLastProfileUpdate(profile.id, DateTime.now());
    } catch (e) {
      throw CacheException('Failed to cache profile: $e');
    }
  }

  @override
  Future<ChildProfileModel> getCachedProfile(String childId) async {
    try {
      final key = _profilePrefix + childId;
      final jsonString = sharedPreferences.getString(key);

      if (jsonString == null) {
        throw CacheException('No cached profile for: $childId');
      }

      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return ChildProfileModel.fromJson(json);
    } catch (e) {
      throw CacheException('Failed to get cached profile: $e');
    }
  }

  @override
  Future<void> clearProfile(String childId) async {
    try {
      final profileKey = _profilePrefix + childId;
      final interestsKey = _interestsPrefix + childId;
      final updateKey = _updatePrefix + childId;

      await sharedPreferences.remove(profileKey);
      await sharedPreferences.remove(interestsKey);
      await sharedPreferences.remove(updateKey);
    } catch (e) {
      throw CacheException('Failed to clear profile: $e');
    }
  }

  @override
  Future<void> cacheInterests(
    String childId,
    List<InterestModel> interests,
  ) async {
    try {
      final key = _interestsPrefix + childId;
      final jsonList = interests.map((i) => i.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      await sharedPreferences.setString(key, jsonString);
    } catch (e) {
      throw CacheException('Failed to cache interests: $e');
    }
  }

  @override
  Future<DateTime?> getLastProfileUpdate(String childId) async {
    try {
      final key = _updatePrefix + childId;
      final timestamp = sharedPreferences.getString(key);

      if (timestamp == null) {
        return null;
      }

      return DateTime.parse(timestamp);
    } catch (e) {
      return null; // Silently fail, not critical
    }
  }

  @override
  Future<void> setLastProfileUpdate(String childId, DateTime timestamp) async {
    try {
      final key = _updatePrefix + childId;
      await sharedPreferences.setString(key, timestamp.toIso8601String());
    } catch (e) {
      // Silently fail, not critical
    }
  }
}
