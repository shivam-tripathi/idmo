import 'package:equatable/equatable.dart';

class CognitiveSkillSummary extends Equatable {
  final String skillId;
  final String skillName;
  final String description;
  final int currentLevel;
  final double progress;
  final String trend;
  final bool isActive;
  final int attempts;
  final double successRate;
  final DateTime? lastPracticed;

  const CognitiveSkillSummary({
    required this.skillId,
    required this.skillName,
    required this.description,
    required this.currentLevel,
    required this.progress,
    required this.trend,
    required this.isActive,
    required this.attempts,
    required this.successRate,
    this.lastPracticed,
  });

  @override
  List<Object?> get props => [
        skillId,
        skillName,
        description,
        currentLevel,
        progress,
        trend,
        isActive,
        attempts,
        successRate,
        lastPracticed,
      ];
}
