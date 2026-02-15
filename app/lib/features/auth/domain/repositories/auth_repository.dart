import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/parent.dart';
import '../entities/auth_token.dart';
import '../../../profile/domain/entities/child_profile.dart';

abstract class AuthRepository {
  /// Register a new parent account
  Future<Either<Failure, AuthToken>> register({
    required String email,
    required String password,
    required String name,
    String relationship = 'parent',
  });

  /// Login with email and password
  Future<Either<Failure, AuthToken>> login({
    required String email,
    required String password,
  });

  /// Login with Google SSO
  Future<Either<Failure, AuthToken>> loginWithGoogle();

  /// Logout and clear session
  Future<Either<Failure, void>> logout();

  /// Get current authenticated parent
  Future<Either<Failure, Parent>> getCurrentParent();

  /// Refresh access token using refresh token
  Future<Either<Failure, AuthToken>> refreshToken(String refreshToken);

  /// Create a new child profile
  Future<Either<Failure, String>> createChild({
    required String childId,
    required String name,
    required int age,
    required List<String> interests,
  });

  /// Get all children for the current parent
  Future<Either<Failure, List<ChildProfile>>> getChildren();

  /// Persist the selected child ID locally
  Future<Either<Failure, void>> setSelectedChildId(String childId);

  /// Get the currently selected child ID from local storage
  Future<Either<Failure, String?>> getSelectedChildId();
}
