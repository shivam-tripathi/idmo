import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/track_assignment.dart';

part 'track_assignment_model.g.dart';

@JsonSerializable()
class TrackObjectiveProgressModel {
  @JsonKey(name: 'objective_id')
  final String objectiveId;
  final String status;
  final int attempts;
  @JsonKey(name: 'correct_attempts')
  final int correctAttempts;

  const TrackObjectiveProgressModel({
    required this.objectiveId,
    required this.status,
    required this.attempts,
    required this.correctAttempts,
  });

  factory TrackObjectiveProgressModel.fromJson(Map<String, dynamic> json) =>
      _$TrackObjectiveProgressModelFromJson(json);

  Map<String, dynamic> toJson() => _$TrackObjectiveProgressModelToJson(this);

  TrackObjectiveProgress toDomain() {
    return TrackObjectiveProgress(
      objectiveId: objectiveId,
      status: status,
      attempts: attempts,
      correctAttempts: correctAttempts,
    );
  }
}

@JsonSerializable()
class TrackAssignmentModel {
  @JsonKey(name: 'assignment_id')
  final String assignmentId;
  @JsonKey(name: 'child_id')
  final String childId;
  @JsonKey(name: 'track_id')
  final String trackId;
  final String title;
  final String description;
  final String status;
  @JsonKey(name: 'total_objectives')
  final int totalObjectives;
  @JsonKey(name: 'completed_objectives')
  final int completedObjectives;
  @JsonKey(name: 'mastered_objectives')
  final int masteredObjectives;
  @JsonKey(name: 'completion_percentage')
  final double completionPercentage;
  @JsonKey(name: 'current_objective_id')
  final String? currentObjectiveId;
  @JsonKey(name: 'objective_progress')
  final List<TrackObjectiveProgressModel> objectiveProgress;

  const TrackAssignmentModel({
    required this.assignmentId,
    required this.childId,
    required this.trackId,
    required this.title,
    required this.description,
    required this.status,
    required this.totalObjectives,
    required this.completedObjectives,
    required this.masteredObjectives,
    required this.completionPercentage,
    this.currentObjectiveId,
    required this.objectiveProgress,
  });

  factory TrackAssignmentModel.fromJson(Map<String, dynamic> json) {
    // Handle the nested structure from API response
    final assignment = json['assignment'] as Map<String, dynamic>? ?? json;
    final track = json['track'] as Map<String, dynamic>?;
    final progress = json['progress_summary'] as Map<String, dynamic>?;

    return TrackAssignmentModel(
      assignmentId: (assignment['assignment_id'] ?? '').toString(),
      childId: (assignment['child_id'] ?? '').toString(),
      trackId: (track?['track_id'] ?? assignment['track_id'] ?? '').toString(),
      title: (track?['title'] ?? 'Untitled Track').toString(),
      description: (track?['description'] ?? '').toString(),
      status: (assignment['status'] ?? 'active').toString(),
      totalObjectives: (progress?['objectives_total'] ?? 0).toInt(),
      completedObjectives: (progress?['objectives_completed'] ?? 0).toInt(),
      masteredObjectives: (progress?['objectives_mastered'] ?? 0).toInt(),
      completionPercentage: (progress?['completion_percentage'] ?? 0.0).toDouble(),
      currentObjectiveId: assignment['current_objective_id']?.toString(),
      objectiveProgress: (assignment['objective_progress'] as List<dynamic>?)
              ?.map((e) => TrackObjectiveProgressModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => _$TrackAssignmentModelToJson(this);

  TrackAssignment toDomain() {
    return TrackAssignment(
      assignmentId: assignmentId,
      childId: childId,
      trackId: trackId,
      title: title,
      description: description,
      status: status,
      totalObjectives: totalObjectives,
      completedObjectives: completedObjectives,
      masteredObjectives: masteredObjectives,
      completionPercentage: completionPercentage,
      currentObjectiveId: currentObjectiveId,
      objectiveProgress: objectiveProgress.map((e) => e.toDomain()).toList(),
    );
  }
}
