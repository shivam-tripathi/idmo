import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../repositories/reports_repository.dart';

class ExportWeeklyReport implements UseCase<Map<String, dynamic>, ExportWeeklyReportParams> {
  final ReportsRepository repository;

  ExportWeeklyReport(this.repository);

  @override
  Future<Either<Failure, Map<String, dynamic>>> call(ExportWeeklyReportParams params) async {
    return await repository.exportWeeklyReport(params.childId, params.week);
  }
}

class ExportWeeklyReportParams {
  final String childId;
  final String week;

  const ExportWeeklyReportParams({
    required this.childId,
    required this.week,
  });
}
