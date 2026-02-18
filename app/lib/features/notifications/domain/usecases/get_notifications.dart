import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/notification.dart';
import '../repositories/notifications_repository.dart';

class GetNotifications implements UseCase<List<NotificationEntity>, GetNotificationsParams> {
  final NotificationsRepository repository;

  GetNotifications(this.repository);

  @override
  Future<Either<Failure, List<NotificationEntity>>> call(GetNotificationsParams params) async {
    return await repository.getNotifications(
      params.parentId,
      childId: params.childId,
      limit: params.limit,
      unreadOnly: params.unreadOnly,
    );
  }
}

class GetNotificationsParams {
  final String parentId;
  final String? childId;
  final int limit;
  final bool unreadOnly;

  const GetNotificationsParams({
    required this.parentId,
    this.childId,
    this.limit = 50,
    this.unreadOnly = false,
  });
}
