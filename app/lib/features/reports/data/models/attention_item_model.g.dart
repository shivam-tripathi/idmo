// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attention_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttentionItemModel _$AttentionItemModelFromJson(Map<String, dynamic> json) =>
    AttentionItemModel(
      type: json['type'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      severity: json['severity'] as String,
      relatedId: json['related_id'] as String?,
      actionUrl: json['action_url'] as String?,
    );

Map<String, dynamic> _$AttentionItemModelToJson(AttentionItemModel instance) =>
    <String, dynamic>{
      'type': instance.type,
      'title': instance.title,
      'description': instance.description,
      'severity': instance.severity,
      'related_id': instance.relatedId,
      'action_url': instance.actionUrl,
    };

_$AttentionItemModelImpl _$$AttentionItemModelImplFromJson(
        Map<String, dynamic> json) =>
    _$AttentionItemModelImpl(
      type: json['type'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      severity: json['severity'] as String,
      relatedId: json['relatedId'] as String?,
      actionUrl: json['actionUrl'] as String?,
    );

Map<String, dynamic> _$$AttentionItemModelImplToJson(
        _$AttentionItemModelImpl instance) =>
    <String, dynamic>{
      'type': instance.type,
      'title': instance.title,
      'description': instance.description,
      'severity': instance.severity,
      'relatedId': instance.relatedId,
      'actionUrl': instance.actionUrl,
    };
