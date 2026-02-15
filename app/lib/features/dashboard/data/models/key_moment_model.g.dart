// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'key_moment_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$KeyMomentModelImpl _$$KeyMomentModelImplFromJson(Map<String, dynamic> json) =>
    _$KeyMomentModelImpl(
      timestamp: DateTime.parse(json['timestamp'] as String),
      type: json['type'] as String,
      description: json['description'] as String,
      evidence: json['evidence'] as String,
      context: json['context'] as String?,
    );

Map<String, dynamic> _$$KeyMomentModelImplToJson(
        _$KeyMomentModelImpl instance) =>
    <String, dynamic>{
      'timestamp': instance.timestamp.toIso8601String(),
      'type': instance.type,
      'description': instance.description,
      'evidence': instance.evidence,
      'context': instance.context,
    };
