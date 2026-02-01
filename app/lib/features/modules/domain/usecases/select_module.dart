import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/prepared_module.dart';
import '../repositories/module_repository.dart';

class SelectModule implements UseCase<PreparedModule, SelectModuleParams> {
  final ModuleRepository repository;

  SelectModule(this.repository);

  @override
  Future<Either<Failure, PreparedModule>> call(SelectModuleParams params) async {
    return await repository.selectBestMatch(
      type: params.moduleType,
      childInterests: params.childInterests,
    );
  }
}

class SelectModuleParams {
  final ModuleType moduleType;
  final List<String> childInterests;

  SelectModuleParams({
    required this.moduleType,
    required this.childInterests,
  });
}
