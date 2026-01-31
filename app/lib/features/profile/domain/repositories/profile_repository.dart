import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/child_profile.dart';

/// Repository interface for child profile operations
abstract class ProfileRepository {
  /// Create a new child profile
  Future<Either<Failure, ChildProfile>> createProfile({
    required String childId,
    required int age,
    List<String>? interests,
  });

  /// Get child profile by ID
  Future<Either<Failure, ChildProfile>> getProfile(String childId);

  /// Update child interests
  Future<Either<Failure, ChildProfile>> updateInterests({
    required String childId,
    required List<String> interests,
  });

  /// Update skill ledger entry
  Future<Either<Failure, ChildProfile>> updateSkillLedger({
    required String childId,
    required String skillId,
    required SkillLedgerEntry entry,
  });

  /// Add relationship
  Future<Either<Failure, ChildProfile>> addRelationship({
    required String childId,
    required String name,
    required String relationship,
  });

  /// Update active skills (max 3)
  Future<Either<Failure, ChildProfile>> updateActiveSkills({
    required String childId,
    required List<String> skillIds,
  });

  /// Add energy level to history
  Future<Either<Failure, ChildProfile>> addEnergyLevel({
    required String childId,
    required int energyLevel,
  });

  /// Delete profile and all associated data
  Future<Either<Failure, void>> deleteProfile(String childId);

  /// Check if profile exists
  Future<Either<Failure, bool>> profileExists(String childId);
}
