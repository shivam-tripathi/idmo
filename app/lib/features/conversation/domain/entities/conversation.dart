import 'package:equatable/equatable.dart';
import 'message.dart';

/// Represents a conversation session between child and agent
class Conversation extends Equatable {
  final String id;
  final String childId;
  final List<Message> messages;
  final ConversationState state;
  final DateTime createdAt;
  final DateTime lastMessageAt;
  final ConversationContext context;

  const Conversation({
    required this.id,
    required this.childId,
    required this.messages,
    required this.state,
    required this.createdAt,
    required this.lastMessageAt,
    required this.context,
  });

  /// Get messages in reverse chronological order (newest first)
  List<Message> get messagesNewestFirst =>
      messages.reversed.toList();

  /// Get last N messages (oldest first, for API context)
  List<Message> getLastMessages(int count) {
    if (messages.length <= count) return messages;
    return messages.sublist(messages.length - count);
  }

  /// Get messages for API (formatted as map)
  List<Map<String, String>> getMessagesForApi([int? limit]) {
    final messagesToSend = limit != null ? getLastMessages(limit) : messages;
    return messagesToSend.map((msg) {
      return {
        'role': msg.role == MessageRole.user ? 'user' : 'assistant',
        'content': msg.content,
      };
    }).toList();
  }

  @override
  List<Object?> get props => [
        id,
        childId,
        messages,
        state,
        createdAt,
        lastMessageAt,
        context,
      ];

  Conversation copyWith({
    String? id,
    String? childId,
    List<Message>? messages,
    ConversationState? state,
    DateTime? createdAt,
    DateTime? lastMessageAt,
    ConversationContext? context,
  }) {
    return Conversation(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      messages: messages ?? this.messages,
      state: state ?? this.state,
      createdAt: createdAt ?? this.createdAt,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      context: context ?? this.context,
    );
  }
}

/// State of a conversation session
enum ConversationState {
  active,
  paused,
  completed,
  archived,
}

/// Context information about the conversation
class ConversationContext extends Equatable {
  final String? currentModuleId;
  final List<String> activeSkills;
  final String? currentTopic;
  final int turnsSinceSkillInjection;
  final int turnsSinceModule;
  final List<int> recentEnergyLevels;

  const ConversationContext({
    this.currentModuleId,
    required this.activeSkills,
    this.currentTopic,
    required this.turnsSinceSkillInjection,
    required this.turnsSinceModule,
    required this.recentEnergyLevels,
  });

  /// Calculate average energy level from recent history
  double get averageEnergy {
    if (recentEnergyLevels.isEmpty) return 5.0;
    return recentEnergyLevels.reduce((a, b) => a + b) / recentEnergyLevels.length;
  }

  /// Check if energy is trending down
  bool get energyDecreasing {
    if (recentEnergyLevels.length < 3) return false;
    final recent = recentEnergyLevels.sublist(recentEnergyLevels.length - 3);
    return recent[0] > recent[1] && recent[1] > recent[2];
  }

  @override
  List<Object?> get props => [
        currentModuleId,
        activeSkills,
        currentTopic,
        turnsSinceSkillInjection,
        turnsSinceModule,
        recentEnergyLevels,
      ];

  ConversationContext copyWith({
    String? currentModuleId,
    List<String>? activeSkills,
    String? currentTopic,
    int? turnsSinceSkillInjection,
    int? turnsSinceModule,
    List<int>? recentEnergyLevels,
  }) {
    return ConversationContext(
      currentModuleId: currentModuleId ?? this.currentModuleId,
      activeSkills: activeSkills ?? this.activeSkills,
      currentTopic: currentTopic ?? this.currentTopic,
      turnsSinceSkillInjection: turnsSinceSkillInjection ?? this.turnsSinceSkillInjection,
      turnsSinceModule: turnsSinceModule ?? this.turnsSinceModule,
      recentEnergyLevels: recentEnergyLevels ?? this.recentEnergyLevels,
    );
  }
}
