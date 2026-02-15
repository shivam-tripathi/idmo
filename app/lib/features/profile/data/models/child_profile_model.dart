import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/child_profile.dart';

part 'child_profile_model.g.dart';

@JsonSerializable(explicitToJson: true)
class ChildProfileModel {
  @JsonKey(name: 'child_id')
  final String id;
  final String name;
  final int age;
  final List<String> interests;
  @JsonKey(name: 'skill_ledger')
  final List<SkillLedgerEntryModel> skillLedger;
  final Map<String, String> relationships;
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

  factory ChildProfileModel.fromJson(Map<String, dynamic> json) {
    return ChildProfileModel(
      // Fallback to 'id' if 'child_id' is missing
      id: json['child_id'] as String? ?? json['id'] as String? ?? 'unknown_id',
      // Fallback to ID or 'Explorer' if 'name' is missing
      name: json['name'] as String? ?? json['child_id'] as String? ?? json['id'] as String? ?? 'Explorer',
      // Use a sentinel age when missing to avoid silently fabricating valid ages.
      age: (json['age'] as num?)?.toInt() ?? 0,
      interests: (json['interests'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      skillLedger: (json['skill_ledger'] as List<dynamic>?)
              ?.map((e) =>
                  SkillLedgerEntryModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      relationships:
          Map<String, String>.from(json['relationships'] as Map? ?? {}),
      activeSkills: (json['active_skills'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      energyHistory: (json['energy_history'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          [],
      // Use epoch when missing to avoid implying fresh data.
      createdAt: json['created_at'] as String? ??
          DateTime.fromMillisecondsSinceEpoch(0).toIso8601String(),
      updatedAt: json['updated_at'] as String? ??
          DateTime.fromMillisecondsSinceEpoch(0).toIso8601String(),
    );
  }

  Map<String, dynamic> toJson() => _$ChildProfileModelToJson(this);

  /// Convert to domain entity
  ChildProfile toDomain() {
    return ChildProfile(
      id: id,
      name: name,
      age: age,
      interests: interests,
      skillLedger: Map.fromEntries(
        skillLedger.map((e) => MapEntry(e.skillId, e.toDomain())),
      ),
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
      interests: profile.interests,
      skillLedger: profile.skillLedger.entries
          .map((e) => SkillLedgerEntryModel.fromDomain(e.value))
          .toList(),
      relationships: profile.relationships,
      activeSkills: profile.activeSkills,
      energyHistory: profile.energyHistory,
      createdAt: profile.createdAt.toIso8601String(),
      updatedAt: profile.updatedAt.toIso8601String(),
    );
  }
}

@JsonSerializable()
class SkillLedgerEntryModel {
  @JsonKey(name: 'skill_id')
  final String skillId;
  @JsonKey(name: 'skill_name')
  final String skillName;
  final int level;
  final int attempts;
  final int successes;
  @JsonKey(name: 'last_updated')
  final String lastUpdated;
  @JsonKey(name: 'last_confidence')
  final double lastConfidence;
  final List<String> evidence;

  const SkillLedgerEntryModel({
    required this.skillId,
    required this.skillName,
    required this.level,
    required this.attempts,
    required this.successes,
    required this.lastUpdated,
    required this.lastConfidence,
    required this.evidence,
  });

  factory SkillLedgerEntryModel.fromJson(Map<String, dynamic> json) =>
      _$SkillLedgerEntryModelFromJson(json);

  Map<String, dynamic> toJson() => _$SkillLedgerEntryModelToJson(this);

  SkillLedgerEntry toDomain() {
    return SkillLedgerEntry(
      skillId: skillId,
      skillName: skillName,
      level: level,
      attempts: attempts,
      successes: successes,
      lastUpdated: DateTime.parse(lastUpdated),
      lastConfidence: lastConfidence,
      evidence: evidence,
    );
  }

  factory SkillLedgerEntryModel.fromDomain(SkillLedgerEntry entry) {
    return SkillLedgerEntryModel(
      skillId: entry.skillId,
      skillName: entry.skillName,
      level: entry.level,
      attempts: entry.attempts,
      successes: entry.successes,
      lastUpdated: entry.lastUpdated.toIso8601String(),
      lastConfidence: entry.lastConfidence,
      evidence: entry.evidence,
    );
  }
}
