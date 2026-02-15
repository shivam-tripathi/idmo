import 'package:equatable/equatable.dart';

class NotificationPreferences extends Equatable {
  final String parentId;
  final bool dailySummary;
  final bool weeklyDigest;
  final bool milestoneAlerts;
  final bool misconceptionAlerts;
  final bool emailEnabled;
  final bool pushEnabled;
  final int? quietHoursStart;
  final int? quietHoursEnd;

  const NotificationPreferences({
    required this.parentId,
    required this.dailySummary,
    required this.weeklyDigest,
    required this.milestoneAlerts,
    required this.misconceptionAlerts,
    required this.emailEnabled,
    required this.pushEnabled,
    this.quietHoursStart,
    this.quietHoursEnd,
  });

  NotificationPreferences copyWith({
    String? parentId,
    bool? dailySummary,
    bool? weeklyDigest,
    bool? milestoneAlerts,
    bool? misconceptionAlerts,
    bool? emailEnabled,
    bool? pushEnabled,
    int? quietHoursStart,
    int? quietHoursEnd,
  }) {
    return NotificationPreferences(
      parentId: parentId ?? this.parentId,
      dailySummary: dailySummary ?? this.dailySummary,
      weeklyDigest: weeklyDigest ?? this.weeklyDigest,
      milestoneAlerts: milestoneAlerts ?? this.milestoneAlerts,
      misconceptionAlerts: misconceptionAlerts ?? this.misconceptionAlerts,
      emailEnabled: emailEnabled ?? this.emailEnabled,
      pushEnabled: pushEnabled ?? this.pushEnabled,
      quietHoursStart: quietHoursStart ?? this.quietHoursStart,
      quietHoursEnd: quietHoursEnd ?? this.quietHoursEnd,
    );
  }

  @override
  List<Object?> get props => [
        parentId,
        dailySummary,
        weeklyDigest,
        milestoneAlerts,
        misconceptionAlerts,
        emailEnabled,
        pushEnabled,
        quietHoursStart,
        quietHoursEnd,
      ];
}
