import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/skill_example.dart';

part 'skill_example_model.freezed.dart';
part 'skill_example_model.g.dart';

@freezed
class SkillExampleModel with _$SkillExampleModel {
  const factory SkillExampleModel({
    @JsonKey(name: 'session_id') required String sessionId,
    required String timestamp,
    required String context,
    @JsonKey(name: 'child_response') required String childResponse,
    @JsonKey(name: 'assessment_category') required String assessmentCategory,
    required double score,
  }) = _SkillExampleModel;

  factory SkillExampleModel.fromJson(Map<String, dynamic> json) =>
      _$SkillExampleModelFromJson(json);

  const SkillExampleModel._();

  SkillExample toDomain() => SkillExample(
        sessionId: sessionId,
        timestamp: DateTime.parse(timestamp),
        context: context,
        childResponse: childResponse,
        assessmentCategory: assessmentCategory,
        score: score,
      );
}
