import 'package:equatable/equatable.dart';

/// Structured response from the agent (matches backend AgentResponse schema)
class AgentResponse extends Equatable {
  final String responseText;
  final SkillAttempt? skillAttempted;
  final int energyLevel;
  final bool shouldAssess;
  final SafetyFlags safetyFlags;
  final String? moduleId;
  final String mode; // free_conversation, prepared_module, assessment, safety_redirect
  final double confidence;
  final List<String> activeSkills;

  const AgentResponse({
    required this.responseText,
    this.skillAttempted,
    required this.energyLevel,
    required this.shouldAssess,
    required this.safetyFlags,
    this.moduleId,
    required this.mode,
    required this.confidence,
    required this.activeSkills,
  });

  @override
  List<Object?> get props => [
        responseText,
        skillAttempted,
        energyLevel,
        shouldAssess,
        safetyFlags,
        moduleId,
        mode,
        confidence,
        activeSkills,
      ];
}

/// Skill injection attempt details
class SkillAttempt extends Equatable {
  final String skillId;
  final String skillName;
  final String context;
  final double confidence;

  const SkillAttempt({
    required this.skillId,
    required this.skillName,
    required this.context,
    required this.confidence,
  });

  @override
  List<Object?> get props => [skillId, skillName, context, confidence];
}

/// Safety flags from safety monitor (reused from message.dart)
class SafetyFlags extends Equatable {
  final bool containsPii;
  final bool requiresParentNotification;
  final bool inappropriateContent;
  final bool redirectNeeded;
  final String severity;
  final String? redirectSuggestion;

  const SafetyFlags({
    required this.containsPii,
    required this.requiresParentNotification,
    required this.inappropriateContent,
    required this.redirectNeeded,
    required this.severity,
    this.redirectSuggestion,
  });

  factory SafetyFlags.safe() {
    return const SafetyFlags(
      containsPii: false,
      requiresParentNotification: false,
      inappropriateContent: false,
      redirectNeeded: false,
      severity: 'none',
    );
  }

  bool get isSafe =>
      !inappropriateContent && !redirectNeeded && severity == 'none';

  @override
  List<Object?> get props => [
        containsPii,
        requiresParentNotification,
        inappropriateContent,
        redirectNeeded,
        severity,
        redirectSuggestion,
      ];
}
