// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'child_profile_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChildProfileModel _$ChildProfileModelFromJson(Map<String, dynamic> json) =>
    ChildProfileModel(
      id: json['child_id'] as String,
      name: json['name'] as String,
      age: (json['age'] as num).toInt(),
      interests:
          (json['interests'] as List<dynamic>).map((e) => e as String).toList(),
      skillLedger: (json['skill_ledger'] as List<dynamic>)
          .map((e) => SkillLedgerEntryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      relationships: Map<String, String>.from(json['relationships'] as Map),
      activeSkills: (json['active_skills'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      energyHistory: (json['energy_history'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );

Map<String, dynamic> _$ChildProfileModelToJson(ChildProfileModel instance) =>
    <String, dynamic>{
      'child_id': instance.id,
      'name': instance.name,
      'age': instance.age,
      'interests': instance.interests,
      'skill_ledger': instance.skillLedger.map((e) => e.toJson()).toList(),
      'relationships': instance.relationships,
      'active_skills': instance.activeSkills,
      'energy_history': instance.energyHistory,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };

SkillLedgerEntryModel _$SkillLedgerEntryModelFromJson(
        Map<String, dynamic> json) =>
    SkillLedgerEntryModel(
      skillId: json['skill_id'] as String,
      skillName: json['skill_name'] as String,
      level: (json['level'] as num).toInt(),
      attempts: (json['attempts'] as num).toInt(),
      successes: (json['successes'] as num).toInt(),
      lastUpdated: json['last_updated'] as String,
      lastConfidence: (json['last_confidence'] as num).toDouble(),
      evidence:
          (json['evidence'] as List<dynamic>).map((e) => e as String).toList(),
    );

Map<String, dynamic> _$SkillLedgerEntryModelToJson(
        SkillLedgerEntryModel instance) =>
    <String, dynamic>{
      'skill_id': instance.skillId,
      'skill_name': instance.skillName,
      'level': instance.level,
      'attempts': instance.attempts,
      'successes': instance.successes,
      'last_updated': instance.lastUpdated,
      'last_confidence': instance.lastConfidence,
      'evidence': instance.evidence,
    };
