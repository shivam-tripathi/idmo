import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_event.freezed.dart';

@freezed
class AuthEvent with _$AuthEvent {
  /// Check for existing session on startup
  const factory AuthEvent.appStarted() = _AppStarted;

  /// Register a new parent
  const factory AuthEvent.register({
    required String email,
    required String password,
    required String name,
  }) = _Register;

  /// Login with credentials
  const factory AuthEvent.login({
    required String email,
    required String password,
  }) = _Login;

  /// Login with Google SSO
  const factory AuthEvent.googleLoginRequested() = _GoogleLoginRequested;

  /// Logout and clear session
  const factory AuthEvent.logout() = _Logout;

  /// Create a first child profile during onboarding
  const factory AuthEvent.onboardChild({
    required String childId,
    required String name,
    required int age,
    required List<String> interests,
  }) = _OnboardChild;

  /// Select/switch to a different child profile
  const factory AuthEvent.childSelected({
    required String childId,
  }) = _ChildSelected;

  /// Refresh the current parent profile and child list
  const factory AuthEvent.refreshProfile() = _RefreshProfile;
}
