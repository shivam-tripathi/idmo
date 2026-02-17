import 'package:equatable/equatable.dart';

/// Privacy settings entity for managing data collection and retention preferences
class PrivacySettings extends Equatable {
  final String parentId;
  final bool dataCollectionConsent;
  final bool analyticsSharing;
  final int conversationRetentionDays; // 0 = forever, -1 = disabled
  final bool personalizedRecommendations;
  final DateTime updatedAt;

  const PrivacySettings({
    required this.parentId,
    required this.dataCollectionConsent,
    required this.analyticsSharing,
    required this.conversationRetentionDays,
    required this.personalizedRecommendations,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        parentId,
        dataCollectionConsent,
        analyticsSharing,
        conversationRetentionDays,
        personalizedRecommendations,
        updatedAt,
      ];

  PrivacySettings copyWith({
    String? parentId,
    bool? dataCollectionConsent,
    bool? analyticsSharing,
    int? conversationRetentionDays,
    bool? personalizedRecommendations,
    DateTime? updatedAt,
  }) {
    return PrivacySettings(
      parentId: parentId ?? this.parentId,
      dataCollectionConsent:
          dataCollectionConsent ?? this.dataCollectionConsent,
      analyticsSharing: analyticsSharing ?? this.analyticsSharing,
      conversationRetentionDays:
          conversationRetentionDays ?? this.conversationRetentionDays,
      personalizedRecommendations:
          personalizedRecommendations ?? this.personalizedRecommendations,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
