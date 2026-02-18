import 'package:equatable/equatable.dart';

/// Learning track entity representing a structured learning path
class LearningTrack extends Equatable {
  final String trackId;
  final String slug;
  final String title;
  final String description;
  final String subject;
  final String? board;
  final String? gradeLevel;
  final List<int> ageRange;
  final int totalObjectives;
  final double estimatedHours;
  final List<String> tags;
  final bool isActive;

  const LearningTrack({
    required this.trackId,
    required this.slug,
    required this.title,
    required this.description,
    required this.subject,
    this.board,
    this.gradeLevel,
    required this.ageRange,
    required this.totalObjectives,
    required this.estimatedHours,
    required this.tags,
    this.isActive = true,
  });

  @override
  List<Object?> get props => [
        trackId,
        slug,
        title,
        description,
        subject,
        board,
        gradeLevel,
        ageRange,
        totalObjectives,
        estimatedHours,
        tags,
        isActive,
      ];
}
