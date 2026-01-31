import 'package:equatable/equatable.dart';

/// Safety flags for content monitoring
class SafetyFlags extends Equatable {
  final bool containsPii;
  final bool requiresParentNotification;
  final bool inappropriateContent;
  final bool redirectNeeded;
  final String severity;

  const SafetyFlags({
    required this.containsPii,
    required this.requiresParentNotification,
    required this.inappropriateContent,
    required this.redirectNeeded,
    required this.severity,
  });

  const SafetyFlags.safe()
      : containsPii = false,
        requiresParentNotification = false,
        inappropriateContent = false,
        redirectNeeded = false,
        severity = 'none';

  @override
  List<Object?> get props => [
        containsPii,
        requiresParentNotification,
        inappropriateContent,
        redirectNeeded,
        severity,
      ];
}
