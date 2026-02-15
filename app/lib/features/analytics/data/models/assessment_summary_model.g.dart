// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assessment_summary_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AssessmentSummaryModelImpl _$$AssessmentSummaryModelImplFromJson(
        Map<String, dynamic> json) =>
    _$AssessmentSummaryModelImpl(
      timestamp: json['timestamp'] as String,
      category: json['category'] as String,
      score: (json['score'] as num).toDouble(),
      confidence: (json['confidence'] as num).toDouble(),
      evidence: json['evidence'] as String,
    );

Map<String, dynamic> _$$AssessmentSummaryModelImplToJson(
        _$AssessmentSummaryModelImpl instance) =>
    <String, dynamic>{
      'timestamp': instance.timestamp,
      'category': instance.category,
      'score': instance.score,
      'confidence': instance.confidence,
      'evidence': instance.evidence,
    };
