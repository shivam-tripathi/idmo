import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/parent_profile.dart';

part 'parent_profile_model.g.dart';

@JsonSerializable()
class ParentProfileModel {
  @JsonKey(name: 'parent_id')
  final String parentId;
  final String email;
  final String name;
  final String relationship;
  @JsonKey(name: 'preferred_language')
  final String preferredLanguage;
  final String timezone;
  @JsonKey(name: 'created_at')
  final String createdAt;
  @JsonKey(name: 'updated_at')
  final String updatedAt;

  const ParentProfileModel({
    required this.parentId,
    required this.email,
    required this.name,
    required this.relationship,
    required this.preferredLanguage,
    required this.timezone,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ParentProfileModel.fromJson(Map<String, dynamic> json) =>
      _$ParentProfileModelFromJson(json);

  Map<String, dynamic> toJson() => _$ParentProfileModelToJson(this);

  /// Convert to domain entity
  ParentProfile toDomain() {
    return ParentProfile(
      parentId: parentId,
      email: email,
      name: name,
      relationship: relationship,
      preferredLanguage: preferredLanguage,
      timezone: timezone,
      createdAt: DateTime.parse(createdAt),
      updatedAt: DateTime.parse(updatedAt),
    );
  }

  /// Convert from domain entity
  factory ParentProfileModel.fromDomain(ParentProfile profile) {
    return ParentProfileModel(
      parentId: profile.parentId,
      email: profile.email,
      name: profile.name,
      relationship: profile.relationship,
      preferredLanguage: profile.preferredLanguage,
      timezone: profile.timezone,
      createdAt: profile.createdAt.toIso8601String(),
      updatedAt: profile.updatedAt.toIso8601String(),
    );
  }
}
