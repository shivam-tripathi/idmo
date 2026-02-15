import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/notification_preferences.dart';
import '../../domain/usecases/update_preferences.dart';
import '../providers/notifications_provider.dart';
import '../widgets/preference_toggle.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/error_display_widget.dart';
import '../../../../core/error/failures.dart';

class NotificationPreferencesScreen extends ConsumerStatefulWidget {
  final String parentId;

  const NotificationPreferencesScreen({
    super.key,
    required this.parentId,
  });

  @override
  ConsumerState<NotificationPreferencesScreen> createState() => _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState extends ConsumerState<NotificationPreferencesScreen> {
  NotificationPreferences? _currentPreferences;

  void _updatePreferences(NotificationPreferences preferences) {
    setState(() {
      _currentPreferences = preferences;
    });

    // Trigger the update
    ref.read(updatePreferencesUseCaseProvider).call(
      UpdatePreferencesParams(
        parentId: widget.parentId,
        preferences: preferences,
      ),
    ).then((result) {
      result.fold(
        (failure) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(failure.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        (updatedPreferences) {
          // Invalidate to refresh the preferences
          ref.invalidate(notificationPreferencesProvider);
        },
      );
    });
  }

  Future<void> _selectQuietHours(BuildContext context, bool isStart) async {
    final initialHour = isStart
        ? (_currentPreferences?.quietHoursStart ?? 22)
        : (_currentPreferences?.quietHoursEnd ?? 7);

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initialHour, minute: 0),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
          child: child!,
        );
      },
    );

    if (selectedTime != null && _currentPreferences != null) {
      final newPreferences = isStart
          ? _currentPreferences!.copyWith(quietHoursStart: selectedTime.hour)
          : _currentPreferences!.copyWith(quietHoursEnd: selectedTime.hour);
      _updatePreferences(newPreferences);
    }
  }

  String _formatHour(int hour) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:00 $period';
  }

  @override
  Widget build(BuildContext context) {
    final preferencesAsync = ref.watch(
      notificationPreferencesProvider(widget.parentId),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Preferences'),
      ),
      body: preferencesAsync.when(
        data: (preferences) => _buildPreferencesContent(preferences),
        loading: () => const LoadingWidget(message: 'Loading preferences...'),
        error: (error, stack) => ErrorDisplayWidget(
          failure: ServerFailure(error.toString()),
          onRetry: () {
            ref.invalidate(notificationPreferencesProvider);
          },
        ),
      ),
    );
  }

  Widget _buildPreferencesContent(NotificationPreferences preferences) {
    _currentPreferences ??= preferences;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(notificationPreferencesProvider);
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Notification Types Section
            Text(
              'Notification Types',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            PreferenceToggle(
              title: 'Daily Summary',
              subtitle: 'Get a daily summary of your child\'s learning activities',
              value: _currentPreferences!.dailySummary,
              onChanged: (value) {
                _updatePreferences(_currentPreferences!.copyWith(dailySummary: value));
              },
              icon: Icons.calendar_today,
            ),
            PreferenceToggle(
              title: 'Weekly Digest',
              subtitle: 'Receive weekly reports on progress and achievements',
              value: _currentPreferences!.weeklyDigest,
              onChanged: (value) {
                _updatePreferences(_currentPreferences!.copyWith(weeklyDigest: value));
              },
              icon: Icons.event_note,
            ),
            PreferenceToggle(
              title: 'Milestone Alerts',
              subtitle: 'Be notified when your child reaches new milestones',
              value: _currentPreferences!.milestoneAlerts,
              onChanged: (value) {
                _updatePreferences(_currentPreferences!.copyWith(milestoneAlerts: value));
              },
              icon: Icons.emoji_events,
            ),
            PreferenceToggle(
              title: 'Misconception Alerts',
              subtitle: 'Get alerted about areas that need attention',
              value: _currentPreferences!.misconceptionAlerts,
              onChanged: (value) {
                _updatePreferences(
                  _currentPreferences!.copyWith(misconceptionAlerts: value),
                );
              },
              icon: Icons.psychology,
            ),
            const SizedBox(height: 24),

            // Delivery Methods Section
            Text(
              'Delivery Methods',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            PreferenceToggle(
              title: 'Email Notifications',
              subtitle: 'Receive notifications via email',
              value: _currentPreferences!.emailEnabled,
              onChanged: (value) {
                _updatePreferences(_currentPreferences!.copyWith(emailEnabled: value));
              },
              icon: Icons.email,
            ),
            PreferenceToggle(
              title: 'Push Notifications',
              subtitle: 'Receive push notifications on your device',
              value: _currentPreferences!.pushEnabled,
              onChanged: (value) {
                _updatePreferences(_currentPreferences!.copyWith(pushEnabled: value));
              },
              icon: Icons.notifications_active,
            ),
            const SizedBox(height: 24),

            // Quiet Hours Section
            Text(
              'Quiet Hours',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Set hours during which you prefer not to receive notifications',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _QuietHoursPicker(
                      label: 'Start',
                      hour: _currentPreferences!.quietHoursStart,
                      onTap: () => _selectQuietHours(context, true),
                      formatHour: _formatHour,
                    ),
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 12),
                    _QuietHoursPicker(
                      label: 'End',
                      hour: _currentPreferences!.quietHoursEnd,
                      onTap: () => _selectQuietHours(context, false),
                      formatHour: _formatHour,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuietHoursPicker extends StatelessWidget {
  final String label;
  final int? hour;
  final VoidCallback onTap;
  final String Function(int) formatHour;

  const _QuietHoursPicker({
    required this.label,
    required this.hour,
    required this.onTap,
    required this.formatHour,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            Row(
              children: [
                Text(
                  hour != null ? formatHour(hour!) : 'Not set',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
