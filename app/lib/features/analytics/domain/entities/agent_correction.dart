import 'package:equatable/equatable.dart';

class AgentCorrection extends Equatable {
  final String approach;
  final String explanation;
  final double? effectiveness;

  const AgentCorrection({
    required this.approach,
    required this.explanation,
    this.effectiveness,
  });

  @override
  List<Object?> get props => [approach, explanation, effectiveness];
}
