import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/child_profile_model.dart';

abstract class ProfileRemoteDataSource {
  /// Get child profile by ID
  Future<ChildProfileModel> getProfile(String childId);

  /// Create new child profile
  Future<ChildProfileModel> createProfile(ChildProfileModel profile);

  /// Update existing profile
  Future<ChildProfileModel> updateProfile(String childId, ChildProfileModel profile);

  /// Delete profile
  Future<void> deleteProfile(String childId);

  /// Update interests
  Future<void> updateInterests(String childId, List<InterestModel> interests);

  /// Update skill ledger entry
  Future<void> updateSkillLedger(String childId, SkillLedgerEntryModel entry);

  /// Delete skill from ledger
  Future<void> deleteSkill(String childId, String skillId);
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final ApiClient apiClient;

  ProfileRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<ChildProfileModel> getProfile(String childId) async {
    try {
      final response = await apiClient.get(
        ApiConstants.profileById(childId),
      );

      if (response.statusCode == 200) {
        return ChildProfileModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw ServerException('Failed to get profile: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException('Failed to get profile: $e');
    }
  }

  @override
  Future<ChildProfileModel> createProfile(ChildProfileModel profile) async {
    try {
      final response = await apiClient.post(
        ApiConstants.profileBase,
        data: profile.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return ChildProfileModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw ServerException('Failed to create profile: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException('Failed to create profile: $e');
    }
  }

  @override
  Future<ChildProfileModel> updateProfile(
    String childId,
    ChildProfileModel profile,
  ) async {
    try {
      final response = await apiClient.put(
        ApiConstants.profileById(childId),
        data: profile.toJson(),
      );

      if (response.statusCode == 200) {
        return ChildProfileModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw ServerException('Failed to update profile: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException('Failed to update profile: $e');
    }
  }

  @override
  Future<void> deleteProfile(String childId) async {
    try {
      final response = await apiClient.delete(
        ApiConstants.profileById(childId),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ServerException('Failed to delete profile: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException('Failed to delete profile: $e');
    }
  }

  @override
  Future<void> updateInterests(
    String childId,
    List<InterestModel> interests,
  ) async {
    try {
      final response = await apiClient.put(
        ApiConstants.profileInterests(childId),
        data: {
          'interests': interests.map((i) => i.toJson()).toList(),
        },
      );

      if (response.statusCode != 200) {
        throw ServerException('Failed to update interests: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException('Failed to update interests: $e');
    }
  }

  @override
  Future<void> updateSkillLedger(
    String childId,
    SkillLedgerEntryModel entry,
  ) async {
    try {
      final response = await apiClient.post(
        ApiConstants.profileSkills(childId),
        data: entry.toJson(),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ServerException('Failed to update skill ledger: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException('Failed to update skill ledger: $e');
    }
  }

  @override
  Future<void> deleteSkill(String childId, String skillId) async {
    try {
      final response = await apiClient.delete(
        ApiConstants.profileSkillById(childId, skillId),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ServerException('Failed to delete skill: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException('Failed to delete skill: $e');
    }
  }
}
