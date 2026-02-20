import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/message.dart';
import '../../../../core/entities/safety_flags.dart';

part 'message_model.g.dart';

@JsonSerializable(explicitToJson: true)
class MessageModel {
  final String id;
  @JsonKey(name: 'session_id')
  final String sessionId;
  final String role; // 'user' or 'assistant'
  final String content;
  final String timestamp; // ISO 8601 string
  final MessageMetadataModel? metadata;

  const MessageModel({
    required this.id,
    required this.sessionId,
    required this.role,
    required this.content,
    required this.timestamp,
    this.metadata,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) =>
      _$MessageModelFromJson(json);

  Map<String, dynamic> toJson() => _$MessageModelToJson(this);

  /// Convert to domain entity
  Message toDomain() {
    return Message(
      id: id,
      sessionId: sessionId,
      role: _parseRole(role),
      content: content,
      timestamp: DateTime.parse(timestamp),
      metadata: metadata?.toDomain(),
    );
  }

  /// Convert from domain entity
  factory MessageModel.fromDomain(Message message) {
    return MessageModel(
      id: message.id,
      sessionId: message.sessionId,
      role: _roleToString(message.role),
      content: message.content,
      timestamp: message.timestamp.toIso8601String(),
      metadata: message.metadata != null
          ? MessageMetadataModel.fromDomain(message.metadata!)
          : null,
    );
  }

  static MessageRole _parseRole(String role) {
    switch (role.toLowerCase()) {
      case 'user':
        return MessageRole.user;
      case 'assistant':
        return MessageRole.assistant;
      case 'system':
        return MessageRole.system;
      default:
        return MessageRole.user;
    }
  }

  static String _roleToString(MessageRole role) {
    switch (role) {
      case MessageRole.user:
        return 'user';
      case MessageRole.assistant:
        return 'assistant';
      case MessageRole.system:
        return 'system';
    }
  }
}

@JsonSerializable()
class MessageMetadataModel {
  @JsonKey(name: 'skill_attempt_id')
  final String? skillAttemptId;
  @JsonKey(name: 'energy_level')
  final int? energyLevel;
  final String? mode;
  @JsonKey(name: 'should_assess')
  final bool? shouldAssess;
  @JsonKey(name: 'active_skills')
  final List<String>? activeSkills;
  @JsonKey(name: 'safety_flags')
  final SafetyFlagsModel? safetyFlags;

  const MessageMetadataModel({
    this.skillAttemptId,
    this.energyLevel,
    this.mode,
    this.shouldAssess,
    this.activeSkills,
    this.safetyFlags,
  });

  factory MessageMetadataModel.fromJson(Map<String, dynamic> json) =>
      _$MessageMetadataModelFromJson(json);

  Map<String, dynamic> toJson() => _$MessageMetadataModelToJson(this);

  MessageMetadata toDomain() {
    return MessageMetadata(
      skillAttemptId: skillAttemptId,
      energyLevel: energyLevel,
      mode: mode != null ? _parseMode(mode!) : null,
      shouldAssess: shouldAssess,
      activeSkills: activeSkills,
      safetyFlags: safetyFlags?.toDomain(),
    );
  }

  factory MessageMetadataModel.fromDomain(MessageMetadata metadata) {
    return MessageMetadataModel(
      skillAttemptId: metadata.skillAttemptId,
      energyLevel: metadata.energyLevel,
      mode: metadata.mode?.name,
      shouldAssess: metadata.shouldAssess,
      activeSkills: metadata.activeSkills,
      safetyFlags: metadata.safetyFlags != null
          ? SafetyFlagsModel.fromDomain(metadata.safetyFlags!)
          : null,
    );
  }

  static ConversationMode _parseMode(String mode) {
    switch (mode) {
      case 'free_conversation':
      case 'freeConversation':
        return ConversationMode.freeConversation;
      case 'prepared_module':
      case 'preparedModule':
        return ConversationMode.preparedModule;
      case 'assessment':
        return ConversationMode.assessment;
      case 'safety_redirect':
      case 'safetyRedirect':
        return ConversationMode.safetyRedirect;
      case 'academic_focused':
      case 'academicFocused':
        return ConversationMode.academicFocused;
      default:
        return ConversationMode.freeConversation;
    }
  }
}

@JsonSerializable()
class SafetyFlagsModel {
  @JsonKey(name: 'contains_pii')
  final bool containsPii;
  @JsonKey(name: 'requires_parent_notification')
  final bool requiresParentNotification;
  @JsonKey(name: 'inappropriate_content')
  final bool inappropriateContent;
  @JsonKey(name: 'redirect_needed')
  final bool redirectNeeded;
  final String severity;

  const SafetyFlagsModel({
    required this.containsPii,
    required this.requiresParentNotification,
    required this.inappropriateContent,
    required this.redirectNeeded,
    required this.severity,
  });

  factory SafetyFlagsModel.fromJson(Map<String, dynamic> json) =>
      _$SafetyFlagsModelFromJson(json);

  Map<String, dynamic> toJson() => _$SafetyFlagsModelToJson(this);

  SafetyFlags toDomain() {
    return SafetyFlags(
      containsPii: containsPii,
      requiresParentNotification: requiresParentNotification,
      inappropriateContent: inappropriateContent,
      redirectNeeded: redirectNeeded,
      severity: severity,
    );
  }

  factory SafetyFlagsModel.fromDomain(SafetyFlags flags) {
    return SafetyFlagsModel(
      containsPii: flags.containsPii,
      requiresParentNotification: flags.requiresParentNotification,
      inappropriateContent: flags.inappropriateContent,
      redirectNeeded: flags.redirectNeeded,
      severity: flags.severity,
    );
  }

  /// Create empty/default safety flags
  factory SafetyFlagsModel.empty() {
    return const SafetyFlagsModel(
      containsPii: false,
      requiresParentNotification: false,
      inappropriateContent: false,
      redirectNeeded: false,
      severity: 'none',
    );
  }
}
