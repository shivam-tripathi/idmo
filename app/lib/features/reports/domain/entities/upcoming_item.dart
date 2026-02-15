import 'package:equatable/equatable.dart';

class UpcomingItem extends Equatable {
  final String type;
  final String title;
  final String description;
  final DateTime? estimatedDate;
  final int? etaSessions;

  const UpcomingItem({
    required this.type,
    required this.title,
    required this.description,
    this.estimatedDate,
    this.etaSessions,
  });

  @override
  List<Object?> get props => [
        type,
        title,
        description,
        estimatedDate,
        etaSessions,
      ];
}
