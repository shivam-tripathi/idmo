import 'package:equatable/equatable.dart';

class ConversationTurn extends Equatable {
  final String role;
  final String content;
  final DateTime timestamp;

  const ConversationTurn({
    required this.role,
    required this.content,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [role, content, timestamp];
}

class ConversationSnippet extends Equatable {
  final String sessionId;
  final List<ConversationTurn> turns;
  final String context;

  const ConversationSnippet({
    required this.sessionId,
    required this.turns,
    required this.context,
  });

  @override
  List<Object?> get props => [sessionId, turns, context];
}
