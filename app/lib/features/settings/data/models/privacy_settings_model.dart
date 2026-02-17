import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/privacy_settings.dart';

part 'privacy_settings_model.g.dart';

@JsonSerializable()
class PrivacySettingsModel {
  @JsonKey(name: 'parent_id')
  final String parentId;
  @JsonKey(name: 'data_collection_consent')
  final bool dataCollectionConsent;
  @JsonKey(name: 'analytics_sharing')
  final bool analyticsSharing;
  @JsonKey(name: 'conversation_retention_days')
  final int conversationRetentionDays; // 0 = forever, -1 = disabled
  @JsonKey(name: 'personalized_recommendations')
  final bool personalizedRecommendations;
  @JsonKey(name: 'updated_at')
  final String updatedAt;

  const PrivacySettingsModel({
    required this.parentId,
    required this.dataCollectionConsent,
    required this.analyticsSharing,
    required this.conversationRetentionDays,
    required this.personalizedRecommendations,
    required this.updatedAt,
  });

  factory PrivacySettingsModel.fromJson(Map<String, dynamic> json) =>
      _$PrivacySettingsModelFromJson(json);

  Map<String, dynamic> toJson() => _$PrivacySettingsModelToJson(this);

  /// Convert to domain entity
  PrivacySettings toDomain() {
    return PrivacySettings(
      parentId: parentId,
      dataCollectionConsent: dataCollectionConsent,
      analyticsSharing: analyticsSharing,
      conversationRetentionDays: conversationRetentionDays,
      personalizedRecommendations: personalizedRecommendations,
      updatedAt: DateTime.parse(updatedAt),
    );
  }

  /// Convert from domain entity
  factory PrivacySettingsModel.fromDomain(PrivacySettings settings) {
    return PrivacySettingsModel(
      parentId: settings.parentId,
      dataCollectionConsent: settings.dataCollectionConsent,
      analyticsSharing: settings.analyticsSharing,
      conversationRetentionDays: settings.conversationRetentionDays,
      personalizedRecommendations: settings.personalizedRecommendations,
      updatedAt: settings.updatedAt.toIso8601String(),
    );
  }
}
