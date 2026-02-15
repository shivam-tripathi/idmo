import 'package:equatable/equatable.dart';

class NotificationEntity extends Equatable {
  final String notificationId;
  final String parentId;
  final String childId;
  final String type;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final DateTime sentAt;
  final DateTime? readAt;
  final String? actionUrl;

  const NotificationEntity({
    required this.notificationId,
    required this.parentId,
    required this.childId,
    required this.type,
    required this.title,
    required this.body,
    required this.data,
    required this.sentAt,
    this.readAt,
    this.actionUrl,
  });

  bool get isRead => readAt != null;

  @override
  List<Object?> get props => [
        notificationId,
        parentId,
        childId,
        type,
        title,
        body,
        data,
        sentAt,
        readAt,
        actionUrl,
      ];
}
