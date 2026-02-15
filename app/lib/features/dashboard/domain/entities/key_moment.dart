import 'package:equatable/equatable.dart';

class KeyMoment extends Equatable {
  final DateTime timestamp;
  final String type;
  final String description;
  final String evidence;
  final String? context;

  const KeyMoment({
    required this.timestamp,
    required this.type,
    required this.description,
    required this.evidence,
    this.context,
  });

  @override
  List<Object?> get props => [
        timestamp,
        type,
        description,
        evidence,
        context,
      ];
}
