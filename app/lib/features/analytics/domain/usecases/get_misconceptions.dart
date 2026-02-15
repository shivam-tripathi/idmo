import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/misconception.dart';
import '../repositories/analytics_repository.dart';

class GetMisconceptions
    implements UseCase<List<Misconception>, GetMisconceptionsParams> {
  final AnalyticsRepository repository;

  GetMisconceptions(this.repository);

  @override
  Future<Either<Failure, List<Misconception>>> call(
      GetMisconceptionsParams params) async {
    return await repository.getMisconceptions(
      params.childId,
      status: params.status,
      trackId: params.trackId,
      limit: params.limit,
    );
  }
}

class GetMisconceptionsParams extends Equatable {
  final String childId;
  final String? status;
  final String? trackId;
  final int limit;

  const GetMisconceptionsParams({
    required this.childId,
    this.status,
    this.trackId,
    this.limit = 50,
  });

  @override
  List<Object?> get props => [childId, status, trackId, limit];
}
