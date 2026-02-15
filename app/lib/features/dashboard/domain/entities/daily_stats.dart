import 'package:equatable/equatable.dart';

class DailyStats extends Equatable {
  final int sessionCount;
  final double totalMinutes;
  final int skillsPracticed;
  final int objectivesMastered;
  final double avgEnergyLevel;

  const DailyStats({
    required this.sessionCount,
    required this.totalMinutes,
    required this.skillsPracticed,
    required this.objectivesMastered,
    required this.avgEnergyLevel,
  });

  @override
  List<Object?> get props => [
        sessionCount,
        totalMinutes,
        skillsPracticed,
        objectivesMastered,
        avgEnergyLevel,
      ];
}
