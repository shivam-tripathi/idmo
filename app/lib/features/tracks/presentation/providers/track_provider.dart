import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/app_providers.dart';
import '../../data/datasources/track_remote_data_source.dart';
import '../../data/repositories/track_repository_impl.dart';
import '../../domain/entities/learning_track.dart';
import '../../domain/repositories/track_repository.dart';
import '../../domain/usecases/get_tracks.dart';

// Data Source Provider
final trackRemoteDataSourceProvider = Provider<TrackRemoteDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return TrackRemoteDataSourceImpl(apiClient: apiClient);
});

// Repository Provider
final trackRepositoryProvider = Provider<TrackRepository>((ref) {
  final remoteDataSource = ref.watch(trackRemoteDataSourceProvider);
  return TrackRepositoryImpl(remoteDataSource: remoteDataSource);
});

// Use Case Provider
final getTracksUseCaseProvider = Provider<GetTracks>((ref) {
  final repository = ref.watch(trackRepositoryProvider);
  return GetTracks(repository);
});

// Tracks Data Provider
final tracksProvider = FutureProvider.family<List<LearningTrack>, GetTracksParams>(
  (ref, params) async {
    final useCase = ref.watch(getTracksUseCaseProvider);
    final result = await useCase(params);
    return result.fold(
      (failure) => throw Exception(failure.message),
      (tracks) => tracks,
    );
  },
);

// All tracks provider (no filters)
final allTracksProvider = FutureProvider<List<LearningTrack>>((ref) async {
  return ref.watch(tracksProvider(const GetTracksParams()).future);
});
