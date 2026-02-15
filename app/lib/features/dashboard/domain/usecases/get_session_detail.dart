import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/session_summary.dart';
import '../repositories/dashboard_repository.dart';

/// Use case for getting detailed session summary
class GetSessionDetail {
  final DashboardRepository repository;

  GetSessionDetail(this.repository);

  Future<Either<Failure, SessionSummary>> call({
    required String childId,
    required String sessionId,
  }) {
    return repository.getSessionSummary(childId, sessionId);
  }
}
