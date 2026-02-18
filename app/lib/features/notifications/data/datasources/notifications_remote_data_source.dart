import '../../../../core/api/api_client.dart';
import '../../../../core/error/exceptions.dart';
import '../models/notification_model.dart';
import '../models/notification_preferences_model.dart';

abstract class NotificationsRemoteDataSource {
  /// Get notification preferences for a parent
  Future<NotificationPreferencesModel> getPreferences(String parentId);

  /// Update notification preferences for a parent
  Future<NotificationPreferencesModel> updatePreferences(
    String parentId,
    NotificationPreferencesModel preferences,
  );

  /// Get notifications for a parent
  /// [parentId] The parent's ID
  /// [limit] Maximum number of notifications to fetch (default: 50)
  /// [unreadOnly] If true, only fetch unread notifications (default: false)
  Future<List<NotificationModel>> getNotifications(
    String parentId, {
    String? childId,
    int limit = 50,
    bool unreadOnly = false,
  });

  /// Mark a notification as read
  Future<void> markNotificationRead(String parentId, String notificationId);
}

class NotificationsRemoteDataSourceImpl
    implements NotificationsRemoteDataSource {
  final ApiClient apiClient;

  NotificationsRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<NotificationPreferencesModel> getPreferences(String parentId) async {
    final response = await apiClient.get(
      '/api/v1/parents/$parentId/notification-preferences',
    );
    return NotificationPreferencesModel.fromJson(response.data);
  }

  @override
  Future<NotificationPreferencesModel> updatePreferences(
    String parentId,
    NotificationPreferencesModel preferences,
  ) async {
    final response = await apiClient.put(
      '/api/v1/parents/$parentId/notification-preferences',
      data: {
        'parent_id': parentId,
        'daily_summary': preferences.dailySummary,
        'weekly_digest': preferences.weeklyDigest,
        'milestone_alerts': preferences.milestoneAlerts,
        'misconception_alerts': preferences.misconceptionAlerts,
        'email_enabled': preferences.emailEnabled,
        'push_enabled': preferences.pushEnabled,
        'quiet_hours_start': preferences.quietHoursStart,
        'quiet_hours_end': preferences.quietHoursEnd,
      },
    );
    return NotificationPreferencesModel.fromJson(response.data);
  }

  @override
  Future<List<NotificationModel>> getNotifications(
    String parentId, {
    String? childId,
    int limit = 50,
    bool unreadOnly = false,
  }) async {
    final queryParams = <String, dynamic>{
      'limit': limit,
      if (childId != null) 'child_id': childId,
      if (unreadOnly) 'unread_only': true,
    };

    final response = await apiClient.get(
      '/api/v1/parents/$parentId/notifications',
      queryParameters: queryParams,
    );

    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const ServerException('Invalid response format for notifications');
    }
    final notifications = data['notifications'];
    if (notifications is! List<dynamic>) {
      throw const ServerException(
          'Invalid response format: missing or invalid "notifications"');
    }
    return notifications
        .map((json) => NotificationModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> markNotificationRead(
      String parentId, String notificationId) async {
    await apiClient.patch(
      '/api/v1/parents/$parentId/notifications/$notificationId/read',
    );
  }
}
