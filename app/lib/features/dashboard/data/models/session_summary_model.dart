import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/session_summary.dart';
import 'key_moment_model.dart';
import 'skill_progress_model.dart';
import 'academic_snapshot_model.dart';
import '../../../../core/utils/date_time_utils.dart';

part 'session_summary_model.freezed.dart';
part 'session_summary_model.g.dart';

@freezed
class SessionSummaryModel with _$SessionSummaryModel {
  const factory SessionSummaryModel({
    @JsonKey(name: 'session_id') required String sessionId,
    @JsonKey(name: 'child_id') required String childId,
    @JsonKey(name: 'character_id') required String characterId,
    @JsonKey(name: 'started_at') required DateTime startedAt,
    @JsonKey(name: 'ended_at') DateTime? endedAt,
    @JsonKey(name: 'duration_minutes') required double durationMinutes,
    @JsonKey(name: 'message_count') required int messageCount,
    @JsonKey(name: 'conversation_summary') required String conversationSummary,
    @JsonKey(name: 'key_moments') @Default([]) List<KeyMomentModel> keyMoments,
    @JsonKey(name: 'skills_practiced') @Default([]) List<SkillProgressModel> skillsPracticed,
    @JsonKey(name: 'academic_snapshot') AcademicSnapshotModel? academicSnapshot,
    @JsonKey(name: 'energy_trend') @Default([]) List<int> energyTrend,
    @JsonKey(name: 'generated_at') required DateTime generatedAt,
  }) = _SessionSummaryModel;

  factory SessionSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$SessionSummaryModelFromJson(json);

  const SessionSummaryModel._();

  SessionSummary toDomain() => SessionSummary(
        sessionId: sessionId,
        childId: childId,
        characterId: characterId,
        startedAt: utcToLocal(startedAt),
        endedAt: endedAt != null ? utcToLocal(endedAt!) : null,
        durationMinutes: durationMinutes,
        messageCount: messageCount,
        conversationSummary: conversationSummary,
        keyMoments: keyMoments.map((m) => m.toDomain()).toList(),
        skillsPracticed: skillsPracticed.map((s) => s.toDomain()).toList(),
        academicSnapshot: academicSnapshot?.toDomain(),
        energyTrend: energyTrend,
        generatedAt: utcToLocal(generatedAt),
      );
}
