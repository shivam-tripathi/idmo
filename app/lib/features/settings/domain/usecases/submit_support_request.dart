import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../repositories/settings_repository.dart';

/// Use case for submitting a support request
class SubmitSupportRequest
    implements UseCase<Unit, SubmitSupportRequestParams> {
  final SettingsRepository repository;

  SubmitSupportRequest(this.repository);

  @override
  Future<Either<Failure, Unit>> call(SubmitSupportRequestParams params) async {
    return await repository.submitSupportRequest(
      subject: params.subject,
      message: params.message,
      email: params.email,
    );
  }
}

/// Parameters for submitting a support request
class SubmitSupportRequestParams {
  final String subject;
  final String message;
  final String? email;

  const SubmitSupportRequestParams({
    required this.subject,
    required this.message,
    this.email,
  });
}
