import 'package:equatable/equatable.dart';

/// Security session entity representing an active login session
class SecuritySession extends Equatable {
  final String sessionId;
  final String deviceInfo;
  final String ipAddress;
  final DateTime lastActive;
  final bool isCurrent;

  const SecuritySession({
    required this.sessionId,
    required this.deviceInfo,
    required this.ipAddress,
    required this.lastActive,
    required this.isCurrent,
  });

  @override
  List<Object?> get props => [
        sessionId,
        deviceInfo,
        ipAddress,
        lastActive,
        isCurrent,
      ];

  SecuritySession copyWith({
    String? sessionId,
    String? deviceInfo,
    String? ipAddress,
    DateTime? lastActive,
    bool? isCurrent,
  }) {
    return SecuritySession(
      sessionId: sessionId ?? this.sessionId,
      deviceInfo: deviceInfo ?? this.deviceInfo,
      ipAddress: ipAddress ?? this.ipAddress,
      lastActive: lastActive ?? this.lastActive,
      isCurrent: isCurrent ?? this.isCurrent,
    );
  }
}
