import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/error/exceptions.dart';
import '../models/skill_model.dart';

abstract class SkillLocalDataSource {
  Future<void> cacheSkillLibrary(List<MicroSkillModel> skills);
  Future<List<MicroSkillModel>> getCachedSkillLibrary();
  Future<void> cacheAttempt(String childId, SkillAttemptRecordModel attempt);
  Future<List<SkillAttemptRecordModel>> getCachedAttempts(String childId, String skillId);
}

class SkillLocalDataSourceImpl implements SkillLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String _skillLibraryKey = 'skill_library';
  static const String _attemptsPrefix = 'skill_attempts_';

  SkillLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<void> cacheSkillLibrary(List<MicroSkillModel> skills) async {
    try {
      final jsonList = skills.map((s) => s.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      await sharedPreferences.setString(_skillLibraryKey, jsonString);
    } catch (e) {
      throw CacheException('Failed to cache skill library: $e');
    }
  }

  @override
  Future<List<MicroSkillModel>> getCachedSkillLibrary() async {
    try {
      final jsonString = sharedPreferences.getString(_skillLibraryKey);
      if (jsonString == null) throw CacheException('No cached skill library');
      
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => MicroSkillModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      throw CacheException('Failed to get cached skill library: $e');
    }
  }

  @override
  Future<void> cacheAttempt(String childId, SkillAttemptRecordModel attempt) async {
    try {
      final key = _attemptsPrefix + childId + '_' + attempt.skillId;
      List<SkillAttemptRecordModel> attempts = [];
      try {
        attempts = await getCachedAttempts(childId, attempt.skillId);
      } catch (_) {}
      
      attempts.add(attempt);
      final jsonString = jsonEncode(attempts.map((a) => a.toJson()).toList());
      await sharedPreferences.setString(key, jsonString);
    } catch (e) {
      throw CacheException('Failed to cache attempt: $e');
    }
  }

  @override
  Future<List<SkillAttemptRecordModel>> getCachedAttempts(String childId, String skillId) async {
    try {
      final key = _attemptsPrefix + childId + '_' + skillId;
      final jsonString = sharedPreferences.getString(key);
      if (jsonString == null) return [];
      
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => SkillAttemptRecordModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      throw CacheException('Failed to get cached attempts: $e');
    }
  }
}
