import '../../../../core/api/api_client.dart';
import '../../../../core/error/exceptions.dart';
import '../models/cognitive_skills_overview_model.dart';
import '../models/skill_detail_model.dart';
import '../models/misconception_model.dart';
import '../models/track_assignment_model.dart';

abstract class AnalyticsRemoteDataSource {
  /// Get cognitive skills overview with radar chart data
  Future<CognitiveSkillsOverviewModel> getCognitiveSkillsOverview(
      String childId);

  /// Get detailed view of a specific skill
  Future<SkillDetailModel> getSkillDetail(String childId, String skillId);

  /// Get list of misconceptions with optional filters
  Future<List<MisconceptionModel>> getMisconceptions(
    String childId, {
    String? status,
    String? trackId,
    int limit = 50,
  });

  /// Get detailed view of a specific misconception
  Future<MisconceptionModel> getMisconceptionDetail(
    String childId,
    String misconceptionId,
  );

  /// Mark a misconception as reviewed by parent
  Future<MisconceptionModel> markMisconceptionReviewed(
    String childId,
    String misconceptionId,
    String? parentNotes,
  );

  /// Get latest session for continuity check
  Future<Map<String, dynamic>> getLatestSession(
    String childId, {
    String? characterId,
  });

  /// List all track assignments for a child
  Future<List<TrackAssignmentModel>> listTrackAssignments(String childId);

  /// Get detailed view of a specific track assignment
  Future<TrackAssignmentModel> getTrackAssignmentDetail(
    String childId,
    String assignmentId,
  );
}

class AnalyticsRemoteDataSourceImpl implements AnalyticsRemoteDataSource {
  final ApiClient apiClient;

  AnalyticsRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<CognitiveSkillsOverviewModel> getCognitiveSkillsOverview(
    String childId,
  ) async {
    final response = await apiClient.get(
      '/api/v1/children/$childId/cognitive-skills/overview',
    );
    return CognitiveSkillsOverviewModel.fromJson(response.data);
  }

  @override
  Future<SkillDetailModel> getSkillDetail(
    String childId,
    String skillId,
  ) async {
    final response = await apiClient.get(
      '/api/v1/children/$childId/cognitive-skills/$skillId/detail',
    );
    return SkillDetailModel.fromJson(response.data);
  }

  @override
  Future<List<MisconceptionModel>> getMisconceptions(
    String childId, {
    String? status,
    String? trackId,
    int limit = 50,
  }) async {
    final queryParams = <String, dynamic>{
      'limit': limit,
    };

    if (status != null) {
      queryParams['status'] = status;
    }

    if (trackId != null) {
      queryParams['track_id'] = trackId;
    }

    final response = await apiClient.get(
      '/api/v1/children/$childId/misconceptions',
      queryParameters: queryParams,
    );

    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const ServerException('Invalid response format for misconceptions');
    }
    final misconceptions = data['misconceptions'];
    if (misconceptions is! List<dynamic>) {
      throw const ServerException(
          'Invalid response format: missing or invalid "misconceptions"');
    }
    return misconceptions
        .map((json) => MisconceptionModel.fromJson(json))
        .toList();
  }

  @override
  Future<MisconceptionModel> getMisconceptionDetail(
    String childId,
    String misconceptionId,
  ) async {
    final response = await apiClient.get(
      '/api/v1/children/$childId/misconceptions/$misconceptionId',
    );
    return MisconceptionModel.fromJson(response.data);
  }

  @override
  Future<MisconceptionModel> markMisconceptionReviewed(
    String childId,
    String misconceptionId,
    String? parentNotes,
  ) async {
    final response = await apiClient.patch(
      '/api/v1/children/$childId/misconceptions/$misconceptionId',
      data: parentNotes != null ? {'parent_notes': parentNotes} : null,
    );
    return MisconceptionModel.fromJson(response.data);
  }

  @override
  Future<Map<String, dynamic>> getLatestSession(
    String childId, {
    String? characterId,
  }) async {
    final queryParams = <String, dynamic>{};

    if (characterId != null) {
      queryParams['character_id'] = characterId;
    }

    final response = await apiClient.get(
      '/api/v1/children/$childId/latest-session',
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );

    return response.data;
  }

  @override
  Future<List<TrackAssignmentModel>> listTrackAssignments(String childId) async {
    final response = await apiClient.get('/api/v1/children/$childId/tracks');
    final data = response.data;
    if (data is! List<dynamic>) {
      throw const ServerException('Invalid response format for track assignments');
    }
    return data
        .whereType<Map<String, dynamic>>()
        .map((json) => TrackAssignmentModel.fromJson(json))
        .toList();
  }

  @override
  Future<TrackAssignmentModel> getTrackAssignmentDetail(
    String childId,
    String assignmentId,
  ) async {
    final response = await apiClient.get(
      '/api/v1/children/$childId/tracks/$assignmentId',
    );
    return TrackAssignmentModel.fromJson(response.data);
  }
}
