import 'package:equatable/equatable.dart';

class RadarDataPoint extends Equatable {
  final String skillId;
  final String skillName;
  final double value;

  const RadarDataPoint({
    required this.skillId,
    required this.skillName,
    required this.value,
  });

  // Convenience getter for UI
  String get label => skillName;

  @override
  List<Object?> get props => [skillId, skillName, value];
}
