import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/assessment_summary.dart';

part 'assessment_summary_model.freezed.dart';
part 'assessment_summary_model.g.dart';

@freezed
class AssessmentSummaryModel with _$AssessmentSummaryModel {
  const factory AssessmentSummaryModel({
    required String timestamp,
    required String category,
    required double score,
    required double confidence,
    required String evidence,
  }) = _AssessmentSummaryModel;

  factory AssessmentSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$AssessmentSummaryModelFromJson(json);

  const AssessmentSummaryModel._();

  AssessmentSummary toDomain() => AssessmentSummary(
        timestamp: DateTime.parse(timestamp),
        category: category,
        score: score,
        confidence: confidence,
        evidence: evidence,
      );
}
