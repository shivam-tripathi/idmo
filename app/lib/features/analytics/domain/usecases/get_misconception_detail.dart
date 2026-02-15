import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/misconception.dart';
import '../repositories/analytics_repository.dart';

class GetMisconceptionDetail
    implements UseCase<Misconception, GetMisconceptionDetailParams> {
  final AnalyticsRepository repository;

  GetMisconceptionDetail(this.repository);

  @override
  Future<Either<Failure, Misconception>> call(
      GetMisconceptionDetailParams params) async {
    return await repository.getMisconceptionDetail(
      params.childId,
      params.misconceptionId,
    );
  }
}

class GetMisconceptionDetailParams extends Equatable {
  final String childId;
  final String misconceptionId;

  const GetMisconceptionDetailParams({
    required this.childId,
    required this.misconceptionId,
  });

  @override
  List<Object?> get props => [childId, misconceptionId];
}
