// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'security_session_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SecuritySessionModel _$SecuritySessionModelFromJson(
        Map<String, dynamic> json) =>
    SecuritySessionModel(
      sessionId: json['session_id'] as String,
      deviceInfo: json['device_info'] as String,
      ipAddress: json['ip_address'] as String,
      lastActive: json['last_active'] as String,
      isCurrent: json['is_current'] as bool,
    );

Map<String, dynamic> _$SecuritySessionModelToJson(
        SecuritySessionModel instance) =>
    <String, dynamic>{
      'session_id': instance.sessionId,
      'device_info': instance.deviceInfo,
      'ip_address': instance.ipAddress,
      'last_active': instance.lastActive,
      'is_current': instance.isCurrent,
    };
