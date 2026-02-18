import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/learning_track.dart';
import '../../domain/repositories/track_repository.dart';
import '../datasources/track_remote_data_source.dart';

class TrackRepositoryImpl implements TrackRepository {
  final TrackRemoteDataSource remoteDataSource;

  TrackRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<LearningTrack>>> getTracks({
    String? subject,
    int? age,
    String? board,
  }) async {
    try {
      final models = await remoteDataSource.getTracks(
        subject: subject,
        age: age,
        board: board,
      );
      return Right(models.map((m) => m.toDomain()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, LearningTrack>> getTrack(String trackId) async {
    try {
      final model = await remoteDataSource.getTrack(trackId);
      return Right(model.toDomain());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
