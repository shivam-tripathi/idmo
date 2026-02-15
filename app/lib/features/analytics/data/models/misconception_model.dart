import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/misconception.dart';
import 'conversation_snippet_model.dart';
import 'agent_correction_model.dart';

part 'misconception_model.freezed.dart';
part 'misconception_model.g.dart';

@freezed
class MisconceptionModel with _$MisconceptionModel {
  const factory MisconceptionModel({
    required String id,
    @JsonKey(name: 'child_id') required String childId,
    @JsonKey(name: 'track_id') required String trackId,
    @JsonKey(name: 'objective_id') required String objectiveId,
    @JsonKey(name: 'detected_at') required String detectedAt,
    required String description,
    required ConversationSnippetModel evidence,
    @JsonKey(name: 'agent_correction') required AgentCorrectionModel agentCorrection,
    required String status,
    @JsonKey(name: 'parent_notes') String? parentNotes,
    @JsonKey(name: 'reviewed_at') String? reviewedAt,
    @JsonKey(name: 'resolution_date') String? resolutionDate,
  }) = _MisconceptionModel;

  factory MisconceptionModel.fromJson(Map<String, dynamic> json) =>
      _$MisconceptionModelFromJson(json);

  const MisconceptionModel._();

  Misconception toDomain() => Misconception(
        id: id,
        childId: childId,
        trackId: trackId,
        objectiveId: objectiveId,
        detectedAt: DateTime.parse(detectedAt),
        description: description,
        evidence: evidence.toDomain(),
        agentCorrection: agentCorrection.toDomain(),
        status: status,
        parentNotes: parentNotes,
        reviewedAt: reviewedAt != null ? DateTime.parse(reviewedAt!) : null,
        resolutionDate: resolutionDate != null ? DateTime.parse(resolutionDate!) : null,
      );
}
