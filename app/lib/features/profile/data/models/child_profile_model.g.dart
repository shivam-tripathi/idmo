// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'child_profile_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChildProfileModel _$ChildProfileModelFromJson(Map<String, dynamic> json) =>
    ChildProfileModel(
      id: json['id'] as String,
      name: json['name'] as String,
      age: (json['age'] as num).toInt(),
      interests: (json['interests'] as List<dynamic>)
          .map((e) => InterestModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      skillLedger: (json['skill_ledger'] as List<dynamic>)
          .map((e) => SkillLedgerEntryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      relationships: (json['relationships'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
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
      'id': instance.id,
      'name': instance.name,
      'age': instance.age,
      'interests': instance.interests.map((e) => e.toJson()).toList(),
      'skill_ledger': instance.skillLedger.map((e) => e.toJson()).toList(),
      'relationships': instance.relationships,
      'active_skills': instance.activeSkills,
      'energy_history': instance.energyHistory,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };

InterestModel _$InterestModelFromJson(Map<String, dynamic> json) =>
    InterestModel(
      topic: json['topic'] as String,
      strength: (json['strength'] as num).toDouble(),
      lastMentioned: json['last_mentioned'] as String,
    );

Map<String, dynamic> _$InterestModelToJson(InterestModel instance) =>
    <String, dynamic>{
      'topic': instance.topic,
      'strength': instance.strength,
      'last_mentioned': instance.lastMentioned,
    };

SkillLedgerEntryModel _$SkillLedgerEntryModelFromJson(
        Map<String, dynamic> json) =>
    SkillLedgerEntryModel(
      skillId: json['skill_id'] as String,
      skillName: json['skill_name'] as String,
      successCount: (json['success_count'] as num).toInt(),
      attemptCount: (json['attempt_count'] as num).toInt(),
      lastAttemptDate: json['last_attempt_date'] as String,
    );

Map<String, dynamic> _$SkillLedgerEntryModelToJson(
        SkillLedgerEntryModel instance) =>
    <String, dynamic>{
      'skill_id': instance.skillId,
      'skill_name': instance.skillName,
      'success_count': instance.successCount,
      'attempt_count': instance.attemptCount,
      'last_attempt_date': instance.lastAttemptDate,
    };
