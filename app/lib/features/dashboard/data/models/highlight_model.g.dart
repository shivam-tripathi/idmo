// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'highlight_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$HighlightModelImpl _$$HighlightModelImplFromJson(Map<String, dynamic> json) =>
    _$HighlightModelImpl(
      type: json['type'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      icon: json['icon'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      relatedId: json['related_id'] as String?,
    );

Map<String, dynamic> _$$HighlightModelImplToJson(
        _$HighlightModelImpl instance) =>
    <String, dynamic>{
      'type': instance.type,
      'title': instance.title,
      'description': instance.description,
      'icon': instance.icon,
      'timestamp': instance.timestamp.toIso8601String(),
      'related_id': instance.relatedId,
    };
