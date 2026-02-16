import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/auth_token.dart';

/// Specialized repository for token refresh to avoid circular dependencies.
abstract class AuthRefreshRepository {
  Future<Either<Failure, AuthToken>> refreshToken(String refreshToken);
  Future<void> saveToken(AuthToken token);
}
