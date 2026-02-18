import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/notification.dart';
import '../providers/notifications_provider.dart';
import '../widgets/notification_card.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/error_display_widget.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/providers/app_providers.dart';

class NotificationsScreen extends ConsumerWidget {
  final String parentId;

  const NotificationsScreen({
    super.key,
    required this.parentId,
  });

  void _handleNotificationTap(
    BuildContext context,
    WidgetRef ref,
    NotificationEntity notification,
  ) async {
    // Mark as read
    if (!notification.isRead) {
      try {
        await ref.read(
          markNotificationAsReadProvider(
            MarkAsReadParams(
              parentId: parentId,
              notificationId: notification.notificationId,
              childId: notification.childId,
            ),
          ).future,
        );
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to mark as read: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }

    // Navigate to action URL if available
    if (notification.actionUrl != null && context.mounted) {
      final url = notification.actionUrl!;
      
      if (url.contains('/daily-summary')) {
        context.go(AppRouter.home);
      } else if (url.contains('/weekly-report')) {
        context.go(AppRouter.reports);
      } else if (url.contains('/progress')) {
        context.go(AppRouter.progress);
      } else if (url.contains('/misconceptions/')) {
        final parts = url.split('/misconceptions/');
        if (parts.length > 1) {
          final id = parts[1];
          context.go(AppRouter.misconceptionDetail.replaceAll(':id', id));
        } else {
          context.go(AppRouter.progress);
        }
      } else {
        // Fallback for unknown URLs
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unknown destination: $url')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadOnly = ref.watch(unreadFilterProvider);
    final childId = ref.watch(currentChildProvider);
    final notificationsAsync = ref.watch(
      notificationsProvider(
        NotificationsParams(
          parentId: parentId,
          childId: childId,
          unreadOnly: unreadOnly,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          notificationsAsync.when(
            data: (notifications) {
              final unreadCount = notifications.where((n) => !n.isRead).length;
              return Row(
                children: [
                  if (unreadCount > 0)
                    Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: Chip(
                        label: Text(
                          '$unreadCount unread',
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  IconButton(
                    icon: Icon(
                      unreadOnly ? Icons.filter_list : Icons.filter_list_off,
                    ),
                    onPressed: () {
                      ref.read(unreadFilterProvider.notifier).state = !unreadOnly;
                    },
                    tooltip: unreadOnly ? 'Show all' : 'Show unread only',
                  ),
                ],
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
      body: notificationsAsync.when(
        data: (notifications) => _buildNotificationsList(
          context,
          ref,
          notifications,
          unreadOnly,
        ),
        loading: () => const LoadingWidget(message: 'Loading notifications...'),
        error: (error, _) => ErrorDisplayWidget(
          failure: ServerFailure(error.toString()),
          onRetry: () {
            ref.invalidate(notificationsProvider);
          },
        ),
      ),
    );
  }

  Widget _buildNotificationsList(
    BuildContext context,
    WidgetRef ref,
    List<NotificationEntity> notifications,
    bool unreadOnly,
  ) {
    final displayNotifications = unreadOnly
        ? notifications.where((n) => !n.isRead).toList()
        : notifications;

    if (displayNotifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              unreadOnly ? Icons.mark_email_read : Icons.notifications_none,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              unreadOnly ? 'No unread notifications' : 'No notifications yet',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              unreadOnly
                  ? "You're all caught up!"
                  : "You'll receive notifications about your child's progress here",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(notificationsProvider);
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: displayNotifications.length,
        itemBuilder: (context, index) {
          final notification = displayNotifications[index];
          return NotificationCard(
            notification: notification,
            onTap: () => _handleNotificationTap(context, ref, notification),
          );
        },
      ),
    );
  }
}
