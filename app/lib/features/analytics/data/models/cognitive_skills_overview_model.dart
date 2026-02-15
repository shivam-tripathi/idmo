import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/cognitive_skills_overview.dart';
import 'cognitive_skill_summary_model.dart';
import 'radar_data_point_model.dart';

part 'cognitive_skills_overview_model.freezed.dart';
part 'cognitive_skills_overview_model.g.dart';

@freezed
class CognitiveSkillsOverviewModel with _$CognitiveSkillsOverviewModel {
  const factory CognitiveSkillsOverviewModel({
    @JsonKey(name: 'child_id') required String childId,
    required List<CognitiveSkillSummaryModel> skills,
    @JsonKey(name: 'active_skills') required List<String> activeSkills,
    @JsonKey(name: 'radar_chart_data') required List<RadarDataPointModel> radarChartData,
    @JsonKey(name: 'last_updated') required String lastUpdated,
  }) = _CognitiveSkillsOverviewModel;

  factory CognitiveSkillsOverviewModel.fromJson(Map<String, dynamic> json) =>
      _$CognitiveSkillsOverviewModelFromJson(json);

  const CognitiveSkillsOverviewModel._();

  CognitiveSkillsOverview toDomain() => CognitiveSkillsOverview(
        childId: childId,
        skills: skills.map((s) => s.toDomain()).toList(),
        activeSkills: activeSkills,
        radarChartData: radarChartData.map((r) => r.toDomain()).toList(),
        lastUpdated: DateTime.parse(lastUpdated),
      );
}
