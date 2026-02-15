import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/academic_snapshot.dart';

part 'academic_snapshot_model.freezed.dart';
part 'academic_snapshot_model.g.dart';

@freezed
class AcademicSnapshotModel with _$AcademicSnapshotModel {
  const factory AcademicSnapshotModel({
    @JsonKey(name: 'track_id') required String trackId,
    @JsonKey(name: 'track_title') required String trackTitle,
    @JsonKey(name: 'objective_id') required String objectiveId,
    @JsonKey(name: 'objective_title') required String objectiveTitle,
    @JsonKey(name: 'progress_before') required int progressBefore,
    @JsonKey(name: 'progress_after') required int progressAfter,
    @JsonKey(name: 'mastered_in_session') @Default(false) bool masteredInSession,
  }) = _AcademicSnapshotModel;

  factory AcademicSnapshotModel.fromJson(Map<String, dynamic> json) =>
      _$AcademicSnapshotModelFromJson(json);

  const AcademicSnapshotModel._();

  AcademicSnapshot toDomain() => AcademicSnapshot(
        trackId: trackId,
        trackTitle: trackTitle,
        objectiveId: objectiveId,
        objectiveTitle: objectiveTitle,
        progressBefore: progressBefore,
        progressAfter: progressAfter,
        masteredInSession: masteredInSession,
      );
}
