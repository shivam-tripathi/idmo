// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cognitive_skills_overview_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CognitiveSkillsOverviewModelImpl _$$CognitiveSkillsOverviewModelImplFromJson(
        Map<String, dynamic> json) =>
    _$CognitiveSkillsOverviewModelImpl(
      childId: json['child_id'] as String,
      skills: (json['skills'] as List<dynamic>)
          .map((e) =>
              CognitiveSkillSummaryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      activeSkills: (json['active_skills'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      radarChartData: (json['radar_chart_data'] as List<dynamic>)
          .map((e) => RadarDataPointModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      lastUpdated: json['last_updated'] as String,
    );

Map<String, dynamic> _$$CognitiveSkillsOverviewModelImplToJson(
        _$CognitiveSkillsOverviewModelImpl instance) =>
    <String, dynamic>{
      'child_id': instance.childId,
      'skills': instance.skills,
      'active_skills': instance.activeSkills,
      'radar_chart_data': instance.radarChartData,
      'last_updated': instance.lastUpdated,
    };
