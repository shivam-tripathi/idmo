import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/cognitive_skills_overview.dart';
import '../../domain/entities/skill_detail.dart';
import '../../domain/entities/misconception.dart';
import '../../domain/entities/track_assignment.dart';
import '../../domain/repositories/analytics_repository.dart';
import '../datasources/analytics_remote_data_source.dart';

class AnalyticsRepositoryImpl implements AnalyticsRepository {
  final AnalyticsRemoteDataSource remoteDataSource;

  AnalyticsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, CognitiveSkillsOverview>> getCognitiveSkillsOverview(
    String childId,
  ) async {
    try {
      final model = await remoteDataSource.getCognitiveSkillsOverview(childId);
      return Right(model.toDomain());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, SkillDetail>> getSkillDetail(
    String childId,
    String skillId,
  ) async {
    try {
      final model = await remoteDataSource.getSkillDetail(childId, skillId);
      return Right(model.toDomain());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Misconception>>> getMisconceptions(
    String childId, {
    String? status,
    String? trackId,
    int limit = 50,
  }) async {
    try {
      final models = await remoteDataSource.getMisconceptions(
        childId,
        status: status,
        trackId: trackId,
        limit: limit,
      );
      return Right(models.map((m) => m.toDomain()).toList());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Misconception>> getMisconceptionDetail(
    String childId,
    String misconceptionId,
  ) async {
    try {
      final model = await remoteDataSource.getMisconceptionDetail(
        childId,
        misconceptionId,
      );
      return Right(model.toDomain());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Misconception>> markMisconceptionReviewed(
    String childId,
    String misconceptionId,
    String? parentNotes,
  ) async {
    try {
      final model = await remoteDataSource.markMisconceptionReviewed(
        childId,
        misconceptionId,
        parentNotes,
      );
      return Right(model.toDomain());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getLatestSession(
    String childId, {
    String? characterId,
  }) async {
    try {
      final result = await remoteDataSource.getLatestSession(
        childId,
        characterId: characterId,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<TrackAssignment>>> listTrackAssignments(
    String childId,
  ) async {
    try {
      final models = await remoteDataSource.listTrackAssignments(childId);
      return Right(models.map((m) => m.toDomain()).toList());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, TrackAssignment>> getTrackAssignmentDetail(
    String childId,
    String assignmentId,
  ) async {
    try {
      final model =
          await remoteDataSource.getTrackAssignmentDetail(childId, assignmentId);
      return Right(model.toDomain());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
