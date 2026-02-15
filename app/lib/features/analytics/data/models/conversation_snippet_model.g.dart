// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_snippet_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ConversationTurnModelImpl _$$ConversationTurnModelImplFromJson(
        Map<String, dynamic> json) =>
    _$ConversationTurnModelImpl(
      role: json['role'] as String,
      content: json['content'] as String,
      timestamp: json['timestamp'] as String,
    );

Map<String, dynamic> _$$ConversationTurnModelImplToJson(
        _$ConversationTurnModelImpl instance) =>
    <String, dynamic>{
      'role': instance.role,
      'content': instance.content,
      'timestamp': instance.timestamp,
    };

_$ConversationSnippetModelImpl _$$ConversationSnippetModelImplFromJson(
        Map<String, dynamic> json) =>
    _$ConversationSnippetModelImpl(
      sessionId: json['session_id'] as String,
      turns: (json['turns'] as List<dynamic>)
          .map((e) => ConversationTurnModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      context: json['context'] as String,
    );

Map<String, dynamic> _$$ConversationSnippetModelImplToJson(
        _$ConversationSnippetModelImpl instance) =>
    <String, dynamic>{
      'session_id': instance.sessionId,
      'turns': instance.turns,
      'context': instance.context,
    };
