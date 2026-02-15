import 'package:equatable/equatable.dart';

/// Parent entity representing the primary user
class Parent extends Equatable {
  final String parentId;
  final String email;
  final String name;
  final String relationship;
  final String preferredLanguage;
  final String timezone;
  final bool isAdmin;
  final bool isActive;
  final List<String> childIds;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Parent({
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

  @override
  List<Object?> get props => [
        parentId,
        email,
        name,
        relationship,
        preferredLanguage,
        timezone,
        isAdmin,
        isActive,
        childIds,
        createdAt,
        updatedAt,
      ];
}
