import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/child_profile.dart';

/// Repository interface for child profile operations
abstract class ProfileRepository {
  /// Get child profile by ID
  Future<Either<Failure, ChildProfile>> getProfile(String childId);

  /// Create a new child profile
  Future<Either<Failure, ChildProfile>> createProfile(ChildProfile profile);

  /// Update existing profile
  Future<Either<Failure, ChildProfile>> updateProfile(ChildProfile profile);

  /// Delete profile and all associated data
  Future<Either<Failure, Unit>> deleteProfile(String childId);
}
