import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/notification_preferences.dart';

part 'notification_preferences_model.freezed.dart';
part 'notification_preferences_model.g.dart';

@freezed
class NotificationPreferencesModel with _$NotificationPreferencesModel {
  const factory NotificationPreferencesModel({
    @JsonKey(name: 'parent_id') required String parentId,
    @JsonKey(name: 'daily_summary') @Default(true) bool dailySummary,
    @JsonKey(name: 'weekly_digest') @Default(true) bool weeklyDigest,
    @JsonKey(name: 'milestone_alerts') @Default(true) bool milestoneAlerts,
    @JsonKey(name: 'misconception_alerts') @Default(true) bool misconceptionAlerts,
    @JsonKey(name: 'email_enabled') @Default(true) bool emailEnabled,
    @JsonKey(name: 'push_enabled') @Default(false) bool pushEnabled,
    @JsonKey(name: 'quiet_hours_start') int? quietHoursStart,
    @JsonKey(name: 'quiet_hours_end') int? quietHoursEnd,
  }) = _NotificationPreferencesModel;

  factory NotificationPreferencesModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationPreferencesModelFromJson(json);

  const NotificationPreferencesModel._();

  NotificationPreferences toDomain() => NotificationPreferences(
        parentId: parentId,
        dailySummary: dailySummary,
        weeklyDigest: weeklyDigest,
        milestoneAlerts: milestoneAlerts,
        misconceptionAlerts: misconceptionAlerts,
        emailEnabled: emailEnabled,
        pushEnabled: pushEnabled,
        quietHoursStart: quietHoursStart,
        quietHoursEnd: quietHoursEnd,
      );
}
