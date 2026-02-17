import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/faq_item.dart';
import '../repositories/settings_repository.dart';

/// Use case for getting all FAQ items
class GetFaqItems implements UseCase<List<FaqItem>, NoParams> {
  final SettingsRepository repository;

  GetFaqItems(this.repository);

  @override
  Future<Either<Failure, List<FaqItem>>> call(NoParams params) async {
    return await repository.getFaqItems();
  }
}
