import 'package:equatable/equatable.dart';

class ConversationMessage extends Equatable {
  final String messageId;
  final String role; // "user" or "assistant"
  final String content;
  final DateTime? timestamp;

  const ConversationMessage({
    required this.messageId,
    required this.role,
    required this.content,
    this.timestamp,
  });

  bool get isUser => role == 'user';
  bool get isAssistant => role == 'assistant';

  @override
  List<Object?> get props => [messageId, role, content, timestamp];
}
