import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/cognitive_skills_overview.dart';
import '../entities/skill_detail.dart';
import '../entities/misconception.dart';
import '../entities/track_assignment.dart';

abstract class AnalyticsRepository {
  /// Get cognitive skills overview with radar chart data
  Future<Either<Failure, CognitiveSkillsOverview>> getCognitiveSkillsOverview(
    String childId,
  );

  /// Get detailed view of a specific skill
  Future<Either<Failure, SkillDetail>> getSkillDetail(
    String childId,
    String skillId,
  );

  /// Get list of misconceptions with optional filters
  Future<Either<Failure, List<Misconception>>> getMisconceptions(
    String childId, {
    String? status,
    String? trackId,
    int limit = 50,
  });

  /// Get detailed view of a specific misconception
  Future<Either<Failure, Misconception>> getMisconceptionDetail(
    String childId,
    String misconceptionId,
  );

  /// Mark a misconception as reviewed by parent
  Future<Either<Failure, Misconception>> markMisconceptionReviewed(
    String childId,
    String misconceptionId,
    String? parentNotes,
  );

  /// Get latest session for continuity check
  Future<Either<Failure, Map<String, dynamic>>> getLatestSession(
    String childId, {
    String? characterId,
  });

  /// List all track assignments for a child
  Future<Either<Failure, List<TrackAssignment>>> listTrackAssignments(
    String childId,
  );

  /// Get detailed view of a specific track assignment
  Future<Either<Failure, TrackAssignment>> getTrackAssignmentDetail(
    String childId,
    String assignmentId,
  );
}
