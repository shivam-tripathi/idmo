import 'package:equatable/equatable.dart';

class Win extends Equatable {
  final String type;
  final String title;
  final String description;
  final String icon;
  final DateTime date;

  const Win({
    required this.type,
    required this.title,
    required this.description,
    required this.icon,
    required this.date,
  });

  @override
  List<Object?> get props => [
        type,
        title,
        description,
        icon,
        date,
      ];
}
