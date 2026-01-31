import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/skill.dart';

part 'skill_model.g.dart';

@JsonSerializable()
class MicroSkillModel {
  final String id;
  final String name;
  final String description;
  final String category;
  final int difficulty;
  final List<String> prerequisites;
  final List<String> examples;

  const MicroSkillModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.difficulty,
    required this.prerequisites,
    required this.examples,
  });

  factory MicroSkillModel.fromJson(Map<String, dynamic> json) =>
      _$MicroSkillModelFromJson(json);

  Map<String, dynamic> toJson() => _$MicroSkillModelToJson(this);

  MicroSkill toDomain() {
    return MicroSkill(
      id: id,
      name: name,
      description: description,
      category: _parseCategory(category),
      difficulty: difficulty,
      prerequisites: prerequisites,
      examples: examples,
    );
  }

  factory MicroSkillModel.fromDomain(MicroSkill skill) {
    return MicroSkillModel(
      id: skill.id,
      name: skill.name,
      description: skill.description,
      category: skill.category.toString().split('.').last,
      difficulty: skill.difficulty,
      prerequisites: skill.prerequisites,
      examples: skill.examples,
    );
  }

  static SkillCategory _parseCategory(String category) {
    switch (category.toLowerCase()) {
      case 'causal_reasoning':
      case 'causalreasoning':
        return SkillCategory.causalReasoning;
      case 'analogical_thinking':
      case 'analogicalthinking':
        return SkillCategory.analogicalThinking;
      case 'hypothesis_formation':
      case 'hypothesisformation':
        return SkillCategory.hypothesisFormation;
      case 'creative_ideation':
      case 'creativeideation':
        return SkillCategory.creativeIdeation;
      case 'perspective_taking':
      case 'perspectivetaking':
        return SkillCategory.perspectiveTaking;
      case 'metacognition':
        return SkillCategory.metacognition;
      case 'pattern_recognition':
      case 'patternrecognition':
        return SkillCategory.patternRecognition;
      case 'problem_decomposition':
      case 'problemdecomposition':
        return SkillCategory.problemDecomposition;
      default:
        return SkillCategory.causalReasoning;
    }
  }
}

@JsonSerializable()
class SkillAttemptRecordModel {
  final String id;
  @JsonKey(name: 'skill_id')
  final String skillId;
  final String timestamp;
  final String assessment;
  final double score;
  final double confidence;
  final String context;

  const SkillAttemptRecordModel({
    required this.id,
    required this.skillId,
    required this.timestamp,
    required this.assessment,
    required this.score,
    required this.confidence,
    required this.context,
  });

  factory SkillAttemptRecordModel.fromJson(Map<String, dynamic> json) =>
      _$SkillAttemptRecordModelFromJson(json);

  Map<String, dynamic> toJson() => _$SkillAttemptRecordModelToJson(this);

  SkillAttemptRecord toDomain() {
    return SkillAttemptRecord(
      id: id,
      skillId: skillId,
      timestamp: DateTime.parse(timestamp),
      assessment: _parseAssessment(assessment),
      score: score,
      confidence: confidence,
      context: context,
    );
  }

  factory SkillAttemptRecordModel.fromDomain(SkillAttemptRecord record) {
    return SkillAttemptRecordModel(
      id: record.id,
      skillId: record.skillId,
      timestamp: record.timestamp.toIso8601String(),
      assessment: record.assessment.toString().split('.').last,
      score: record.score,
      confidence: record.confidence,
      context: record.context,
    );
  }

  static AssessmentCategory _parseAssessment(String assessment) {
    switch (assessment.toLowerCase()) {
      case 'refusal':
        return AssessmentCategory.refusal;
      case 'scaffolded':
        return AssessmentCategory.scaffolded;
      case 'independent':
        return AssessmentCategory.independent;
      case 'spontaneous':
        return AssessmentCategory.spontaneous;
      case 'uncertain':
        return AssessmentCategory.uncertain;
      default:
        return AssessmentCategory.uncertain;
    }
  }
}
