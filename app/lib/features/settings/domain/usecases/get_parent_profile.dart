import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/parent_profile.dart';
import '../repositories/settings_repository.dart';

/// Use case for getting the parent's profile information
class GetParentProfile implements UseCase<ParentProfile, NoParams> {
  final SettingsRepository repository;

  GetParentProfile(this.repository);

  @override
  Future<Either<Failure, ParentProfile>> call(NoParams params) async {
    return await repository.getParentProfile();
  }
}
