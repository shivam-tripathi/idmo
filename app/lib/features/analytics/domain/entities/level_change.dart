import 'package:equatable/equatable.dart';
import 'assessment_summary.dart';

class LevelChange extends Equatable {
  final DateTime date;
  final int fromLevel;
  final int toLevel;
  final AssessmentSummary assessment;
  final String trigger;

  const LevelChange({
    required this.date,
    required this.fromLevel,
    required this.toLevel,
    required this.assessment,
    required this.trigger,
  });

  // Convenience getters
  DateTime get timestamp => date;
  int get level => toLevel;

  @override
  List<Object?> get props => [
        date,
        fromLevel,
        toLevel,
        assessment,
        trigger,
      ];
}
