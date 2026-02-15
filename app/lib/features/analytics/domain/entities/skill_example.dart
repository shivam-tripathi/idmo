import 'package:equatable/equatable.dart';

class SkillExample extends Equatable {
  final String sessionId;
  final DateTime timestamp;
  final String context;
  final String childResponse;
  final String assessmentCategory;
  final double score;

  const SkillExample({
    required this.sessionId,
    required this.timestamp,
    required this.context,
    required this.childResponse,
    required this.assessmentCategory,
    required this.score,
  });

  // Convenience getters for UI
  bool get wasSuccessful => score >= 0.7;
  String get taskDescription => context;
  String? get notes => null; // Optional field, defaults to null

  @override
  List<Object?> get props => [
        sessionId,
        timestamp,
        context,
        childResponse,
        assessmentCategory,
        score,
      ];
}
