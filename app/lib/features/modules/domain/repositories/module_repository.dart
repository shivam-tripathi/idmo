import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/prepared_module.dart';

abstract class ModuleRepository {
  /// Get a specific module by ID
  Future<Either<Failure, PreparedModule>> getModule(String moduleId);

  /// Get all available modules
  Future<Either<Failure, List<PreparedModule>>> getAllModules();

  /// Select the best matching module based on type and interests
  Future<Either<Failure, PreparedModule>> selectBestMatch({
    required ModuleType type,
    required List<String> childInterests,
  });
}
