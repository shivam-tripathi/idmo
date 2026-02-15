import 'package:equatable/equatable.dart';
import 'daily_stats.dart';

class WeeklyStats extends Equatable {
  final int totalSessions;
  final double totalMinutes;
  final int skillsPracticed;
  final int objectivesCompleted;
  final double avgEnergyLevel;
  final List<DailyStats> dailyBreakdown;

  const WeeklyStats({
    required this.totalSessions,
    required this.totalMinutes,
    required this.skillsPracticed,
    required this.objectivesCompleted,
    required this.avgEnergyLevel,
    required this.dailyBreakdown,
  });

  @override
  List<Object?> get props => [
        totalSessions,
        totalMinutes,
        skillsPracticed,
        objectivesCompleted,
        avgEnergyLevel,
        dailyBreakdown,
      ];
}
