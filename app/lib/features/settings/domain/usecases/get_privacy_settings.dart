import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/privacy_settings.dart';
import '../repositories/settings_repository.dart';

/// Use case for getting privacy settings
class GetPrivacySettings implements UseCase<PrivacySettings, NoParams> {
  final SettingsRepository repository;

  GetPrivacySettings(this.repository);

  @override
  Future<Either<Failure, PrivacySettings>> call(NoParams params) async {
    return await repository.getPrivacySettings();
  }
}
