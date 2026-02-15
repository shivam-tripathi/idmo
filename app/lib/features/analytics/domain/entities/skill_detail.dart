import 'package:equatable/equatable.dart';
import 'level_change.dart';
import 'skill_example.dart';
import 'assessment_summary.dart';

class SkillDetail extends Equatable {
  final String skillId;
  final String skillName;
  final String description;
  final int currentLevel;
  final List<LevelChange> levelProgression;
  final double successRate;
  final List<SkillExample> recentExamples;
  final List<AssessmentSummary> assessmentHistory;
  final String nextMilestone;
  final int? estimatedTimeToNext;

  const SkillDetail({
    required this.skillId,
    required this.skillName,
    required this.description,
    required this.currentLevel,
    required this.levelProgression,
    required this.successRate,
    required this.recentExamples,
    required this.assessmentHistory,
    required this.nextMilestone,
    this.estimatedTimeToNext,
  });

  @override
  List<Object?> get props => [
        skillId,
        skillName,
        description,
        currentLevel,
        levelProgression,
        successRate,
        recentExamples,
        assessmentHistory,
        nextMilestone,
        estimatedTimeToNext,
      ];
}
