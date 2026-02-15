import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/highlight.dart';
import '../repositories/dashboard_repository.dart';

/// Use case for getting highlights for the past N days
class GetHighlights {
  final DashboardRepository repository;

  GetHighlights(this.repository);

  Future<Either<Failure, List<Highlight>>> call({
    required String childId,
    required int days,
  }) {
    return repository.getHighlights(childId, days);
  }
}
