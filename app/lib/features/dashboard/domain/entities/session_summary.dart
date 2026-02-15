import 'package:equatable/equatable.dart';
import 'key_moment.dart';
import 'skill_progress.dart';
import 'academic_snapshot.dart';

class SessionSummary extends Equatable {
  final String sessionId;
  final String childId;
  final String characterId;
  final DateTime startedAt;
  final DateTime? endedAt;
  final double durationMinutes;
  final int messageCount;
  final String conversationSummary;
  final List<KeyMoment> keyMoments;
  final List<SkillProgress> skillsPracticed;
  final AcademicSnapshot? academicSnapshot;
  final List<int> energyTrend;
  final DateTime generatedAt;

  const SessionSummary({
    required this.sessionId,
    required this.childId,
    required this.characterId,
    required this.startedAt,
    this.endedAt,
    required this.durationMinutes,
    required this.messageCount,
    required this.conversationSummary,
    required this.keyMoments,
    required this.skillsPracticed,
    this.academicSnapshot,
    required this.energyTrend,
    required this.generatedAt,
  });

  @override
  List<Object?> get props => [
        sessionId,
        childId,
        characterId,
        startedAt,
        endedAt,
        durationMinutes,
        messageCount,
        conversationSummary,
        keyMoments,
        skillsPracticed,
        academicSnapshot,
        energyTrend,
        generatedAt,
      ];
}
