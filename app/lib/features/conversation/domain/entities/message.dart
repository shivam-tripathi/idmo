import 'package:equatable/equatable.dart';

/// Represents a single message in a conversation
class Message extends Equatable {
  final String id;
  final String sessionId;
  final MessageRole role;
  final String content;
  final DateTime timestamp;
  final MessageMetadata? metadata;

  const Message({
    required this.id,
    required this.sessionId,
    required this.role,
    required this.content,
    required this.timestamp,
    this.metadata,
  });

  @override
  List<Object?> get props => [id, sessionId, role, content, timestamp, metadata];

  Message copyWith({
    String? id,
    String? sessionId,
    MessageRole? role,
    String? content,
    DateTime? timestamp,
    MessageMetadata? metadata,
  }) {
    return Message(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      role: role ?? this.role,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      metadata: metadata ?? this.metadata,
    );
  }
}

/// Role of the message sender
enum MessageRole {
  user,      // Child's message
  assistant, // Agent's response
  system,    // System messages (e.g., session start)
}

/// Metadata associated with a message
class MessageMetadata extends Equatable {
  final String? skillAttemptId;
  final int? energyLevel;
  final ConversationMode? mode;
  final bool? shouldAssess;
  final List<String>? activeSkills;
  final SafetyFlags? safetyFlags;

  const MessageMetadata({
    this.skillAttemptId,
    this.energyLevel,
    this.mode,
    this.shouldAssess,
    this.activeSkills,
    this.safetyFlags,
  });

  @override
  List<Object?> get props => [
        skillAttemptId,
        energyLevel,
        mode,
        shouldAssess,
        activeSkills,
        safetyFlags,
      ];
}

/// Conversation mode from agent response
enum ConversationMode {
  freeConversation,
  preparedModule,
  assessment,
  safetyRedirect,
}

/// Safety flags from safety monitor
class SafetyFlags extends Equatable {
  final bool containsPii;
  final bool requiresParentNotification;
  final bool inappropriateContent;
  final bool redirectNeeded;
  final String severity; // none, low, medium, high, critical

  const SafetyFlags({
    required this.containsPii,
    required this.requiresParentNotification,
    required this.inappropriateContent,
    required this.redirectNeeded,
    required this.severity,
  });

  bool get isSafe =>
      !inappropriateContent && !redirectNeeded && severity == 'none';

  @override
  List<Object?> get props => [
        containsPii,
        requiresParentNotification,
        inappropriateContent,
        redirectNeeded,
        severity,
      ];
}
