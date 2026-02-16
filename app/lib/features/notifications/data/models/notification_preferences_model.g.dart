// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_preferences_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$NotificationPreferencesModelImpl _$$NotificationPreferencesModelImplFromJson(
        Map<String, dynamic> json) =>
    _$NotificationPreferencesModelImpl(
      parentId: json['parent_id'] as String,
      dailySummary: json['daily_summary'] as bool? ?? true,
      weeklyDigest: json['weekly_digest'] as bool? ?? true,
      milestoneAlerts: json['milestone_alerts'] as bool? ?? true,
      misconceptionAlerts: json['misconception_alerts'] as bool? ?? true,
      emailEnabled: json['email_enabled'] as bool? ?? true,
      pushEnabled: json['push_enabled'] as bool? ?? false,
      quietHoursStart: (json['quiet_hours_start'] as num?)?.toInt(),
      quietHoursEnd: (json['quiet_hours_end'] as num?)?.toInt(),
    );

Map<String, dynamic> _$$NotificationPreferencesModelImplToJson(
        _$NotificationPreferencesModelImpl instance) =>
    <String, dynamic>{
      'parent_id': instance.parentId,
      'daily_summary': instance.dailySummary,
      'weekly_digest': instance.weeklyDigest,
      'milestone_alerts': instance.milestoneAlerts,
      'misconception_alerts': instance.misconceptionAlerts,
      'email_enabled': instance.emailEnabled,
      'push_enabled': instance.pushEnabled,
      'quiet_hours_start': instance.quietHoursStart,
      'quiet_hours_end': instance.quietHoursEnd,
    };
