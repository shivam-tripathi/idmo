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
      estimatedDate: json['estimatedDate'] == null
          ? null
          : DateTime.parse(json['estimatedDate'] as String),
      etaSessions: (json['etaSessions'] as num?)?.toInt(),
    );

Map<String, dynamic> _$$UpcomingItemModelImplToJson(
        _$UpcomingItemModelImpl instance) =>
    <String, dynamic>{
      'type': instance.type,
      'title': instance.title,
      'description': instance.description,
      'estimatedDate': instance.estimatedDate?.toIso8601String(),
      'etaSessions': instance.etaSessions,
    };
