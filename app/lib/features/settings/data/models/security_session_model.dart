import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/security_session.dart';

part 'security_session_model.g.dart';

@JsonSerializable()
class SecuritySessionModel {
  @JsonKey(name: 'session_id')
  final String sessionId;
  @JsonKey(name: 'device_info')
  final String deviceInfo;
  @JsonKey(name: 'ip_address')
  final String ipAddress;
  @JsonKey(name: 'last_active')
  final String lastActive;
  @JsonKey(name: 'is_current')
  final bool isCurrent;

  const SecuritySessionModel({
    required this.sessionId,
    required this.deviceInfo,
    required this.ipAddress,
    required this.lastActive,
    required this.isCurrent,
  });

  factory SecuritySessionModel.fromJson(Map<String, dynamic> json) =>
      _$SecuritySessionModelFromJson(json);

  Map<String, dynamic> toJson() => _$SecuritySessionModelToJson(this);

  /// Convert to domain entity
  SecuritySession toDomain() {
    return SecuritySession(
      sessionId: sessionId,
      deviceInfo: deviceInfo,
      ipAddress: ipAddress,
      lastActive: DateTime.parse(lastActive),
      isCurrent: isCurrent,
    );
  }

  /// Convert from domain entity
  factory SecuritySessionModel.fromDomain(SecuritySession session) {
    return SecuritySessionModel(
      sessionId: session.sessionId,
      deviceInfo: session.deviceInfo,
      ipAddress: session.ipAddress,
      lastActive: session.lastActive.toIso8601String(),
      isCurrent: session.isCurrent,
    );
  }
}
