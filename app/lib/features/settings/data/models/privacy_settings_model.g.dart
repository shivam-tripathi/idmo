// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'privacy_settings_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PrivacySettingsModel _$PrivacySettingsModelFromJson(
        Map<String, dynamic> json) =>
    PrivacySettingsModel(
      parentId: json['parent_id'] as String,
      dataCollectionConsent: json['data_collection_consent'] as bool,
      analyticsSharing: json['analytics_sharing'] as bool,
      conversationRetentionDays:
          (json['conversation_retention_days'] as num).toInt(),
      personalizedRecommendations: json['personalized_recommendations'] as bool,
      updatedAt: json['updated_at'] as String,
    );

Map<String, dynamic> _$PrivacySettingsModelToJson(
        PrivacySettingsModel instance) =>
    <String, dynamic>{
      'parent_id': instance.parentId,
      'data_collection_consent': instance.dataCollectionConsent,
      'analytics_sharing': instance.analyticsSharing,
      'conversation_retention_days': instance.conversationRetentionDays,
      'personalized_recommendations': instance.personalizedRecommendations,
      'updated_at': instance.updatedAt,
    };
