import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../repositories/reports_repository.dart';

class ListWeeklyReports implements UseCase<List<Map<String, dynamic>>, ListWeeklyReportsParams> {
  final ReportsRepository repository;

  ListWeeklyReports(this.repository);

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> call(ListWeeklyReportsParams params) async {
    return await repository.listWeeklyReports(
      params.childId,
      limit: params.limit,
    );
  }
}

class ListWeeklyReportsParams {
  final String childId;
  final int limit;

  const ListWeeklyReportsParams({
    required this.childId,
    this.limit = 12,
  });
}
