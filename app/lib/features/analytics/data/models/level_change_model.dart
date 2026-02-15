import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/level_change.dart';
import 'assessment_summary_model.dart';

part 'level_change_model.freezed.dart';
part 'level_change_model.g.dart';

@freezed
class LevelChangeModel with _$LevelChangeModel {
  const factory LevelChangeModel({
    required String date,
    @JsonKey(name: 'from_level') required int fromLevel,
    @JsonKey(name: 'to_level') required int toLevel,
    required AssessmentSummaryModel assessment,
    required String trigger,
  }) = _LevelChangeModel;

  factory LevelChangeModel.fromJson(Map<String, dynamic> json) =>
      _$LevelChangeModelFromJson(json);

  const LevelChangeModel._();

  LevelChange toDomain() => LevelChange(
        date: DateTime.parse(date),
        fromLevel: fromLevel,
        toLevel: toLevel,
        assessment: assessment.toDomain(),
        trigger: trigger,
      );
}
