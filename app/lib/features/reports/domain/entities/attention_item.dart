import 'package:equatable/equatable.dart';

class AttentionItem extends Equatable {
  final String type;
  final String title;
  final String description;
  final String severity;
  final String? relatedId;
  final String? actionUrl;

  const AttentionItem({
    required this.type,
    required this.title,
    required this.description,
    required this.severity,
    this.relatedId,
    this.actionUrl,
  });

  @override
  List<Object?> get props => [
        type,
        title,
        description,
        severity,
        relatedId,
        actionUrl,
      ];
}
