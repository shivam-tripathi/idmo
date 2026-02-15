import 'package:equatable/equatable.dart';

class SkillProgress extends Equatable {
  final String skillId;
  final String skillName;
  final int demonstrations;
  final String trend;
  final List<String> examples;

  const SkillProgress({
    required this.skillId,
    required this.skillName,
    required this.demonstrations,
    required this.trend,
    required this.examples,
  });

  @override
  List<Object?> get props => [
        skillId,
        skillName,
        demonstrations,
        trend,
        examples,
      ];
}
