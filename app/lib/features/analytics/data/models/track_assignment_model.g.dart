// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'track_assignment_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TrackObjectiveProgressModel _$TrackObjectiveProgressModelFromJson(
        Map<String, dynamic> json) =>
    TrackObjectiveProgressModel(
      objectiveId: json['objective_id'] as String,
      status: json['status'] as String,
      attempts: (json['attempts'] as num).toInt(),
      correctAttempts: (json['correct_attempts'] as num).toInt(),
    );

Map<String, dynamic> _$TrackObjectiveProgressModelToJson(
        TrackObjectiveProgressModel instance) =>
    <String, dynamic>{
      'objective_id': instance.objectiveId,
      'status': instance.status,
      'attempts': instance.attempts,
      'correct_attempts': instance.correctAttempts,
    };

TrackAssignmentModel _$TrackAssignmentModelFromJson(
        Map<String, dynamic> json) =>
    TrackAssignmentModel(
      assignmentId: json['assignment_id'] as String,
      childId: json['child_id'] as String,
      trackId: json['track_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      status: json['status'] as String,
      totalObjectives: (json['total_objectives'] as num).toInt(),
      completedObjectives: (json['completed_objectives'] as num).toInt(),
      masteredObjectives: (json['mastered_objectives'] as num).toInt(),
      completionPercentage: (json['completion_percentage'] as num).toDouble(),
      currentObjectiveId: json['current_objective_id'] as String?,
      objectiveProgress: (json['objective_progress'] as List<dynamic>)
          .map((e) =>
              TrackObjectiveProgressModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$TrackAssignmentModelToJson(
        TrackAssignmentModel instance) =>
    <String, dynamic>{
      'assignment_id': instance.assignmentId,
      'child_id': instance.childId,
      'track_id': instance.trackId,
      'title': instance.title,
      'description': instance.description,
      'status': instance.status,
      'total_objectives': instance.totalObjectives,
      'completed_objectives': instance.completedObjectives,
      'mastered_objectives': instance.masteredObjectives,
      'completion_percentage': instance.completionPercentage,
      'current_objective_id': instance.currentObjectiveId,
      'objective_progress': instance.objectiveProgress,
    };
