import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../../core/utils/usecase.dart';
import '../../../domain/entities/parent_profile.dart';
import '../../../domain/usecases/get_parent_profile.dart';
import '../../../domain/usecases/update_parent_profile.dart';

part 'profile_settings_event.dart';
part 'profile_settings_state.dart';
part 'profile_settings_bloc.freezed.dart';

class ProfileSettingsBloc
    extends Bloc<ProfileSettingsEvent, ProfileSettingsState> {
  final GetParentProfile getParentProfile;
  final UpdateParentProfile updateParentProfile;

  ProfileSettingsBloc({
    required this.getParentProfile,
    required this.updateParentProfile,
  }) : super(const ProfileSettingsState.initial()) {
    on<_LoadProfile>(_onLoadProfile);
    on<_UpdateProfile>(_onUpdateProfile);
    on<_ResetForm>(_onResetForm);
  }

  Future<void> _onLoadProfile(
    _LoadProfile event,
    Emitter<ProfileSettingsState> emit,
  ) async {
    emit(const ProfileSettingsState.loading());
    final result = await getParentProfile(const NoParams());

    result.fold(
      (failure) {
        if (failure.message.toLowerCase().contains('network') ||
            failure.message.toLowerCase().contains('connection')) {
          emit(const ProfileSettingsState.offline());
        } else {
          emit(ProfileSettingsState.error(message: failure.message));
        }
      },
      (profile) {
        emit(ProfileSettingsState.loaded(profile: profile));
      },
    );
  }

  Future<void> _onUpdateProfile(
    _UpdateProfile event,
    Emitter<ProfileSettingsState> emit,
  ) async {
    emit(const ProfileSettingsState.updating());
    final result = await updateParentProfile(
      UpdateParentProfileParams(profile: event.profile),
    );

    result.fold(
      (failure) {
        if (failure.message.toLowerCase().contains('network') ||
            failure.message.toLowerCase().contains('connection')) {
          emit(const ProfileSettingsState.offline());
        } else {
          emit(ProfileSettingsState.error(message: failure.message));
        }
      },
      (updatedProfile) {
        emit(ProfileSettingsState.success(profile: updatedProfile));
      },
    );
  }

  Future<void> _onResetForm(
    _ResetForm event,
    Emitter<ProfileSettingsState> emit,
  ) async {
    emit(const ProfileSettingsState.initial());
  }
}
