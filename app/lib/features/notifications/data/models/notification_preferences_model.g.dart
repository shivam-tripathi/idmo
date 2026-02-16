// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_preferences_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationPreferencesModel _$NotificationPreferencesModelFromJson(
        Map<String, dynamic> json) =>
    NotificationPreferencesModel(
      parentId: json['parent_id'] as String,
      dailySummary: json['daily_summary'] as bool,
      weeklyDigest: json['weekly_digest'] as bool,
      milestoneAlerts: json['milestone_alerts'] as bool,
      misconceptionAlerts: json['misconception_alerts'] as bool,
      emailEnabled: json['email_enabled'] as bool,
      pushEnabled: json['push_enabled'] as bool,
      quietHoursStart: (json['quiet_hours_start'] as num?)?.toInt(),
      quietHoursEnd: (json['quiet_hours_end'] as num?)?.toInt(),
    );

Map<String, dynamic> _$NotificationPreferencesModelToJson(
        NotificationPreferencesModel instance) =>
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

_$NotificationPreferencesModelImpl _$$NotificationPreferencesModelImplFromJson(
        Map<String, dynamic> json) =>
    _$NotificationPreferencesModelImpl(
      parentId: json['parentId'] as String,
      dailySummary: json['dailySummary'] as bool? ?? true,
      weeklyDigest: json['weeklyDigest'] as bool? ?? true,
      milestoneAlerts: json['milestoneAlerts'] as bool? ?? true,
      misconceptionAlerts: json['misconceptionAlerts'] as bool? ?? true,
      emailEnabled: json['emailEnabled'] as bool? ?? true,
      pushEnabled: json['pushEnabled'] as bool? ?? false,
      quietHoursStart: (json['quietHoursStart'] as num?)?.toInt(),
      quietHoursEnd: (json['quietHoursEnd'] as num?)?.toInt(),
    );

Map<String, dynamic> _$$NotificationPreferencesModelImplToJson(
        _$NotificationPreferencesModelImpl instance) =>
    <String, dynamic>{
      'parentId': instance.parentId,
      'dailySummary': instance.dailySummary,
      'weeklyDigest': instance.weeklyDigest,
      'milestoneAlerts': instance.milestoneAlerts,
      'misconceptionAlerts': instance.misconceptionAlerts,
      'emailEnabled': instance.emailEnabled,
      'pushEnabled': instance.pushEnabled,
      'quietHoursStart': instance.quietHoursStart,
      'quietHoursEnd': instance.quietHoursEnd,
    };
