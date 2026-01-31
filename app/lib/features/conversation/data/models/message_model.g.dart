// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessageModel _$MessageModelFromJson(Map<String, dynamic> json) => MessageModel(
      id: json['id'] as String,
      sessionId: json['session_id'] as String,
      role: json['role'] as String,
      content: json['content'] as String,
      timestamp: json['timestamp'] as String,
      metadata: json['metadata'] == null
          ? null
          : MessageMetadataModel.fromJson(
              json['metadata'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$MessageModelToJson(MessageModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'session_id': instance.sessionId,
      'role': instance.role,
      'content': instance.content,
      'timestamp': instance.timestamp,
      'metadata': instance.metadata?.toJson(),
    };

MessageMetadataModel _$MessageMetadataModelFromJson(
        Map<String, dynamic> json) =>
    MessageMetadataModel(
      skillAttemptId: json['skill_attempt_id'] as String?,
      energyLevel: (json['energy_level'] as num?)?.toInt(),
      mode: json['mode'] as String?,
      shouldAssess: json['should_assess'] as bool?,
      activeSkills: (json['active_skills'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      safetyFlags: json['safety_flags'] == null
          ? null
          : SafetyFlagsModel.fromJson(
              json['safety_flags'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$MessageMetadataModelToJson(
        MessageMetadataModel instance) =>
    <String, dynamic>{
      'skill_attempt_id': instance.skillAttemptId,
      'energy_level': instance.energyLevel,
      'mode': instance.mode,
      'should_assess': instance.shouldAssess,
      'active_skills': instance.activeSkills,
      'safety_flags': instance.safetyFlags,
    };

SafetyFlagsModel _$SafetyFlagsModelFromJson(Map<String, dynamic> json) =>
    SafetyFlagsModel(
      containsPii: json['contains_pii'] as bool,
      requiresParentNotification: json['requires_parent_notification'] as bool,
      inappropriateContent: json['inappropriate_content'] as bool,
      redirectNeeded: json['redirect_needed'] as bool,
      severity: json['severity'] as String,
    );

Map<String, dynamic> _$SafetyFlagsModelToJson(SafetyFlagsModel instance) =>
    <String, dynamic>{
      'contains_pii': instance.containsPii,
      'requires_parent_notification': instance.requiresParentNotification,
      'inappropriate_content': instance.inappropriateContent,
      'redirect_needed': instance.redirectNeeded,
      'severity': instance.severity,
    };
