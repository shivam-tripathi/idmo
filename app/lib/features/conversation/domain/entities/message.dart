import 'package:equatable/equatable.dart';
import '../../../../core/entities/safety_flags.dart';
import 'voice_turn_response.dart';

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
  final WordAlignment? alignment;

  const MessageMetadata({
    this.skillAttemptId,
    this.energyLevel,
    this.mode,
    this.shouldAssess,
    this.activeSkills,
    this.safetyFlags,
    this.alignment,
  });

  @override
  List<Object?> get props => [
        skillAttemptId,
        energyLevel,
        mode,
        shouldAssess,
        activeSkills,
        safetyFlags,
        alignment,
      ];
}

/// Conversation mode from agent response
enum ConversationMode {
  freeConversation,
  preparedModule,
  assessment,
  safetyRedirect,
  academicFocused,
}

/// Safety flags from safety monitor
