import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/parent_profile.dart';
import '../repositories/settings_repository.dart';

/// Use case for updating the parent's profile information
class UpdateParentProfile
    implements UseCase<ParentProfile, UpdateParentProfileParams> {
  final SettingsRepository repository;

  UpdateParentProfile(this.repository);

  @override
  Future<Either<Failure, ParentProfile>> call(
      UpdateParentProfileParams params) async {
    return await repository.updateParentProfile(params.profile);
  }
}

/// Parameters for updating parent profile
class UpdateParentProfileParams {
  final ParentProfile profile;

  const UpdateParentProfileParams({
    required this.profile,
  });
}
