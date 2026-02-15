import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/skill_detail.dart';
import 'level_change_model.dart';
import 'skill_example_model.dart';
import 'assessment_summary_model.dart';

part 'skill_detail_model.freezed.dart';
part 'skill_detail_model.g.dart';

@freezed
class SkillDetailModel with _$SkillDetailModel {
  const factory SkillDetailModel({
    @JsonKey(name: 'skill_id') required String skillId,
    @JsonKey(name: 'skill_name') required String skillName,
    required String description,
    @JsonKey(name: 'current_level') required int currentLevel,
    @JsonKey(name: 'level_progression') required List<LevelChangeModel> levelProgression,
    @JsonKey(name: 'success_rate') required double successRate,
    @JsonKey(name: 'recent_examples') required List<SkillExampleModel> recentExamples,
    @JsonKey(name: 'assessment_history') required List<AssessmentSummaryModel> assessmentHistory,
    @JsonKey(name: 'next_milestone') required String nextMilestone,
    @JsonKey(name: 'estimated_time_to_next') int? estimatedTimeToNext,
  }) = _SkillDetailModel;

  factory SkillDetailModel.fromJson(Map<String, dynamic> json) =>
      _$SkillDetailModelFromJson(json);

  const SkillDetailModel._();

  SkillDetail toDomain() => SkillDetail(
        skillId: skillId,
        skillName: skillName,
        description: description,
        currentLevel: currentLevel,
        levelProgression: levelProgression.map((l) => l.toDomain()).toList(),
        successRate: successRate,
        recentExamples: recentExamples.map((e) => e.toDomain()).toList(),
        assessmentHistory: assessmentHistory.map((a) => a.toDomain()).toList(),
        nextMilestone: nextMilestone,
        estimatedTimeToNext: estimatedTimeToNext,
      );
}
