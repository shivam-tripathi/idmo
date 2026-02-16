import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/detailed_breakdown.dart';
import '../../../dashboard/data/models/session_summary_model.dart';

part 'detailed_breakdown_model.freezed.dart';
part 'detailed_breakdown_model.g.dart';

@freezed
class DetailedBreakdownModel with _$DetailedBreakdownModel {
  const factory DetailedBreakdownModel({
    @Default([]) List<SessionSummaryModel> sessions,
    @JsonKey(name: 'skill_breakdown') @Default({}) Map<String, dynamic> skillBreakdown,
    @JsonKey(name: 'track_progress') @Default({}) Map<String, dynamic> trackProgress,
  }) = _DetailedBreakdownModel;

  factory DetailedBreakdownModel.fromJson(Map<String, dynamic> json) =>
      _$DetailedBreakdownModelFromJson(json);

  const DetailedBreakdownModel._();

  DetailedBreakdown toDomain() => DetailedBreakdown(
        sessions: sessions.map((e) => e.toDomain()).toList(),
        skillBreakdown: skillBreakdown,
        trackProgress: trackProgress,
      );
}
