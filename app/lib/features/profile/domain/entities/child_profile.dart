import 'package:equatable/equatable.dart';

/// Child profile entity
class ChildProfile extends Equatable {
  final String id;
  final String name;
  final int age;
  final List<String> interests;
  final Map<String, SkillLedgerEntry> skillLedger;
  final Map<String, String> relationships;
  final List<String> activeSkills;
  final List<int> energyHistory;
  final String? selectedCharacterId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ChildProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.interests,
    required this.skillLedger,
    required this.relationships,
    required this.activeSkills,
    required this.energyHistory,
    this.selectedCharacterId,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Check if age is valid (6-10 years)
  bool get isValidAge => age >= 6 && age <= 10;

  /// Check if max active skills limit is reached
  bool get hasMaxActiveSkills => activeSkills.length >= 3;

  /// Get average recent energy level
  double get averageEnergy {
    if (energyHistory.isEmpty) return 5.0;
    final recent = energyHistory.length > 10
        ? energyHistory.sublist(energyHistory.length - 10)
        : energyHistory;
    return recent.reduce((a, b) => a + b) / recent.length;
  }

  /// Get skill entry by ID
  SkillLedgerEntry? getSkill(String skillId) => skillLedger[skillId];

  /// Check if skill is active
  bool isSkillActive(String skillId) => activeSkills.contains(skillId);

  @override
  List<Object?> get props => [
        id,
        name,
        age,
        interests,
        skillLedger,
        relationships,
        activeSkills,
        energyHistory,
        selectedCharacterId,
        createdAt,
        updatedAt,
      ];

  ChildProfile copyWith({
    String? id,
    String? name,
    int? age,
    List<String>? interests,
    Map<String, SkillLedgerEntry>? skillLedger,
    Map<String, String>? relationships,
    List<String>? activeSkills,
    List<int>? energyHistory,
    String? selectedCharacterId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ChildProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      interests: interests ?? this.interests,
      skillLedger: skillLedger ?? this.skillLedger,
      relationships: relationships ?? this.relationships,
      activeSkills: activeSkills ?? this.activeSkills,
      energyHistory: energyHistory ?? this.energyHistory,
      selectedCharacterId: selectedCharacterId ?? this.selectedCharacterId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Individual skill entry in ledger
class SkillLedgerEntry extends Equatable {
  final String skillId;
  final String skillName;
  final int level; // 1-10
  final int attempts;
  final int successes;
  final DateTime lastUpdated;
  final double lastConfidence;
  final List<String> evidence;

  const SkillLedgerEntry({
    required this.skillId,
    required this.skillName,
    required this.level,
    required this.attempts,
    required this.successes,
    required this.lastUpdated,
    required this.lastConfidence,
    required this.evidence,
  });

  /// Calculate success rate
  double get successRate => attempts > 0 ? successes / attempts : 0.0;

  /// Check if skill level is valid
  bool get isValidLevel => level >= 1 && level <= 10;

  @override
  List<Object?> get props => [
        skillId,
        skillName,
        level,
        attempts,
        successes,
        lastUpdated,
        lastConfidence,
        evidence,
      ];

  SkillLedgerEntry copyWith({
    String? skillId,
    String? skillName,
    int? level,
    int? attempts,
    int? successes,
    DateTime? lastUpdated,
    double? lastConfidence,
    List<String>? evidence,
  }) {
    return SkillLedgerEntry(
      skillId: skillId ?? this.skillId,
      skillName: skillName ?? this.skillName,
      level: level ?? this.level,
      attempts: attempts ?? this.attempts,
      successes: successes ?? this.successes,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      lastConfidence: lastConfidence ?? this.lastConfidence,
      evidence: evidence ?? this.evidence,
    );
  }
}
