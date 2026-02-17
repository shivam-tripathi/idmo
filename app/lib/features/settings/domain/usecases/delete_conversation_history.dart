import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../repositories/settings_repository.dart';

/// Use case for deleting conversation history for a specific child
class DeleteConversationHistory
    implements UseCase<Unit, DeleteConversationHistoryParams> {
  final SettingsRepository repository;

  DeleteConversationHistory(this.repository);

  @override
  Future<Either<Failure, Unit>> call(
      DeleteConversationHistoryParams params) async {
    return await repository.deleteConversationHistory(params.childId);
  }
}

/// Parameters for deleting conversation history
class DeleteConversationHistoryParams {
  final String childId;

  const DeleteConversationHistoryParams({
    required this.childId,
  });
}
