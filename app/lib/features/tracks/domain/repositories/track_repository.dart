import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/learning_track.dart';

abstract class TrackRepository {
  /// Get all available tracks, optionally filtered by subject, age, or board
  Future<Either<Failure, List<LearningTrack>>> getTracks({
    String? subject,
    int? age,
    String? board,
  });

  /// Get a specific track by ID
  Future<Either<Failure, LearningTrack>> getTrack(String trackId);
}
