import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/security_session.dart';
import '../repositories/settings_repository.dart';

/// Use case for getting all active login sessions
class GetActiveSessions implements UseCase<List<SecuritySession>, NoParams> {
  final SettingsRepository repository;

  GetActiveSessions(this.repository);

  @override
  Future<Either<Failure, List<SecuritySession>>> call(NoParams params) async {
    return await repository.getActiveSessions();
  }
}
