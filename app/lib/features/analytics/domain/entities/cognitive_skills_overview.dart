import 'package:equatable/equatable.dart';
import 'cognitive_skill_summary.dart';
import 'radar_data_point.dart';

class CognitiveSkillsOverview extends Equatable {
  final String childId;
  final List<CognitiveSkillSummary> skills;
  final List<String> activeSkills;
  final List<RadarDataPoint> radarChartData;
  final DateTime lastUpdated;

  const CognitiveSkillsOverview({
    required this.childId,
    required this.skills,
    required this.activeSkills,
    required this.radarChartData,
    required this.lastUpdated,
  });

  @override
  List<Object?> get props => [
        childId,
        skills,
        activeSkills,
        radarChartData,
        lastUpdated,
      ];
}
