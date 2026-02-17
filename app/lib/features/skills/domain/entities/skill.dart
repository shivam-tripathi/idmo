import 'package:equatable/equatable.dart';

/// Cognitive microskill entity
class MicroSkill extends Equatable {
  final String id;
  final String name;
  final String description;
  final SkillCategory category;
  final int difficulty; // 1-5
  final List<String> prerequisites;
  final List<String> examples;

  const MicroSkill({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.difficulty,
    required this.prerequisites,
    required this.examples,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        category,
        difficulty,
        prerequisites,
        examples,
      ];
}

/// Category of cognitive skill
enum SkillCategory {
  causalReasoning,
  patternRecognition,
  structuralThinking,
  hypothesisTesting,
  perspectiveTaking,
  comparison,
  sequencing,
  classification,
  prediction,
  creativeThinking,
  logicalDeduction,
  spatialReasoning,
  problemDecomposition,
  analogicalThinking,
  hypothesisFormation,
  metacognition,
  numericalReasoning,
}

/// Skill attempt record from assessment
class SkillAttemptRecord extends Equatable {
  final String id;
  final String skillId;
  final String skillName;
  final String childId;
  final DateTime timestamp;
  final AssessmentCategory category;
  final double score;
  final double confidence;
  final String evidence;
  final bool shouldUpdateLedger;

  const SkillAttemptRecord({
    required this.id,
    required this.skillId,
    required this.skillName,
    required this.childId,
    required this.timestamp,
    required this.category,
    required this.score,
    required this.confidence,
    required this.evidence,
    required this.shouldUpdateLedger,
  });

  @override
  List<Object?> get props => [
        id,
        skillId,
        skillName,
        childId,
        timestamp,
        category,
        score,
        confidence,
        evidence,
        shouldUpdateLedger,
      ];
}

/// Assessment category from assessment agent
enum AssessmentCategory {
  refusal,      // 0.0 - Explicit refusal
  scaffolded,   // 0.3 - Only with heavy help
  independent,  // 0.7 - With minimal prompting
  spontaneous,  // 1.0 - Unprompted demonstration
  uncertain,    // 0.0 - Cannot determine
}

extension AssessmentCategoryExtension on AssessmentCategory {
  double get score {
    switch (this) {
      case AssessmentCategory.refusal:
        return 0.0;
      case AssessmentCategory.scaffolded:
        return 0.3;
      case AssessmentCategory.independent:
        return 0.7;
      case AssessmentCategory.spontaneous:
        return 1.0;
      case AssessmentCategory.uncertain:
        return 0.0;
    }
  }

  bool get shouldUpdate {
    return this == AssessmentCategory.independent ||
        this == AssessmentCategory.spontaneous;
  }
}
