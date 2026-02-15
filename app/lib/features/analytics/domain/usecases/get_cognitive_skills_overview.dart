import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/cognitive_skills_overview.dart';
import '../repositories/analytics_repository.dart';

class GetCognitiveSkillsOverview
    implements UseCase<CognitiveSkillsOverview, String> {
  final AnalyticsRepository repository;

  GetCognitiveSkillsOverview(this.repository);

  @override
  Future<Either<Failure, CognitiveSkillsOverview>> call(String childId) async {
    return await repository.getCognitiveSkillsOverview(childId);
  }
}
