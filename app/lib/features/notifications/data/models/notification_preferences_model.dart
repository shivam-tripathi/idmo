import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/notification_preferences.dart';

part 'notification_preferences_model.freezed.dart';
part 'notification_preferences_model.g.dart';

@freezed
@JsonSerializable(fieldRename: FieldRename.snake)
class NotificationPreferencesModel with _$NotificationPreferencesModel {
  const factory NotificationPreferencesModel({
    required String parentId,
    @Default(true) bool dailySummary,
    @Default(true) bool weeklyDigest,
    @Default(true) bool milestoneAlerts,
    @Default(true) bool misconceptionAlerts,
    @Default(true) bool emailEnabled,
    @Default(false) bool pushEnabled,
    int? quietHoursStart,
    int? quietHoursEnd,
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
