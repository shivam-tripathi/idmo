// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'win_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$WinModelImpl _$$WinModelImplFromJson(Map<String, dynamic> json) =>
    _$WinModelImpl(
      type: json['type'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      icon: json['icon'] as String,
      date: DateTime.parse(json['date'] as String),
    );

Map<String, dynamic> _$$WinModelImplToJson(_$WinModelImpl instance) =>
    <String, dynamic>{
      'type': instance.type,
      'title': instance.title,
      'description': instance.description,
      'icon': instance.icon,
      'date': instance.date.toIso8601String(),
    };
