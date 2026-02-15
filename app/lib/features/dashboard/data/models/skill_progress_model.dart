import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/skill_progress.dart';

part 'skill_progress_model.freezed.dart';
part 'skill_progress_model.g.dart';

@freezed
class SkillProgressModel with _$SkillProgressModel {
  const factory SkillProgressModel({
    @JsonKey(name: 'skill_id') required String skillId,
    @JsonKey(name: 'skill_name') required String skillName,
    required int demonstrations,
    required String trend,
    @Default([]) List<String> examples,
  }) = _SkillProgressModel;

  factory SkillProgressModel.fromJson(Map<String, dynamic> json) =>
      _$SkillProgressModelFromJson(json);

  const SkillProgressModel._();

  SkillProgress toDomain() => SkillProgress(
        skillId: skillId,
        skillName: skillName,
        demonstrations: demonstrations,
        trend: trend,
        examples: examples,
      );
}
