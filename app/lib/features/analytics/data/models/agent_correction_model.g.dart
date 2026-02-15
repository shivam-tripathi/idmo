// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'agent_correction_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AgentCorrectionModelImpl _$$AgentCorrectionModelImplFromJson(
        Map<String, dynamic> json) =>
    _$AgentCorrectionModelImpl(
      approach: json['approach'] as String,
      explanation: json['explanation'] as String,
      effectiveness: (json['effectiveness'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$$AgentCorrectionModelImplToJson(
        _$AgentCorrectionModelImpl instance) =>
    <String, dynamic>{
      'approach': instance.approach,
      'explanation': instance.explanation,
      'effectiveness': instance.effectiveness,
    };
