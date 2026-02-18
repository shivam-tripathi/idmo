import '../../../../core/api/api_client.dart';
import '../../../../core/error/exceptions.dart';
import '../models/learning_track_model.dart';

abstract class TrackRemoteDataSource {
  /// GET /api/v1/tracks?subject={subject}&age={age}&board={board}
  Future<List<LearningTrackModel>> getTracks({
    String? subject,
    int? age,
    String? board,
  });

  /// GET /api/v1/tracks/{trackId}
  Future<LearningTrackModel> getTrack(String trackId);
}

class TrackRemoteDataSourceImpl implements TrackRemoteDataSource {
  final ApiClient apiClient;

  TrackRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<LearningTrackModel>> getTracks({
    String? subject,
    int? age,
    String? board,
  }) async {
    final queryParams = <String, dynamic>{};
    if (subject != null) queryParams['subject'] = subject;
    if (age != null) queryParams['age'] = age;
    if (board != null) queryParams['board'] = board;

    final response = await apiClient.get(
      '/api/v1/tracks',
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );

    final data = response.data;
    final tracksList = data is List
        ? data
        : (data is Map<String, dynamic> ? data['tracks'] : null);
    if (tracksList is! List) {
      throw const ServerException('Invalid tracks list format');
    }

    return tracksList
        .map((json) => LearningTrackModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<LearningTrackModel> getTrack(String trackId) async {
    final response = await apiClient.get('/api/v1/tracks/$trackId');

    final data = response.data;
    final trackData = data is Map<String, dynamic> ? (data['track'] ?? data) : null;
    if (trackData is! Map<String, dynamic>) {
      throw const ServerException('Invalid track data format');
    }

    return LearningTrackModel.fromJson(trackData);
  }
}
