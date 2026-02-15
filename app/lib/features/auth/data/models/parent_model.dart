import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/parent.dart';

part 'parent_model.g.dart';

@JsonSerializable()
class ParentModel {
  @JsonKey(name: 'parent_id')
  final String parentId;
  final String email;
  final String name;
  final String relationship;
  @JsonKey(name: 'preferred_language')
  final String preferredLanguage;
  final String timezone;
  @JsonKey(name: 'is_admin')
  final bool isAdmin;
  @JsonKey(name: 'is_active')
  final bool isActive;
  @JsonKey(name: 'child_ids')
  final List<String> childIds;
  @JsonKey(name: 'created_at')
  final String createdAt;
  @JsonKey(name: 'updated_at')
  final String updatedAt;

  const ParentModel({
    required this.parentId,
    required this.email,
    required this.name,
    required this.relationship,
    required this.preferredLanguage,
    required this.timezone,
    required this.isAdmin,
    required this.isActive,
    required this.childIds,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ParentModel.fromJson(Map<String, dynamic> json) =>
      _$ParentModelFromJson(json);

  Map<String, dynamic> toJson() => _$ParentModelToJson(this);

  Parent toDomain() {
    return Parent(
      parentId: parentId,
      email: email,
      name: name,
      relationship: relationship,
      preferredLanguage: preferredLanguage,
      timezone: timezone,
      isAdmin: isAdmin,
      isActive: isActive,
      childIds: childIds,
      createdAt: DateTime.parse(createdAt),
      updatedAt: DateTime.parse(updatedAt),
    );
  }

  factory ParentModel.fromDomain(Parent parent) {
    return ParentModel(
      parentId: parent.parentId,
      email: parent.email,
      name: parent.name,
      relationship: parent.relationship,
      preferredLanguage: parent.preferredLanguage,
      timezone: parent.timezone,
      isAdmin: parent.isAdmin,
      isActive: parent.isActive,
      childIds: parent.childIds,
      createdAt: parent.createdAt.toIso8601String(),
      updatedAt: parent.updatedAt.toIso8601String(),
    );
  }
}
