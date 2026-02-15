// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'academic_snapshot_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AcademicSnapshotModelImpl _$$AcademicSnapshotModelImplFromJson(
        Map<String, dynamic> json) =>
    _$AcademicSnapshotModelImpl(
      trackId: json['track_id'] as String,
      trackTitle: json['track_title'] as String,
      objectiveId: json['objective_id'] as String,
      objectiveTitle: json['objective_title'] as String,
      progressBefore: (json['progress_before'] as num).toInt(),
      progressAfter: (json['progress_after'] as num).toInt(),
      masteredInSession: json['mastered_in_session'] as bool? ?? false,
    );

Map<String, dynamic> _$$AcademicSnapshotModelImplToJson(
        _$AcademicSnapshotModelImpl instance) =>
    <String, dynamic>{
      'track_id': instance.trackId,
      'track_title': instance.trackTitle,
      'objective_id': instance.objectiveId,
      'objective_title': instance.objectiveTitle,
      'progress_before': instance.progressBefore,
      'progress_after': instance.progressAfter,
      'mastered_in_session': instance.masteredInSession,
    };
