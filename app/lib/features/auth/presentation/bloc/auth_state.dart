part of 'auth_bloc.dart';

@freezed
class AuthState with _$AuthState {
  /// Initial state - app just started
  const factory AuthState.initial() = _Initial;

  /// Authentication in progress
  const factory AuthState.loading() = _Loading;

  /// Not logged in
  const factory AuthState.unauthenticated() = _Unauthenticated;

  /// Logged in as parent but no children added yet
  const factory AuthState.onboardingRequired({
    required AppUser user,
  }) = _OnboardingRequired;

  /// Logged in and child profiles available
  const factory AuthState.authenticated({
    required AppUser user,
    required List<ChildProfile> children,
    required String selectedChildId,
  }) = _Authenticated;

  /// Error occurred during auth operations
  const factory AuthState.error({
    required String message,
  }) = _Error;
}
