// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parent_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ParentModel _$ParentModelFromJson(Map<String, dynamic> json) => ParentModel(
      parentId: json['parent_id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      relationship: json['relationship'] as String,
      preferredLanguage: json['preferred_language'] as String,
      timezone: json['timezone'] as String,
      isAdmin: json['is_admin'] as bool,
      isActive: json['is_active'] as bool,
      childIds:
          (json['child_ids'] as List<dynamic>).map((e) => e as String).toList(),
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );

Map<String, dynamic> _$ParentModelToJson(ParentModel instance) =>
    <String, dynamic>{
      'parent_id': instance.parentId,
      'email': instance.email,
      'name': instance.name,
      'relationship': instance.relationship,
      'preferred_language': instance.preferredLanguage,
      'timezone': instance.timezone,
      'is_admin': instance.isAdmin,
      'is_active': instance.isActive,
      'child_ids': instance.childIds,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };
