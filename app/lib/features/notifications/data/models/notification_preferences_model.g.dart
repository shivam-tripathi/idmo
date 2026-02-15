// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_preferences_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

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
