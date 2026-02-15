import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/cognitive_skill_summary.dart';

part 'cognitive_skill_summary_model.freezed.dart';
part 'cognitive_skill_summary_model.g.dart';

@freezed
class CognitiveSkillSummaryModel with _$CognitiveSkillSummaryModel {
  const factory CognitiveSkillSummaryModel({
    @JsonKey(name: 'skill_id') required String skillId,
    @JsonKey(name: 'skill_name') required String skillName,
    required String description,
    @JsonKey(name: 'current_level') required int currentLevel,
    required double progress,
    required String trend,
    @JsonKey(name: 'is_active') required bool isActive,
    required int attempts,
    @JsonKey(name: 'success_rate') required double successRate,
    @JsonKey(name: 'last_practiced') String? lastPracticed,
  }) = _CognitiveSkillSummaryModel;

  factory CognitiveSkillSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$CognitiveSkillSummaryModelFromJson(json);

  const CognitiveSkillSummaryModel._();

  CognitiveSkillSummary toDomain() => CognitiveSkillSummary(
        skillId: skillId,
        skillName: skillName,
        description: description,
        currentLevel: currentLevel,
        progress: progress,
        trend: trend,
        isActive: isActive,
        attempts: attempts,
        successRate: successRate,
        lastPracticed: lastPracticed != null ? DateTime.parse(lastPracticed!) : null,
      );
}
