import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/child_profile.dart';
import '../repositories/profile_repository.dart';

/// Use case for updating skill ledger
class UpdateSkillLedgerUseCase implements UseCase<ChildProfile, UpdateSkillParams> {
  final ProfileRepository repository;

  UpdateSkillLedgerUseCase(this.repository);

  @override
  Future<Either<Failure, ChildProfile>> call(UpdateSkillParams params) {
    return repository.updateSkillLedger(
      childId: params.childId,
      skillId: params.skillId,
      entry: params.entry,
    );
  }
}

class UpdateSkillParams {
  final String childId;
  final String skillId;
  final SkillLedgerEntry entry;

  UpdateSkillParams({
    required this.childId,
    required this.skillId,
    required this.entry,
  });
}
