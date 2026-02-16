// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'upcoming_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UpcomingItemModelImpl _$$UpcomingItemModelImplFromJson(
        Map<String, dynamic> json) =>
    _$UpcomingItemModelImpl(
      type: json['type'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      estimatedDate: json['estimated_date'] == null
          ? null
          : DateTime.parse(json['estimated_date'] as String),
      etaSessions: (json['eta_sessions'] as num?)?.toInt(),
    );

Map<String, dynamic> _$$UpcomingItemModelImplToJson(
        _$UpcomingItemModelImpl instance) =>
    <String, dynamic>{
      'type': instance.type,
      'title': instance.title,
      'description': instance.description,
      'estimated_date': instance.estimatedDate?.toIso8601String(),
      'eta_sessions': instance.etaSessions,
    };
