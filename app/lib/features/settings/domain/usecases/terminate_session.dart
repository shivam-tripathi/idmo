import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../repositories/settings_repository.dart';

/// Use case for terminating a specific session
class TerminateSession implements UseCase<Unit, TerminateSessionParams> {
  final SettingsRepository repository;

  TerminateSession(this.repository);

  @override
  Future<Either<Failure, Unit>> call(TerminateSessionParams params) async {
    return await repository.terminateSession(params.sessionId);
  }
}

/// Parameters for terminating a session
class TerminateSessionParams {
  final String sessionId;

  const TerminateSessionParams({
    required this.sessionId,
  });
}
