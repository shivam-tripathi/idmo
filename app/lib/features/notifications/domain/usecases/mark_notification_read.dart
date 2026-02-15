import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../repositories/notifications_repository.dart';

class MarkNotificationRead implements UseCase<void, MarkNotificationReadParams> {
  final NotificationsRepository repository;

  MarkNotificationRead(this.repository);

  @override
  Future<Either<Failure, void>> call(MarkNotificationReadParams params) async {
    return await repository.markNotificationRead(params.parentId, params.notificationId);
  }
}

class MarkNotificationReadParams {
  final String parentId;
  final String notificationId;

  const MarkNotificationReadParams({
    required this.parentId,
    required this.notificationId,
  });
}
