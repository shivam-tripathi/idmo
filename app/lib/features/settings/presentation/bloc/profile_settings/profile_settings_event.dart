part of 'profile_settings_bloc.dart';

@freezed
class ProfileSettingsEvent with _$ProfileSettingsEvent {
  /// Load the parent profile
  const factory ProfileSettingsEvent.loadProfile() = _LoadProfile;

  /// Update the parent profile
  const factory ProfileSettingsEvent.updateProfile({
    required ParentProfile profile,
  }) = _UpdateProfile;

  /// Reset the form to initial state
  const factory ProfileSettingsEvent.resetForm() = _ResetForm;
}
