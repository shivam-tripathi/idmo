import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../repositories/analytics_repository.dart';

class GetLatestSession
    implements UseCase<Map<String, dynamic>, GetLatestSessionParams> {
  final AnalyticsRepository repository;

  GetLatestSession(this.repository);

  @override
  Future<Either<Failure, Map<String, dynamic>>> call(
      GetLatestSessionParams params) async {
    return await repository.getLatestSession(
      params.childId,
      characterId: params.characterId,
    );
  }
}

class GetLatestSessionParams extends Equatable {
  final String childId;
  final String? characterId;

  const GetLatestSessionParams({
    required this.childId,
    this.characterId,
  });

  @override
  List<Object?> get props => [childId, characterId];
}
