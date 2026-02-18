import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/notification.dart';
import '../../domain/entities/notification_preferences.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/notifications_remote_data_source.dart';
import '../models/notification_preferences_model.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  final NotificationsRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  NotificationsRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, NotificationPreferences>> getPreferences(
      String parentId) async {
    if (await networkInfo.isConnected) {
      try {
        final model = await remoteDataSource.getPreferences(parentId);
        return Right(model.toDomain());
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
  Future<Either<Failure, NotificationPreferences>> updatePreferences(
    String parentId,
    NotificationPreferences preferences,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        // Convert domain entity to model for API call
        final preferencesModel = NotificationPreferencesModel(
          parentId: preferences.parentId,
          dailySummary: preferences.dailySummary,
          weeklyDigest: preferences.weeklyDigest,
          milestoneAlerts: preferences.milestoneAlerts,
          misconceptionAlerts: preferences.misconceptionAlerts,
          emailEnabled: preferences.emailEnabled,
          pushEnabled: preferences.pushEnabled,
          quietHoursStart: preferences.quietHoursStart,
          quietHoursEnd: preferences.quietHoursEnd,
        );

        final model = await remoteDataSource.updatePreferences(
          parentId,
          preferencesModel,
        );
        return Right(model.toDomain());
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
  Future<Either<Failure, List<NotificationEntity>>> getNotifications(
    String parentId, {
    String? childId,
    int limit = 50,
    bool unreadOnly = false,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final models = await remoteDataSource.getNotifications(
          parentId,
          childId: childId,
          limit: limit,
          unreadOnly: unreadOnly,
        );
        return Right(models.map((m) => m.toDomain()).toList());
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
  Future<Either<Failure, void>> markNotificationRead(
    String parentId,
    String notificationId,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.markNotificationRead(parentId, notificationId);
        return const Right(null);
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
