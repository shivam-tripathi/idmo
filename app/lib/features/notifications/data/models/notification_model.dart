import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/notification.dart';

part 'notification_model.freezed.dart';
part 'notification_model.g.dart';

@freezed
@JsonSerializable(fieldRename: FieldRename.snake)
class NotificationModel with _$NotificationModel {
  const factory NotificationModel({
    required String notificationId,
    required String parentId,
    required String childId,
    required String type,
    required String title,
    required String body,
    @Default({}) Map<String, dynamic> data,
    required DateTime sentAt,
    DateTime? readAt,
    String? actionUrl,
  }) = _NotificationModel;

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationModelFromJson(json);

  const NotificationModel._();

  NotificationEntity toDomain() => NotificationEntity(
        notificationId: notificationId,
        parentId: parentId,
        childId: childId,
        type: type,
        title: title,
        body: body,
        data: data,
        sentAt: sentAt,
        readAt: readAt,
        actionUrl: actionUrl,
      );
}
