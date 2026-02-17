import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/privacy_settings.dart';
import '../repositories/settings_repository.dart';

/// Use case for updating privacy settings
class UpdatePrivacySettings
    implements UseCase<PrivacySettings, UpdatePrivacySettingsParams> {
  final SettingsRepository repository;

  UpdatePrivacySettings(this.repository);

  @override
  Future<Either<Failure, PrivacySettings>> call(
      UpdatePrivacySettingsParams params) async {
    return await repository.updatePrivacySettings(params.settings);
  }
}

/// Parameters for updating privacy settings
class UpdatePrivacySettingsParams {
  final PrivacySettings settings;

  const UpdatePrivacySettingsParams({
    required this.settings,
  });
}
