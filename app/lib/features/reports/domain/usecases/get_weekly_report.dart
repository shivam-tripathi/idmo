import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/weekly_report.dart';
import '../repositories/reports_repository.dart';

class GetWeeklyReport implements UseCase<WeeklyReport, GetWeeklyReportParams> {
  final ReportsRepository repository;

  GetWeeklyReport(this.repository);

  @override
  Future<Either<Failure, WeeklyReport>> call(GetWeeklyReportParams params) async {
    return await repository.getWeeklyReport(params.childId, params.week);
  }
}

class GetWeeklyReportParams {
  final String childId;
  final String week;

  const GetWeeklyReportParams({
    required this.childId,
    required this.week,
  });
}
