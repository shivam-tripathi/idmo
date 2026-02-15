import 'package:equatable/equatable.dart';

class AssessmentSummary extends Equatable {
  final DateTime timestamp;
  final String category;
  final double score;
  final double confidence;
  final String evidence;

  const AssessmentSummary({
    required this.timestamp,
    required this.category,
    required this.score,
    required this.confidence,
    required this.evidence,
  });

  // Convenience getter for UI
  String get assessmentType => category;

  @override
  List<Object?> get props => [
        timestamp,
        category,
        score,
        confidence,
        evidence,
      ];
}
