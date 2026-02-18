import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/app_providers.dart';
import '../../domain/entities/notification.dart';
import '../../domain/entities/notification_preferences.dart';
import '../../domain/usecases/get_notifications.dart';
import '../../domain/usecases/get_preferences.dart';
import '../../domain/usecases/update_preferences.dart';
import '../../domain/usecases/mark_notification_read.dart';

// Use Case Providers

final getNotificationsUseCaseProvider = Provider<GetNotifications>((ref) {
  final repository = ref.watch(notificationsRepositoryProvider);
  return GetNotifications(repository);
});

final getPreferencesUseCaseProvider = Provider<GetPreferences>((ref) {
  final repository = ref.watch(notificationsRepositoryProvider);
  return GetPreferences(repository);
});

final updatePreferencesUseCaseProvider = Provider<UpdatePreferences>((ref) {
  final repository = ref.watch(notificationsRepositoryProvider);
  return UpdatePreferences(repository);
});

final markNotificationReadUseCaseProvider = Provider<MarkNotificationRead>((ref) {
  final repository = ref.watch(notificationsRepositoryProvider);
  return MarkNotificationRead(repository);
});

// Data Providers

/// Parameters for notifications list
@immutable
class NotificationsParams {
  final String parentId;
  final String? childId;
  final bool unreadOnly;
  final int limit;

  const NotificationsParams({
    required this.parentId,
    this.childId,
    this.unreadOnly = false,
    this.limit = 50,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationsParams &&
          parentId == other.parentId &&
          childId == other.childId &&
          unreadOnly == other.unreadOnly &&
          limit == other.limit;

  @override
  int get hashCode =>
      parentId.hashCode ^
      (childId?.hashCode ?? 0) ^
      unreadOnly.hashCode ^
      limit.hashCode;
}

/// Provider for notifications list
final notificationsProvider = FutureProvider.family<List<NotificationEntity>, NotificationsParams>(
  (ref, params) async {
    final useCase = ref.watch(getNotificationsUseCaseProvider);
    final result = await useCase(
      GetNotificationsParams(
        parentId: params.parentId,
        childId: params.childId,
        unreadOnly: params.unreadOnly,
        limit: params.limit,
      ),
    );
    return result.fold(
      (failure) => throw Exception(failure.message),
      (notifications) => notifications,
    );
  },
);

/// Provider for unread notifications count
@immutable
class UnreadCountParams {
  final String parentId;
  final String? childId;

  const UnreadCountParams({
    required this.parentId,
    this.childId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UnreadCountParams &&
          parentId == other.parentId &&
          childId == other.childId;

  @override
  int get hashCode => parentId.hashCode ^ (childId?.hashCode ?? 0);
}

final unreadCountProvider = FutureProvider.family<int, UnreadCountParams>(
  (ref, params) async {
    final useCase = ref.watch(getNotificationsUseCaseProvider);
    final result = await useCase(
      GetNotificationsParams(
        parentId: params.parentId,
        childId: params.childId,
        unreadOnly: true,
        limit: 100,
      ),
    );
    return result.fold(
      (failure) => 0,
      (notifications) => notifications.length,
    );
  },
);

/// State provider for unread filter
final unreadFilterProvider = StateProvider.autoDispose<bool>((ref) => false);

/// Provider for notification preferences
final notificationPreferencesProvider = FutureProvider.family<NotificationPreferences, String>(
  (ref, parentId) async {
    final useCase = ref.watch(getPreferencesUseCaseProvider);
    final result = await useCase(
      GetPreferencesParams(parentId: parentId),
    );
    return result.fold(
      (failure) => throw Exception(failure.message),
      (preferences) => preferences,
    );
  },
);

/// Parameters for mark as read action
@immutable
class MarkAsReadParams {
  final String parentId;
  final String notificationId;
  final String? childId;

  const MarkAsReadParams({
    required this.parentId,
    required this.notificationId,
    this.childId,
  });
}

/// Provider for mark notification as read action
/// Returns an AsyncNotifierProvider to handle the async action
final markNotificationAsReadProvider = FutureProvider.family<void, MarkAsReadParams>(
  (ref, params) async {
    final useCase = ref.watch(markNotificationReadUseCaseProvider);
    final result = await useCase(
      MarkNotificationReadParams(
        parentId: params.parentId,
        notificationId: params.notificationId,
      ),
    );
    return result.fold(
      (failure) => throw Exception(failure.message),
      (_) {
        // Invalidate the notifications list and count to refresh
        ref.invalidate(notificationsProvider);
        ref.invalidate(unreadCountProvider(UnreadCountParams(
          parentId: params.parentId,
          childId: params.childId,
        )));
      },
    );
  },
);

/// Provider for update preferences action
final updateNotificationPreferencesProvider = FutureProvider.family<NotificationPreferences, UpdatePreferencesParams>(
  (ref, params) async {
    final useCase = ref.watch(updatePreferencesUseCaseProvider);
    final result = await useCase(params);
    return result.fold(
      (failure) => throw Exception(failure.message),
      (preferences) {
        // Invalidate the preferences to refresh
        ref.invalidate(notificationPreferencesProvider);
        return preferences;
      },
    );
  },
);
