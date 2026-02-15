// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'radar_data_point_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$RadarDataPointModelImpl _$$RadarDataPointModelImplFromJson(
        Map<String, dynamic> json) =>
    _$RadarDataPointModelImpl(
      skillId: json['skill_id'] as String,
      skillName: json['skill_name'] as String,
      value: (json['value'] as num).toDouble(),
    );

Map<String, dynamic> _$$RadarDataPointModelImplToJson(
        _$RadarDataPointModelImpl instance) =>
    <String, dynamic>{
      'skill_id': instance.skillId,
      'skill_name': instance.skillName,
      'value': instance.value,
    };
