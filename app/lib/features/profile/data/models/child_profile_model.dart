import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/child_profile.dart';

part 'child_profile_model.g.dart';

@JsonSerializable(explicitToJson: true)
class ChildProfileModel {
  final String id;
  final String name;
  final int age;
  final List<InterestModel> interests;
  @JsonKey(name: 'skill_ledger')
  final List<SkillLedgerEntryModel> skillLedger;
  final List<String> relationships;
  @JsonKey(name: 'active_skills')
  final List<String> activeSkills;
  @JsonKey(name: 'energy_history')
  final List<int> energyHistory;
  @JsonKey(name: 'created_at')
  final String createdAt;
  @JsonKey(name: 'updated_at')
  final String updatedAt;

  const ChildProfileModel({
    required this.id,
    required this.name,
    required this.age,
    required this.interests,
    required this.skillLedger,
    required this.relationships,
    required this.activeSkills,
    required this.energyHistory,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChildProfileModel.fromJson(Map<String, dynamic> json) =>
      _$ChildProfileModelFromJson(json);

  Map<String, dynamic> toJson() => _$ChildProfileModelToJson(this);

  /// Convert to domain entity
  ChildProfile toDomain() {
    return ChildProfile(
      id: id,
      name: name,
      age: age,
      interests: interests.map((i) => i.toDomain()).toList(),
      skillLedger: skillLedger.map((e) => e.toDomain()).toList(),
      relationships: relationships,
      activeSkills: activeSkills,
      energyHistory: energyHistory,
      createdAt: DateTime.parse(createdAt),
      updatedAt: DateTime.parse(updatedAt),
    );
  }

  /// Convert from domain entity
  factory ChildProfileModel.fromDomain(ChildProfile profile) {
    return ChildProfileModel(
      id: profile.id,
      name: profile.name,
      age: profile.age,
      interests: profile.interests.map((i) => InterestModel.fromDomain(i)).toList(),
      skillLedger: profile.skillLedger.map((e) => SkillLedgerEntryModel.fromDomain(e)).toList(),
      relationships: profile.relationships,
      activeSkills: profile.activeSkills,
      energyHistory: profile.energyHistory,
      createdAt: profile.createdAt.toIso8601String(),
      updatedAt: profile.updatedAt.toIso8601String(),
    );
  }
}

@JsonSerializable()
class InterestModel {
  final String topic;
  final double strength; // 0.0 - 1.0
  @JsonKey(name: 'last_mentioned')
  final String lastMentioned;

  const InterestModel({
    required this.topic,
    required this.strength,
    required this.lastMentioned,
  });

  factory InterestModel.fromJson(Map<String, dynamic> json) =>
      _$InterestModelFromJson(json);

  Map<String, dynamic> toJson() => _$InterestModelToJson(this);

  Interest toDomain() {
    return Interest(
      topic: topic,
      strength: strength,
      lastMentioned: DateTime.parse(lastMentioned),
    );
  }

  factory InterestModel.fromDomain(Interest interest) {
    return InterestModel(
      topic: interest.topic,
      strength: interest.strength,
      lastMentioned: interest.lastMentioned.toIso8601String(),
    );
  }
}

@JsonSerializable()
class SkillLedgerEntryModel {
  @JsonKey(name: 'skill_id')
  final String skillId;
  @JsonKey(name: 'skill_name')
  final String skillName;
  @JsonKey(name: 'success_count')
  final int successCount;
  @JsonKey(name: 'attempt_count')
  final int attemptCount;
  @JsonKey(name: 'last_attempt_date')
  final String lastAttemptDate;

  const SkillLedgerEntryModel({
    required this.skillId,
    required this.skillName,
    required this.successCount,
    required this.attemptCount,
    required this.lastAttemptDate,
  });

  factory SkillLedgerEntryModel.fromJson(Map<String, dynamic> json) =>
      _$SkillLedgerEntryModelFromJson(json);

  Map<String, dynamic> toJson() => _$SkillLedgerEntryModelToJson(this);

  SkillLedgerEntry toDomain() {
    return SkillLedgerEntry(
      skillId: skillId,
      skillName: skillName,
      successCount: successCount,
      attemptCount: attemptCount,
      lastAttemptDate: DateTime.parse(lastAttemptDate),
    );
  }

  factory SkillLedgerEntryModel.fromDomain(SkillLedgerEntry entry) {
    return SkillLedgerEntryModel(
      skillId: entry.skillId,
      skillName: entry.skillName,
      successCount: entry.successCount,
      attemptCount: entry.attemptCount,
      lastAttemptDate: entry.lastAttemptDate.toIso8601String(),
    );
  }
}
