import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/learning_track.dart';

part 'learning_track_model.freezed.dart';
part 'learning_track_model.g.dart';

@freezed
class LearningTrackModel with _$LearningTrackModel {
  const LearningTrackModel._();

  const factory LearningTrackModel({
    @JsonKey(name: 'track_id') required String trackId,
    required String slug,
    required String title,
    required String description,
    required String subject,
    String? board,
    @JsonKey(name: 'grade_level') String? gradeLevel,
    @JsonKey(name: 'age_range') required List<int> ageRange,
    @JsonKey(name: 'total_objectives') required int totalObjectives,
    @JsonKey(name: 'estimated_hours') required double estimatedHours,
    required List<String> tags,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
  }) = _LearningTrackModel;

  factory LearningTrackModel.fromJson(Map<String, dynamic> json) =>
      _$LearningTrackModelFromJson(json);

  LearningTrack toDomain() => LearningTrack(
        trackId: trackId,
        slug: slug,
        title: title,
        description: description,
        subject: subject,
        board: board,
        gradeLevel: gradeLevel,
        ageRange: ageRange,
        totalObjectives: totalObjectives,
        estimatedHours: estimatedHours,
        tags: tags,
        isActive: isActive,
      );
}
