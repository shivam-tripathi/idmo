import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/skill.dart';

/// Repository interface for skill operations
abstract class SkillRepository {
  /// Get all available microskills
  Future<Either<Failure, List<MicroSkill>>> getAllSkills();

  /// Get skill by ID
  Future<Either<Failure, MicroSkill>> getSkill(String skillId);

  /// Get skills by category
  Future<Either<Failure, List<MicroSkill>>> getSkillsByCategory(
    SkillCategory category,
  );

  /// Record a skill attempt (for assessment)
  Future<Either<Failure, SkillAttemptRecord>> recordAttempt({
    required String childId,
    required String skillId,
    required AssessmentCategory category,
    required double confidence,
    required String evidence,
  });

  /// Get skill attempt history for child
  Future<Either<Failure, List<SkillAttemptRecord>>> getAttemptHistory({
    required String childId,
    String? skillId,
    int? limit,
  });
}
