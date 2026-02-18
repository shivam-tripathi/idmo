import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/notification.dart';
import '../entities/notification_preferences.dart';

abstract class NotificationsRepository {
  /// Get notification preferences for a parent
  Future<Either<Failure, NotificationPreferences>> getPreferences(
      String parentId);

  /// Update notification preferences for a parent
  Future<Either<Failure, NotificationPreferences>> updatePreferences(
    String parentId,
    NotificationPreferences preferences,
  );

  /// Get notifications for a parent
  /// [parentId] The parent's ID
  /// [limit] Maximum number of notifications to fetch (default: 50)
  /// [unreadOnly] If true, only fetch unread notifications (default: false)
  Future<Either<Failure, List<NotificationEntity>>> getNotifications(
    String parentId, {
    String? childId,
    int limit = 50,
    bool unreadOnly = false,
  });

  /// Mark a notification as read
  Future<Either<Failure, void>> markNotificationRead(
    String parentId,
    String notificationId,
  );
}
