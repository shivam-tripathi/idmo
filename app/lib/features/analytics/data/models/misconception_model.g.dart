// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'misconception_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$MisconceptionModelImpl _$$MisconceptionModelImplFromJson(
        Map<String, dynamic> json) =>
    _$MisconceptionModelImpl(
      id: json['id'] as String,
      childId: json['child_id'] as String,
      trackId: json['track_id'] as String,
      objectiveId: json['objective_id'] as String,
      detectedAt: json['detected_at'] as String,
      description: json['description'] as String,
      evidence: ConversationSnippetModel.fromJson(
          json['evidence'] as Map<String, dynamic>),
      agentCorrection: AgentCorrectionModel.fromJson(
          json['agent_correction'] as Map<String, dynamic>),
      status: json['status'] as String,
      parentNotes: json['parent_notes'] as String?,
      reviewedAt: json['reviewed_at'] as String?,
      resolutionDate: json['resolution_date'] as String?,
    );

Map<String, dynamic> _$$MisconceptionModelImplToJson(
        _$MisconceptionModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'child_id': instance.childId,
      'track_id': instance.trackId,
      'objective_id': instance.objectiveId,
      'detected_at': instance.detectedAt,
      'description': instance.description,
      'evidence': instance.evidence,
      'agent_correction': instance.agentCorrection,
      'status': instance.status,
      'parent_notes': instance.parentNotes,
      'reviewed_at': instance.reviewedAt,
      'resolution_date': instance.resolutionDate,
    };
