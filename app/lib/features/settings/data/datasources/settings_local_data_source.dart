import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/error/exceptions.dart';
import '../models/parent_profile_model.dart';
import '../models/privacy_settings_model.dart';
import '../models/faq_item_model.dart';

abstract class SettingsLocalDataSource {
  /// Cache parent profile
  Future<void> cacheParentProfile(ParentProfileModel profile);

  /// Get cached parent profile
  Future<ParentProfileModel> getCachedParentProfile();

  /// Cache privacy settings
  Future<void> cachePrivacySettings(PrivacySettingsModel settings);

  /// Get cached privacy settings
  Future<PrivacySettingsModel> getCachedPrivacySettings();

  /// Cache FAQ items
  Future<void> cacheFaqItems(List<FaqItemModel> items);

  /// Get cached FAQ items
  Future<List<FaqItemModel>> getCachedFaqItems();

  /// Clear all cached settings data
  Future<void> clearCache();

  /// Get last parent profile update timestamp
  Future<DateTime?> getLastParentProfileUpdate();

  /// Get last privacy settings update timestamp
  Future<DateTime?> getLastPrivacySettingsUpdate();

  /// Get last FAQ items update timestamp
  Future<DateTime?> getLastFaqItemsUpdate();
}

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  final SharedPreferences sharedPreferences;

  static const String _parentProfileKey = 'parent_profile';
  static const String _privacySettingsKey = 'privacy_settings';
  static const String _faqItemsKey = 'faq_items';
  static const String _parentProfileUpdateKey = 'parent_profile_update';
  static const String _privacySettingsUpdateKey = 'privacy_settings_update';
  static const String _faqItemsUpdateKey = 'faq_items_update';

  SettingsLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<void> cacheParentProfile(ParentProfileModel profile) async {
    try {
      final jsonString = jsonEncode(profile.toJson());
      await sharedPreferences.setString(_parentProfileKey, jsonString);
      await _setLastParentProfileUpdate(DateTime.now());
    } catch (e) {
      throw CacheException('Failed to cache parent profile: $e');
    }
  }

  @override
  Future<ParentProfileModel> getCachedParentProfile() async {
    try {
      final jsonString = sharedPreferences.getString(_parentProfileKey);

      if (jsonString == null) {
        throw const CacheException('No cached parent profile found');
      }

      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return ParentProfileModel.fromJson(json);
    } catch (e) {
      if (e is CacheException) rethrow;
      throw CacheException('Failed to get cached parent profile: $e');
    }
  }

  @override
  Future<void> cachePrivacySettings(PrivacySettingsModel settings) async {
    try {
      final jsonString = jsonEncode(settings.toJson());
      await sharedPreferences.setString(_privacySettingsKey, jsonString);
      await _setLastPrivacySettingsUpdate(DateTime.now());
    } catch (e) {
      throw CacheException('Failed to cache privacy settings: $e');
    }
  }

  @override
  Future<PrivacySettingsModel> getCachedPrivacySettings() async {
    try {
      final jsonString = sharedPreferences.getString(_privacySettingsKey);

      if (jsonString == null) {
        throw const CacheException('No cached privacy settings found');
      }

      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return PrivacySettingsModel.fromJson(json);
    } catch (e) {
      if (e is CacheException) rethrow;
      throw CacheException('Failed to get cached privacy settings: $e');
    }
  }

  @override
  Future<void> cacheFaqItems(List<FaqItemModel> items) async {
    try {
      final jsonList = items.map((item) => item.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      await sharedPreferences.setString(_faqItemsKey, jsonString);
      await _setLastFaqItemsUpdate(DateTime.now());
    } catch (e) {
      throw CacheException('Failed to cache FAQ items: $e');
    }
  }

  @override
  Future<List<FaqItemModel>> getCachedFaqItems() async {
    try {
      final jsonString = sharedPreferences.getString(_faqItemsKey);

      if (jsonString == null) {
        throw const CacheException('No cached FAQ items found');
      }

      final jsonList = jsonDecode(jsonString) as List<dynamic>;
      return jsonList
          .map((json) => FaqItemModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      if (e is CacheException) rethrow;
      throw CacheException('Failed to get cached FAQ items: $e');
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      await sharedPreferences.remove(_parentProfileKey);
      await sharedPreferences.remove(_privacySettingsKey);
      await sharedPreferences.remove(_faqItemsKey);
      await sharedPreferences.remove(_parentProfileUpdateKey);
      await sharedPreferences.remove(_privacySettingsUpdateKey);
      await sharedPreferences.remove(_faqItemsUpdateKey);
    } catch (e) {
      throw CacheException('Failed to clear cache: $e');
    }
  }

  @override
  Future<DateTime?> getLastParentProfileUpdate() async {
    try {
      final timestamp = sharedPreferences.getString(_parentProfileUpdateKey);
      if (timestamp == null) {
        return null;
      }
      return DateTime.parse(timestamp);
    } catch (e) {
      return null; // Silently fail, not critical
    }
  }

  @override
  Future<DateTime?> getLastPrivacySettingsUpdate() async {
    try {
      final timestamp = sharedPreferences.getString(_privacySettingsUpdateKey);
      if (timestamp == null) {
        return null;
      }
      return DateTime.parse(timestamp);
    } catch (e) {
      return null; // Silently fail, not critical
    }
  }

  @override
  Future<DateTime?> getLastFaqItemsUpdate() async {
    try {
      final timestamp = sharedPreferences.getString(_faqItemsUpdateKey);
      if (timestamp == null) {
        return null;
      }
      return DateTime.parse(timestamp);
    } catch (e) {
      return null; // Silently fail, not critical
    }
  }

  /// Set last parent profile update timestamp
  Future<void> _setLastParentProfileUpdate(DateTime timestamp) async {
    try {
      await sharedPreferences.setString(
        _parentProfileUpdateKey,
        timestamp.toIso8601String(),
      );
    } catch (e) {
      // Silently fail, not critical
    }
  }

  /// Set last privacy settings update timestamp
  Future<void> _setLastPrivacySettingsUpdate(DateTime timestamp) async {
    try {
      await sharedPreferences.setString(
        _privacySettingsUpdateKey,
        timestamp.toIso8601String(),
      );
    } catch (e) {
      // Silently fail, not critical
    }
  }

  /// Set last FAQ items update timestamp
  Future<void> _setLastFaqItemsUpdate(DateTime timestamp) async {
    try {
      await sharedPreferences.setString(
        _faqItemsUpdateKey,
        timestamp.toIso8601String(),
      );
    } catch (e) {
      // Silently fail, not critical
    }
  }
}
