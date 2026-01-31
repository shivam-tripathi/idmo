import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

// General failures
class ServerFailure extends Failure {
  const ServerFailure([String message = 'Server error occurred']) : super(message);
}

class CacheFailure extends Failure {
  const CacheFailure([String message = 'Cache error occurred']) : super(message);
}

class NetworkFailure extends Failure {
  const NetworkFailure([String message = 'Network error occurred']) : super(message);
}

// Domain-specific failures

class ValidationFailure extends Failure {
  const ValidationFailure([String message = 'Validation failed']) : super(message);
}

class ConversationFailure extends Failure {
  const ConversationFailure([String message = 'Conversation operation failed']) : super(message);
}

class ProfileFailure extends Failure {
  const ProfileFailure([String message = 'Profile operation failed']) : super(message);
}

class SkillFailure extends Failure {
  const SkillFailure([String message = 'Skill operation failed']) : super(message);
}

class SafetyFailure extends Failure {
  const SafetyFailure([String message = 'Safety check failed']) : super(message);
}

class StreamFailure extends Failure {
  const StreamFailure([String message = 'Streaming error occurred']) : super(message);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([String message = 'Resource not found']) : super(message);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([String message = 'Unauthorized access']) : super(message);
}
