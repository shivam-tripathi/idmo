import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/notification_preferences.dart';
import '../repositories/notifications_repository.dart';

class GetPreferences implements UseCase<NotificationPreferences, GetPreferencesParams> {
  final NotificationsRepository repository;

  GetPreferences(this.repository);

  @override
  Future<Either<Failure, NotificationPreferences>> call(GetPreferencesParams params) async {
    return await repository.getPreferences(params.parentId);
  }
}

class GetPreferencesParams {
  final String parentId;

  const GetPreferencesParams({
    required this.parentId,
  });
}
