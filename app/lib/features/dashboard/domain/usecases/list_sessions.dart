import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/session_summary.dart';
import '../repositories/dashboard_repository.dart';

/// Use case for listing sessions with optional filters
class ListSessions {
  final DashboardRepository repository;

  ListSessions(this.repository);

  Future<Either<Failure, List<SessionSummary>>> call({
    required String childId,
    String? characterId,
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
  }) {
    return repository.listSessions(
      childId,
      characterId: characterId,
      startDate: startDate,
      endDate: endDate,
      limit: limit,
    );
  }
}
