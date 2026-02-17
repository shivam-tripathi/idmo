// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parent_profile_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ParentProfileModel _$ParentProfileModelFromJson(Map<String, dynamic> json) =>
    ParentProfileModel(
      parentId: json['parent_id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      relationship: json['relationship'] as String,
      preferredLanguage: json['preferred_language'] as String,
      timezone: json['timezone'] as String,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );

Map<String, dynamic> _$ParentProfileModelToJson(ParentProfileModel instance) =>
    <String, dynamic>{
      'parent_id': instance.parentId,
      'email': instance.email,
      'name': instance.name,
      'relationship': instance.relationship,
      'preferred_language': instance.preferredLanguage,
      'timezone': instance.timezone,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };
