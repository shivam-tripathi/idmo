import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/notification.dart';
import '../../../../core/utils/date_time_utils.dart';

part 'notification_model.freezed.dart';
part 'notification_model.g.dart';

@freezed
class NotificationModel with _$NotificationModel {
  const factory NotificationModel({
    @JsonKey(name: 'notification_id') required String notificationId,
    @JsonKey(name: 'parent_id') required String parentId,
    @JsonKey(name: 'child_id') required String childId,
    required String type,
    required String title,
    required String body,
    @Default({}) Map<String, dynamic> data,
    @JsonKey(name: 'sent_at') required DateTime sentAt,
    @JsonKey(name: 'read_at') DateTime? readAt,
    @JsonKey(name: 'action_url') String? actionUrl,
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
        sentAt: utcToLocal(sentAt),
        readAt: readAt != null ? utcToLocal(readAt!) : null,
        actionUrl: actionUrl,
      );
}
