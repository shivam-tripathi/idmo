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
      case 'pattern_recognition':
      case 'patternrecognition':
        return SkillCategory.patternRecognition;
      case 'structural_thinking':
      case 'structuralthinking':
        return SkillCategory.structuralThinking;
      case 'hypothesis_testing':
      case 'hypothesistesting':
        return SkillCategory.hypothesisTesting;
      case 'perspective_taking':
      case 'perspectivetaking':
        return SkillCategory.perspectiveTaking;
      case 'comparison':
        return SkillCategory.comparison;
      case 'sequencing':
        return SkillCategory.sequencing;
      case 'classification':
        return SkillCategory.classification;
      case 'prediction':
        return SkillCategory.prediction;
      case 'creative_thinking':
      case 'creativethinking':
        return SkillCategory.creativeThinking;
      case 'logical_deduction':
      case 'logicaldeduction':
        return SkillCategory.logicalDeduction;
      case 'spatial_reasoning':
      case 'spatialreasoning':
        return SkillCategory.spatialReasoning;
      case 'problem_decomposition':
      case 'problemdecomposition':
        return SkillCategory.problemDecomposition;
      case 'analogical_thinking':
      case 'analogicalthinking':
        return SkillCategory.analogicalThinking;
      case 'hypothesis_formation':
      case 'hypothesisformation':
        return SkillCategory.hypothesisFormation;
      case 'metacognition':
        return SkillCategory.metacognition;
      case 'numerical_reasoning':
      case 'numericalreasoning':
        return SkillCategory.numericalReasoning;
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
  @JsonKey(name: 'skill_name')
  final String skillName;
  @JsonKey(name: 'child_id')
  final String childId;
  final String timestamp;
  final String category;
  final double score;
  final double confidence;
  final String evidence;
  @JsonKey(name: 'should_update_ledger')
  final bool shouldUpdateLedger;

  const SkillAttemptRecordModel({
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

  factory SkillAttemptRecordModel.fromJson(Map<String, dynamic> json) =>
      _$SkillAttemptRecordModelFromJson(json);

  Map<String, dynamic> toJson() => _$SkillAttemptRecordModelToJson(this);

  SkillAttemptRecord toDomain() {
    return SkillAttemptRecord(
      id: id,
      skillId: skillId,
      skillName: skillName,
      childId: childId,
      timestamp: DateTime.parse(timestamp),
      category: _parseCategory(category),
      score: score,
      confidence: confidence,
      evidence: evidence,
      shouldUpdateLedger: shouldUpdateLedger,
    );
  }

  factory SkillAttemptRecordModel.fromDomain(SkillAttemptRecord record) {
    return SkillAttemptRecordModel(
      id: record.id,
      skillId: record.skillId,
      skillName: record.skillName,
      childId: record.childId,
      timestamp: record.timestamp.toIso8601String(),
      category: record.category.toString().split('.').last,
      score: record.score,
      confidence: record.confidence,
      evidence: record.evidence,
      shouldUpdateLedger: record.shouldUpdateLedger,
    );
  }

  static AssessmentCategory _parseCategory(String category) {
    switch (category.toLowerCase()) {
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
