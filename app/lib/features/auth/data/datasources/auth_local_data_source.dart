import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_token_model.dart';

abstract class AuthLocalDataSource {
  Future<void> cacheAuthToken(AuthTokenModel tokenToCache);
  Future<AuthTokenModel?> getLastAuthToken();
  Future<void> clearAuthToken();
  
  Future<void> cacheSelectedChildId(String childId);
  Future<String?> getSelectedChildId();
  Future<void> clearSelectedChildId();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SharedPreferences sharedPreferences;

  static const cachedAuthToken = 'CACHED_AUTH_TOKEN';
  static const cachedSelectedChildId = 'CACHED_SELECTED_CHILD_ID';

  AuthLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<void> cacheAuthToken(AuthTokenModel tokenToCache) {
    return sharedPreferences.setString(
      cachedAuthToken,
      json.encode(tokenToCache.toJson()),
    );
  }

  @override
  Future<AuthTokenModel?> getLastAuthToken() {
    final jsonString = sharedPreferences.getString(cachedAuthToken);
    if (jsonString != null) {
      return Future.value(AuthTokenModel.fromJson(json.decode(jsonString)));
    } else {
      return Future.value(null);
    }
  }

  @override
  Future<void> clearAuthToken() {
    return sharedPreferences.remove(cachedAuthToken);
  }

  @override
  Future<void> cacheSelectedChildId(String childId) {
    return sharedPreferences.setString(cachedSelectedChildId, childId);
  }

  @override
  Future<String?> getSelectedChildId() {
    return Future.value(sharedPreferences.getString(cachedSelectedChildId));
  }

  @override
  Future<void> clearSelectedChildId() {
    return sharedPreferences.remove(cachedSelectedChildId);
  }
}
