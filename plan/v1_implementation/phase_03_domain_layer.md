# Phase 3: Domain Layer - Core Entities & Use Cases

**Status:** Not Started  
**Dependencies:** Phase 2 (Backend Integration)  
**Estimated Duration:** 1.5 weeks  
**Team Size:** 1-2 Flutter/backend engineers

## Objectives
1. Define all domain entities (Child, Conversation, Skill, Module)
2. Create repository interfaces (abstract contracts)
3. Implement use cases for all business logic
4. Establish domain rules and validation
5. Ensure Clean Architecture separation (domain has NO dependencies on data/presentation)

## Architecture Principles
- **Domain is the core** - No external dependencies
- **Entities represent business concepts** - Not database tables
- **Repositories are interfaces** - Implementations in data layer
- **Use cases contain business logic** - One use case per operation
- **Value objects** for domain-specific types

## Entity Definitions

### 3.1 Child Profile Entity

```dart
// lib/features/child_profile/domain/entities/child.dart
import 'package:equatable/equatable.dart';

class Child extends Equatable {
  final String id;
  final String nickname;
  final int ageYears;
  final InterestGraph interestGraph;
  final SkillLedger skillLedger;
  final RelationshipHistory relationshipHistory;
  final MemorySettings memorySettings;
  final DateTime createdAt;
  final DateTime lastActiveAt;

  const Child({
    required this.id,
    required this.nickname,
    required this.ageYears,
    required this.interestGraph,
    required this.skillLedger,
    required this.relationshipHistory,
    required this.memorySettings,
    required this.createdAt,
    required this.lastActiveAt,
  });

  @override
  List<Object?> get props => [
        id,
        nickname,
        ageYears,
        interestGraph,
        skillLedger,
        relationshipHistory,
        memorySettings,
        createdAt,
        lastActiveAt,
      ];
}

class InterestGraph extends Equatable {
  final List<String> coreObsessions; // High-level topics
  final List<String> currentHooks;   // Specific recent mentions
  final List<String> entryPoints;    // Preferred activities
  final Map<String, int> moduleAffinities; // module_id -> engagement score

  const InterestGraph({
    required this.coreObsessions,
    required this.currentHooks,
    required this.entryPoints,
    required this.moduleAffinities,
  });

  @override
  List<Object?> get props => [
        coreObsessions,
        currentHooks,
        entryPoints,
        moduleAffinities,
      ];
}

class SkillLedger extends Equatable {
  final List<ActiveSkill> activeSkills; // Max 3
  final Map<String, SkillHistory> skillHistories;

  const SkillLedger({
    required this.activeSkills,
    required this.skillHistories,
  });

  bool hasActiveSkill(String skillId) {
    return activeSkills.any((s) => s.skill.id == skillId);
  }

  @override
  List<Object?> get props => [activeSkills, skillHistories];
}

class ActiveSkill extends Equatable {
  final MicroSkill skill;
  final ProficiencyLevel proficiencyLevel;
  final DateTime activatedAt;
  final List<SkillAttempt> recentAttempts; // Last 5

  const ActiveSkill({
    required this.skill,
    required this.proficiencyLevel,
    required this.activatedAt,
    required this.recentAttempts,
  });

  double get successRate {
    if (recentAttempts.isEmpty) return 0.0;
    final successful = recentAttempts.where((a) => a.score >= 1).length;
    return successful / recentAttempts.length;
  }

  @override
  List<Object?> get props => [skill, proficiencyLevel, activatedAt, recentAttempts];
}

enum ProficiencyLevel {
  recognition(1),    // Can identify concept when named
  production(2),     // Can produce move when prompted
  transfer(3),       // Uses move in different topics
  generalization(4); // Uses move consistently

  const ProficiencyLevel(this.level);
  final int level;
}

class SkillHistory extends Equatable {
  final String skillId;
  final int totalAttempts;
  final int successfulAttempts;
  final DateTime firstAttemptAt;
  final DateTime? lastAttemptAt;
  final DateTime? promotedAt;

  const SkillHistory({
    required this.skillId,
    required this.totalAttempts,
    required this.successfulAttempts,
    required this.firstAttemptAt,
    this.lastAttemptAt,
    this.promotedAt,
  });

  @override
  List<Object?> get props => [
        skillId,
        totalAttempts,
        successfulAttempts,
        firstAttemptAt,
        lastAttemptAt,
        promotedAt,
      ];
}

class RelationshipHistory extends Equatable {
  final String aiNickname;
  final String childNickname;
  final List<SharedMemory> sharedMemories;
  final EnergyPreference energyPreference;

  const RelationshipHistory({
    required this.aiNickname,
    required this.childNickname,
    required this.sharedMemories,
    required this.energyPreference,
  });

  @override
  List<Object?> get props => [
        aiNickname,
        childNickname,
        sharedMemories,
        energyPreference,
      ];
}

class SharedMemory extends Equatable {
  final String id;
  final String summary; // PII-redacted, max 100 chars
  final DateTime createdAt;
  final DateTime expiresAt;

  const SharedMemory({
    required this.id,
    required this.summary,
    required this.createdAt,
    required this.expiresAt,
  });

  @override
  List<Object?> get props => [id, summary, createdAt, expiresAt];
}

enum EnergyPreference {
  morning,
  afternoon,
  evening,
}

class MemorySettings extends Equatable {
  final bool memoryOptIn;
  final int retentionDays; // 7, 30, 90
  final bool rawTranscriptOptIn;
  final DateTime lastClearedAt;

  const MemorySettings({
    required this.memoryOptIn,
    required this.retentionDays,
    required this.rawTranscriptOptIn,
    required this.lastClearedAt,
  });

  @override
  List<Object?> get props => [
        memoryOptIn,
        retentionDays,
        rawTranscriptOptIn,
        lastClearedAt,
      ];
}
```

### 3.2 Conversation Entities

```dart
// lib/features/conversation/domain/entities/conversation_session.dart
import 'package:equatable/equatable.dart';

class ConversationSession extends Equatable {
  final String sessionId;
  final String childId;
  final List<ConversationMessage> messages;
  final ConversationMetadata metadata;
  final DateTime startedAt;
  final DateTime? endedAt;

  const ConversationSession({
    required this.sessionId,
    required this.childId,
    required this.messages,
    required this.metadata,
    required this.startedAt,
    this.endedAt,
  });

  int get turnCount => messages.where((m) => m.role == MessageRole.user).length;
  
  bool get isActive => endedAt == null;

  @override
  List<Object?> get props => [
        sessionId,
        childId,
        messages,
        metadata,
        startedAt,
        endedAt,
      ];
}

class ConversationMessage extends Equatable {
  final String id;
  final MessageRole role;
  final String content;
  final MessageMetadata? metadata;
  final DateTime timestamp;

  const ConversationMessage({
    required this.id,
    required this.role,
    required this.content,
    this.metadata,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [id, role, content, metadata, timestamp];
}

enum MessageRole {
  user,
  assistant,
  system,
}

class MessageMetadata extends Equatable {
  final String? skillAttempted;
  final int? energyLevel;
  final bool? shouldAssess;
  final List<String>? safetyFlags;
  final String? moduleId;
  final String? mode;
  final double? confidence;

  const MessageMetadata({
    this.skillAttempted,
    this.energyLevel,
    this.shouldAssess,
    this.safetyFlags,
    this.moduleId,
    this.mode,
    this.confidence,
  });

  @override
  List<Object?> get props => [
        skillAttempted,
        energyLevel,
        shouldAssess,
        safetyFlags,
        moduleId,
        mode,
        confidence,
      ];
}

class ConversationMetadata extends Equatable {
  final String? currentModuleId;
  final List<String> topicsDiscussed;
  final Map<String, int> engagementSignals; // short_reply_count, etc.
  final int costTokensIn;
  final int costTokensOut;
  final List<String> safetyAlerts;

  const ConversationMetadata({
    this.currentModuleId,
    required this.topicsDiscussed,
    required this.engagementSignals,
    required this.costTokensIn,
    required this.costTokensOut,
    required this.safetyAlerts,
  });

  @override
  List<Object?> get props => [
        currentModuleId,
        topicsDiscussed,
        engagementSignals,
        costTokensIn,
        costTokensOut,
        safetyAlerts,
      ];
}
```

### 3.3 Microskill Entities

```dart
// lib/features/skills/domain/entities/microskill.dart
import 'package:equatable/equatable.dart';

class MicroSkill extends Equatable {
  final String id;
  final String name;
  final String description;
  final SkillCategory category;
  final List<String> promptTemplates;
  final int recommendedAgeMin;
  final int recommendedAgeMax;

  const MicroSkill({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.promptTemplates,
    required this.recommendedAgeMin,
    required this.recommendedAgeMax,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        category,
        promptTemplates,
        recommendedAgeMin,
        recommendedAgeMax,
      ];
}

enum SkillCategory {
  causalReasoning,
  prediction,
  comparison,
  sequencing,
  categorization,
  hypotheticalThinking,
}

class SkillAttempt extends Equatable {
  final String id;
  final String skillId;
  final String sessionId;
  final String promptUsed;
  final String childResponse;
  final AssessmentResult assessment;
  final DateTime attemptedAt;

  const SkillAttempt({
    required this.id,
    required this.skillId,
    required this.sessionId,
    required this.promptUsed,
    required this.childResponse,
    required this.assessment,
    required this.attemptedAt,
  });

  @override
  List<Object?> get props => [
        id,
        skillId,
        sessionId,
        promptUsed,
        childResponse,
        assessment,
        attemptedAt,
      ];
}

class AssessmentResult extends Equatable {
  final AssessmentLabel label;
  final int score; // 0-3
  final double confidence; // 0.0-1.0
  final String? evidenceSnippet;
  final bool shouldUpdateLedger;

  const AssessmentResult({
    required this.label,
    required this.score,
    required this.confidence,
    this.evidenceSnippet,
    required this.shouldUpdateLedger,
  });

  @override
  List<Object?> get props => [
        label,
        score,
        confidence,
        evidenceSnippet,
        shouldUpdateLedger,
      ];
}

enum AssessmentLabel {
  refusal,
  scaffoldedSuccess,
  independentSuccess,
  spontaneousApplication,
  uncertain,
}
```

### 3.4 Prepared Module Entity

```dart
// lib/features/modules/domain/entities/prepared_module.dart
import 'package:equatable/equatable.dart';

class PreparedModule extends Equatable {
  final String id;
  final String name;
  final ModuleType type;
  final String description;
  final String entryText;
  final List<String> skillHooks; // Compatible skill IDs
  final List<String> interestTags; // For matching
  final ModuleContent content;
  final int recommendedAgeMin;
  final int recommendedAgeMax;

  const PreparedModule({
    required this.id,
    required this.name,
    required this.type,
    required this.description,
    required this.entryText,
    required this.skillHooks,
    required this.interestTags,
    required this.content,
    required this.recommendedAgeMin,
    required this.recommendedAgeMax,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        type,
        description,
        entryText,
        skillHooks,
        interestTags,
        content,
        recommendedAgeMin,
        recommendedAgeMax,
      ];
}

enum ModuleType {
  story,
  game,
  mystery,
  experiment,
  challenge,
}

class ModuleContent extends Equatable {
  final String contentText;
  final List<ModuleBranch> branches;
  final Map<String, String> skillPromptSlots;

  const ModuleContent({
    required this.contentText,
    required this.branches,
    required this.skillPromptSlots,
  });

  @override
  List<Object?> get props => [contentText, branches, skillPromptSlots];
}

class ModuleBranch extends Equatable {
  final String id;
  final String condition;
  final String nextText;

  const ModuleBranch({
    required this.id,
    required this.condition,
    required this.nextText,
  });

  @override
  List<Object?> get props => [id, condition, nextText];
}
```

## Repository Interfaces

```dart
// lib/features/child_profile/domain/repositories/child_repository.dart
import 'package:dartz/dartz.dart';
import 'package:idmo_app/core/error/failures.dart';
import 'package:idmo_app/features/child_profile/domain/entities/child.dart';

abstract class ChildRepository {
  Future<Either<Failure, Child>> getChild(String childId);
  Future<Either<Failure, Child>> updateInterests(
    String childId,
    List<String> newInterests,
  );
  Future<Either<Failure, Child>> updateSkillLedger(
    String childId,
    SkillAttempt attempt,
  );
  Future<Either<Failure, Child>> addSharedMemory(
    String childId,
    SharedMemory memory,
  );
  Future<Either<Failure, Unit>> clearMemory(String childId);
  Future<Either<Failure, List<Child>>> getAllChildren();
}

// lib/features/conversation/domain/repositories/conversation_repository.dart
abstract class ConversationRepository {
  Future<Either<Failure, ConversationSession>> getSession(String sessionId);
  Future<Either<Failure, ConversationSession>> createSession(String childId);
  Future<Either<Failure, ConversationSession>> addMessage(
    String sessionId,
    ConversationMessage message,
  );
  Future<Either<Failure, ConversationSession>> endSession(String sessionId);
  Future<Either<Failure, List<ConversationSession>>> getRecentSessions(
    String childId,
    int limit,
  );
}

// lib/features/skills/domain/repositories/skill_repository.dart
abstract class SkillRepository {
  Future<Either<Failure, MicroSkill>> getSkill(String skillId);
  Future<Either<Failure, List<MicroSkill>>> getAllSkills();
  Future<Either<Failure, List<MicroSkill>>> getSkillsByCategory(
    SkillCategory category,
  );
  Future<Either<Failure, Unit>> recordAttempt(SkillAttempt attempt);
}

// lib/features/modules/domain/repositories/module_repository.dart
abstract class ModuleRepository {
  Future<Either<Failure, PreparedModule>> getModule(String moduleId);
  Future<Either<Failure, List<PreparedModule>>> getAllModules();
  Future<Either<Failure, PreparedModule>> selectBestMatch(
    ModuleType type,
    List<String> childInterests,
  );
}
```

## Use Cases

### 3.5 Child Profile Use Cases

```dart
// lib/features/child_profile/domain/usecases/get_child_context.dart
import 'package:dartz/dartz.dart';
import 'package:idmo_app/core/error/failures.dart';
import 'package:idmo_app/core/utils/usecase.dart';
import 'package:idmo_app/features/child_profile/domain/entities/child.dart';
import 'package:idmo_app/features/child_profile/domain/repositories/child_repository.dart';

class GetChildContext implements UseCase<Child, String> {
  final ChildRepository repository;

  GetChildContext(this.repository);

  @override
  Future<Either<Failure, Child>> call(String childId) async {
    return await repository.getChild(childId);
  }
}

// lib/features/child_profile/domain/usecases/update_interest_graph.dart
class UpdateInterestGraph implements UseCase<Child, UpdateInterestParams> {
  final ChildRepository repository;

  UpdateInterestGraph(this.repository);

  @override
  Future<Either<Failure, Child>> call(UpdateInterestParams params) async {
    // Business logic: Validate interests, limit core obsessions to 5
    final validatedInterests = params.interests.take(5).toList();
    
    return await repository.updateInterests(
      params.childId,
      validatedInterests,
    );
  }
}

class UpdateInterestParams {
  final String childId;
  final List<String> interests;

  UpdateInterestParams({
    required this.childId,
    required this.interests,
  });
}

// lib/features/child_profile/domain/usecases/update_skill_ledger.dart
class UpdateSkillLedger implements UseCase<Child, UpdateSkillLedgerParams> {
  final ChildRepository repository;

  UpdateSkillLedger(this.repository);

  @override
  Future<Either<Failure, Child>> call(UpdateSkillLedgerParams params) async {
    // Business logic: Only update on high confidence
    if (params.attempt.assessment.confidence < 0.7) {
      return Left(ValidationFailure('Confidence too low to update ledger'));
    }
    
    return await repository.updateSkillLedger(
      params.childId,
      params.attempt,
    );
  }
}

class UpdateSkillLedgerParams {
  final String childId;
  final SkillAttempt attempt;

  UpdateSkillLedgerParams({
    required this.childId,
    required this.attempt,
  });
}
```

### 3.6 Conversation Use Cases

```dart
// lib/features/conversation/domain/usecases/send_message.dart
import 'package:dartz/dartz.dart';
import 'package:idmo_app/core/error/failures.dart';
import 'package:idmo_app/core/utils/usecase.dart';
import 'package:idmo_app/features/conversation/domain/entities/conversation_session.dart';
import 'package:idmo_app/features/conversation/domain/repositories/conversation_repository.dart';

class SendMessage implements UseCase<ConversationSession, SendMessageParams> {
  final ConversationRepository repository;

  SendMessage(this.repository);

  @override
  Future<Either<Failure, ConversationSession>> call(
    SendMessageParams params,
  ) async {
    // Business logic: Validate message not empty, check session active
    if (params.messageContent.trim().isEmpty) {
      return Left(ValidationFailure('Message cannot be empty'));
    }
    
    final message = ConversationMessage(
      id: _generateId(),
      role: MessageRole.user,
      content: params.messageContent,
      timestamp: DateTime.now(),
    );
    
    return await repository.addMessage(params.sessionId, message);
  }
  
  String _generateId() => DateTime.now().millisecondsSinceEpoch.toString();
}

class SendMessageParams {
  final String sessionId;
  final String messageContent;

  SendMessageParams({
    required this.sessionId,
    required this.messageContent,
  });
}

// lib/features/conversation/domain/usecases/start_new_session.dart
class StartNewSession implements UseCase<ConversationSession, String> {
  final ConversationRepository repository;

  StartNewSession(this.repository);

  @override
  Future<Either<Failure, ConversationSession>> call(String childId) async {
    return await repository.createSession(childId);
  }
}
```

### 3.7 Module Selection Use Case

```dart
// lib/features/modules/domain/usecases/select_module.dart
import 'package:dartz/dartz.dart';
import 'package:idmo_app/core/error/failures.dart';
import 'package:idmo_app/core/utils/usecase.dart';
import 'package:idmo_app/features/modules/domain/entities/prepared_module.dart';
import 'package:idmo_app/features/modules/domain/repositories/module_repository.dart';

class SelectModule implements UseCase<PreparedModule, SelectModuleParams> {
  final ModuleRepository repository;

  SelectModule(this.repository);

  @override
  Future<Either<Failure, PreparedModule>> call(
    SelectModuleParams params,
  ) async {
    // Business logic: Match based on interests and module type
    return await repository.selectBestMatch(
      params.moduleType,
      params.childInterests,
    );
  }
}

class SelectModuleParams {
  final ModuleType moduleType;
  final List<String> childInterests;

  SelectModuleParams({
    required this.moduleType,
    required this.childInterests,
  });
}
```

## Domain Rules & Validation

```dart
// lib/features/child_profile/domain/validation/child_validator.dart
class ChildValidator {
  static const int MAX_CORE_OBSESSIONS = 5;
  static const int MAX_CURRENT_HOOKS = 10;
  static const int MAX_ACTIVE_SKILLS = 3;
  static const int MAX_SHARED_MEMORIES = 20;
  
  static bool isValidAge(int age) => age >= 4 && age <= 12;
  
  static bool isValidNickname(String nickname) {
    return nickname.length >= 2 && nickname.length <= 20;
  }
  
  static bool canAddActiveSkill(SkillLedger ledger) {
    return ledger.activeSkills.length < MAX_ACTIVE_SKILLS;
  }
  
  static bool shouldPromoteSkill(ActiveSkill skill) {
    // Promote if 5+ independent successes with >80% success rate
    final independentAttempts = skill.recentAttempts
        .where((a) => a.assessment.score >= 2)
        .length;
    
    return independentAttempts >= 5 && skill.successRate >= 0.8;
  }
}
```

## Deliverables
- [ ] All domain entities (Child, Conversation, Skill, Module)
- [ ] Repository interfaces (4 core repositories)
- [ ] Use cases (10+ use cases covering all operations)
- [ ] Domain validators and business rules
- [ ] Comprehensive unit tests for entities and use cases
- [ ] Documentation for domain layer

## Testing Strategy
- Unit test all entities (equality, props)
- Unit test all use cases with mocked repositories
- Validate business rules (e.g., max 3 active skills)
- Test edge cases (empty lists, null handling)

## Next Steps
Proceed to Phase 4 to implement data layer (repositories, data sources, models)
