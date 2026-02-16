import 'package:equatable/equatable.dart';

class TrackObjectiveProgress extends Equatable {
  final String objectiveId;
  final String status;
  final int attempts;
  final int correctAttempts;

  const TrackObjectiveProgress({
    required this.objectiveId,
    required this.status,
    required this.attempts,
    required this.correctAttempts,
  });

  @override
  List<Object?> get props => [objectiveId, status, attempts, correctAttempts];
}

class TrackAssignment extends Equatable {
  final String assignmentId;
  final String childId;
  final String trackId;
  final String title;
  final String description;
  final String status;
  final int totalObjectives;
  final int completedObjectives;
  final int masteredObjectives;
  final double completionPercentage;
  final String? currentObjectiveId;
  final List<TrackObjectiveProgress> objectiveProgress;

  const TrackAssignment({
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

  @override
  List<Object?> get props => [
        assignmentId,
        childId,
        trackId,
        title,
        description,
        status,
        totalObjectives,
        completedObjectives,
        masteredObjectives,
        completionPercentage,
        currentObjectiveId,
        objectiveProgress,
      ];
}
