import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/weekly_report.dart';
import '../../domain/repositories/reports_repository.dart';
import '../datasources/reports_remote_data_source.dart';

class ReportsRepositoryImpl implements ReportsRepository {
  final ReportsRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  ReportsRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, WeeklyReport>> getWeeklyReport(
    String childId,
    String week,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final reportModel = await remoteDataSource.getWeeklyReport(
          childId,
          week,
        );
        return Right(reportModel.toDomain());
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> listWeeklyReports(
    String childId, {
    int limit = 12,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final reports = await remoteDataSource.listWeeklyReports(
          childId,
          limit: limit,
        );
        return Right(reports);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> exportWeeklyReport(
    String childId,
    String week,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.exportWeeklyReport(
          childId,
          week,
        );
        return Right(result);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }
}
