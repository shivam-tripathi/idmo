// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'level_change_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$LevelChangeModelImpl _$$LevelChangeModelImplFromJson(
        Map<String, dynamic> json) =>
    _$LevelChangeModelImpl(
      date: json['date'] as String,
      fromLevel: (json['from_level'] as num).toInt(),
      toLevel: (json['to_level'] as num).toInt(),
      assessment: AssessmentSummaryModel.fromJson(
          json['assessment'] as Map<String, dynamic>),
      trigger: json['trigger'] as String,
    );

Map<String, dynamic> _$$LevelChangeModelImplToJson(
        _$LevelChangeModelImpl instance) =>
    <String, dynamic>{
      'date': instance.date,
      'from_level': instance.fromLevel,
      'to_level': instance.toLevel,
      'assessment': instance.assessment,
      'trigger': instance.trigger,
    };
