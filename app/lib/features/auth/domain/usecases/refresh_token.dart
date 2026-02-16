import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/auth_token.dart';
import '../repositories/auth_refresh_repository.dart';

/// Use case to refresh authentication tokens.
/// 
/// This use case uses a specialized AuthRefreshRepository to avoid 
/// circular dependencies with the main ApiClient during 401 handling.
class RefreshToken implements UseCase<AuthToken, String> {
  final AuthRefreshRepository refreshRepository;

  RefreshToken({
    required this.refreshRepository,
  });

  @override
  Future<Either<Failure, AuthToken>> call(String refreshToken) async {
    final result = await refreshRepository.refreshToken(refreshToken);
    
    if (result.isRight()) {
      final token = result.getOrElse(() => throw Exception());
      await refreshRepository.saveToken(token);
    }
    
    return result;
  }
}
