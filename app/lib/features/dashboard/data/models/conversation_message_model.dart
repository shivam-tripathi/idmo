import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/conversation_message.dart';
import '../../../../core/utils/date_time_utils.dart';

part 'conversation_message_model.freezed.dart';
part 'conversation_message_model.g.dart';

@freezed
class ConversationMessageModel with _$ConversationMessageModel {
  const factory ConversationMessageModel({
    @JsonKey(name: 'message_id') required String messageId,
    required String role,
    required String content,
    DateTime? timestamp,
  }) = _ConversationMessageModel;

  factory ConversationMessageModel.fromJson(Map<String, dynamic> json) =>
      _$ConversationMessageModelFromJson(json);

  const ConversationMessageModel._();

  ConversationMessage toDomain() => ConversationMessage(
        messageId: messageId,
        role: role,
        content: content,
        timestamp: timestamp != null ? utcToLocal(timestamp!) : null,
      );
}
