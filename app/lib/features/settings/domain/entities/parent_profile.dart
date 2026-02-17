import 'package:equatable/equatable.dart';

/// Parent profile entity for settings management
class ParentProfile extends Equatable {
  final String parentId;
  final String email;
  final String name;
  final String relationship;
  final String preferredLanguage;
  final String timezone;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ParentProfile({
    required this.parentId,
    required this.email,
    required this.name,
    required this.relationship,
    required this.preferredLanguage,
    required this.timezone,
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
        createdAt,
        updatedAt,
      ];

  ParentProfile copyWith({
    String? parentId,
    String? email,
    String? name,
    String? relationship,
    String? preferredLanguage,
    String? timezone,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ParentProfile(
      parentId: parentId ?? this.parentId,
      email: email ?? this.email,
      name: name ?? this.name,
      relationship: relationship ?? this.relationship,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      timezone: timezone ?? this.timezone,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
