import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/skill_detail.dart';
import '../repositories/analytics_repository.dart';

class GetSkillDetail implements UseCase<SkillDetail, GetSkillDetailParams> {
  final AnalyticsRepository repository;

  GetSkillDetail(this.repository);

  @override
  Future<Either<Failure, SkillDetail>> call(GetSkillDetailParams params) async {
    return await repository.getSkillDetail(
      params.childId,
      params.skillId,
    );
  }
}

class GetSkillDetailParams extends Equatable {
  final String childId;
  final String skillId;

  const GetSkillDetailParams({
    required this.childId,
    required this.skillId,
  });

  @override
  List<Object?> get props => [childId, skillId];
}
