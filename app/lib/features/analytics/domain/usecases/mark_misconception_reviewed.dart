import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/misconception.dart';
import '../repositories/analytics_repository.dart';

class MarkMisconceptionReviewed
    implements UseCase<Misconception, MarkMisconceptionReviewedParams> {
  final AnalyticsRepository repository;

  MarkMisconceptionReviewed(this.repository);

  @override
  Future<Either<Failure, Misconception>> call(
      MarkMisconceptionReviewedParams params) async {
    return await repository.markMisconceptionReviewed(
      params.childId,
      params.misconceptionId,
      params.parentNotes,
    );
  }
}

class MarkMisconceptionReviewedParams extends Equatable {
  final String childId;
  final String misconceptionId;
  final String? parentNotes;

  const MarkMisconceptionReviewedParams({
    required this.childId,
    required this.misconceptionId,
    this.parentNotes,
  });

  @override
  List<Object?> get props => [childId, misconceptionId, parentNotes];
}
