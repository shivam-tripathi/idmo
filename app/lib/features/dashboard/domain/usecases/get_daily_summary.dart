import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/daily_summary.dart';
import '../repositories/dashboard_repository.dart';

/// Use case for getting daily summary for a specific date
class GetDailySummary {
  final DashboardRepository repository;

  GetDailySummary(this.repository);

  Future<Either<Failure, DailySummary>> call({
    required String childId,
    required DateTime date,
  }) {
    return repository.getDailySummary(childId, date);
  }
}
