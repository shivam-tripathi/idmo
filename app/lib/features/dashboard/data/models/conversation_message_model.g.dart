// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_message_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ConversationMessageModelImpl _$$ConversationMessageModelImplFromJson(
        Map<String, dynamic> json) =>
    _$ConversationMessageModelImpl(
      messageId: json['message_id'] as String,
      role: json['role'] as String,
      content: json['content'] as String,
      timestamp: json['timestamp'] == null
          ? null
          : DateTime.parse(json['timestamp'] as String),
    );

Map<String, dynamic> _$$ConversationMessageModelImplToJson(
        _$ConversationMessageModelImpl instance) =>
    <String, dynamic>{
      'message_id': instance.messageId,
      'role': instance.role,
      'content': instance.content,
      'timestamp': instance.timestamp?.toIso8601String(),
    };
