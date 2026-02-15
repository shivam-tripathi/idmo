import 'package:equatable/equatable.dart';

class Highlight extends Equatable {
  final String type;
  final String title;
  final String description;
  final String icon;
  final DateTime timestamp;
  final String? relatedId;

  const Highlight({
    required this.type,
    required this.title,
    required this.description,
    required this.icon,
    required this.timestamp,
    this.relatedId,
  });

  @override
  List<Object?> get props => [
        type,
        title,
        description,
        icon,
        timestamp,
        relatedId,
      ];
}
