import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/daily_summary.dart';
import '../../domain/entities/session_summary.dart';
import '../../domain/entities/highlight.dart';
import '../../domain/entities/conversation_message.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_remote_data_source.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource remoteDataSource;

  DashboardRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, DailySummary>> getDailySummary(
      String childId, DateTime date) async {
    try {
      final model = await remoteDataSource.getDailySummary(childId, date);
      return Right(model.toDomain());
    } on DioException catch (e) {
      return Left(_handleDioException(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, SessionSummary>> getSessionSummary(
      String childId, String sessionId) async {
    try {
      final model =
          await remoteDataSource.getSessionSummary(childId, sessionId);
      return Right(model.toDomain());
    } on DioException catch (e) {
      return Left(_handleDioException(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Highlight>>> getHighlights(
      String childId, int days) async {
    try {
      final models = await remoteDataSource.getHighlights(childId, days);
      return Right(models.map((m) => m.toDomain()).toList());
    } on DioException catch (e) {
      return Left(_handleDioException(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<SessionSummary>>> listSessions(
    String childId, {
    String? characterId,
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
  }) async {
    try {
      final models = await remoteDataSource.listSessions(
        childId,
        characterId: characterId,
        startDate: startDate,
        endDate: endDate,
        limit: limit,
      );
      return Right(models.map((m) => m.toDomain()).toList());
    } on DioException catch (e) {
      return Left(_handleDioException(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ConversationMessage>>> getConversationHistory({
    required String childId,
    required String sessionId,
    int limit = 100,
  }) async {
    try {
      final models = await remoteDataSource.getConversationHistory(
        childId,
        sessionId,
        limit: limit,
      );
      return Right(models.map((m) => m.toDomain()).toList());
    } on DioException catch (e) {
      return Left(_handleDioException(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  /// Handle DioException and convert to appropriate Failure
  Failure _handleDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkFailure('Connection timeout');

      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        if (statusCode == 401) {
          return const UnauthorizedFailure('Unauthorized access');
        } else if (statusCode == 404) {
          return const NotFoundFailure('Resource not found');
        } else if (statusCode != null && statusCode >= 500) {
          return ServerFailure('Server error: $statusCode');
        }
        return ServerFailure(
            e.response?.data['message']?.toString() ?? 'Unknown error');

      case DioExceptionType.cancel:
        return const ServerFailure('Request cancelled');

      case DioExceptionType.connectionError:
        return const NetworkFailure('No internet connection');

      case DioExceptionType.badCertificate:
        return const NetworkFailure('Certificate error');

      case DioExceptionType.unknown:
      default:
        return ServerFailure(e.message ?? 'Unknown error occurred');
    }
  }
}
