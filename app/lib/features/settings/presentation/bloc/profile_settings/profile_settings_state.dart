part of 'profile_settings_bloc.dart';

@freezed
class ProfileSettingsState with _$ProfileSettingsState {
  /// Initial state - no profile loaded yet
  const factory ProfileSettingsState.initial() = _Initial;

  /// Loading profile data
  const factory ProfileSettingsState.loading() = _Loading;

  /// Profile loaded successfully
  const factory ProfileSettingsState.loaded({
    required ParentProfile profile,
  }) = _Loaded;

  /// Updating profile in progress
  const factory ProfileSettingsState.updating() = _Updating;

  /// Profile updated successfully
  const factory ProfileSettingsState.success({
    required ParentProfile profile,
  }) = _Success;

  /// Error occurred during profile operations
  const factory ProfileSettingsState.error({
    required String message,
  }) = _Error;

  /// Offline - no network connection
  const factory ProfileSettingsState.offline() = _Offline;
}
