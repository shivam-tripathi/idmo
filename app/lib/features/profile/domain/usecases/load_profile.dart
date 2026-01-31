import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/child_profile.dart';
import '../repositories/profile_repository.dart';

/// Use case for loading child profile
class LoadProfileUseCase implements UseCase<ChildProfile, String> {
  final ProfileRepository repository;

  LoadProfileUseCase(this.repository);

  @override
  Future<Either<Failure, ChildProfile>> call(String childId) {
    return repository.getProfile(childId);
  }
}
