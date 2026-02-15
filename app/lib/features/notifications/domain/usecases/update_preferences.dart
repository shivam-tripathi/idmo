import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/notification_preferences.dart';
import '../repositories/notifications_repository.dart';

class UpdatePreferences implements UseCase<NotificationPreferences, UpdatePreferencesParams> {
  final NotificationsRepository repository;

  UpdatePreferences(this.repository);

  @override
  Future<Either<Failure, NotificationPreferences>> call(UpdatePreferencesParams params) async {
    return await repository.updatePreferences(params.parentId, params.preferences);
  }
}

class UpdatePreferencesParams {
  final String parentId;
  final NotificationPreferences preferences;

  const UpdatePreferencesParams({
    required this.parentId,
    required this.preferences,
  });
}
