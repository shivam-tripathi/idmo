import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/auth_token.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../profile/domain/entities/child_profile.dart';
import 'package:app/core/utils/logger.dart';
import 'package:app/core/api/session_manager.dart';

part 'auth_event.dart';
part 'auth_state.dart';
part 'auth_bloc.freezed.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;
  final SessionManager sessionManager;
  StreamSubscription<SessionEvent>? _sessionSubscription;

  AuthBloc({
    required this.authRepository,
    required this.sessionManager,
  }) : super(const AuthState.initial()) {
    on<_AppStarted>(_onAppStarted);
    on<_Register>(_onRegister);
    on<_Login>(_onLogin);
    on<_GoogleLoginRequested>(_onGoogleLoginRequested);
    on<_Logout>(_onLogout);
    on<_OnboardChild>(_onOnboardChild);
    on<_ChildSelected>(_onChildSelected);
    on<_RefreshProfile>(_onRefreshProfile);

    // Listen for session events (e.g., 401 Unauthorized)
    _sessionSubscription = sessionManager.eventStream.listen((event) {
      if (event == SessionEvent.expired) {
        AppLogger.w('AuthBloc: Session expired event received, logging out');
        add(const AuthEvent.logout());
      }
    });
  }

  @override
  Future<void> close() {
    _sessionSubscription?.cancel();
    return super.close();
  }

  Future<void> _onAppStarted(_AppStarted event, Emitter<AuthState> emit) async {
    emit(const AuthState.loading());
    final parentResult = await authRepository.getCurrentParent();
    
    await parentResult.fold(
      (failure) async {
        emit(const AuthState.unauthenticated());
      },
      (parent) async {
        final childrenResult = await authRepository.getChildren();
        
        await childrenResult.fold(
          (failure) async {
            emit(AuthState.error(message: failure.message));
          },
          (children) async {
            if (children.isEmpty) {
              emit(AuthState.onboardingRequired(
                user: AppUser(parent: parent, token: const AuthToken(accessToken: '', refreshToken: '')) // Tokens are managed internally by interceptor
              ));
            } else {
              final selectedChildIdResult = await authRepository.getSelectedChildId();
              String? selectedId;
              selectedChildIdResult.fold((_) => null, (id) => selectedId = id);
              
              // Default to first child if none selected or if selected not in list
              if (selectedId == null || !children.any((c) => c.id == selectedId)) {
                selectedId = children.first.id;
                await authRepository.setSelectedChildId(selectedId!);
              }

              emit(AuthState.authenticated(
                user: AppUser(parent: parent, token: const AuthToken(accessToken: '', refreshToken: ''), selectedChildId: selectedId),
                children: children,
                selectedChildId: selectedId!,
              ));
            }
          }
        );
      }
    );
  }

  Future<void> _onRegister(_Register event, Emitter<AuthState> emit) async {
    emit(const AuthState.loading());
    final result = await authRepository.register(
      email: event.email,
      password: event.password,
      name: event.name,
    );

    await result.fold(
      (failure) async {
        emit(AuthState.error(message: failure.message));
        // Transition back to unauthenticated state after showing error
        await Future.delayed(const Duration(milliseconds: 100));
        if (!emit.isDone) emit(const AuthState.unauthenticated());
      },
      (token) async {
        final parentResult = await authRepository.getCurrentParent();
        parentResult.fold(
          (failure) {
            emit(AuthState.error(message: failure.message));
            Future.delayed(const Duration(milliseconds: 100)).then((_) {
              if (!emit.isDone) emit(const AuthState.unauthenticated());
            });
          },
          (parent) => emit(AuthState.onboardingRequired(
            user: AppUser(parent: parent, token: token)
          )),
        );
      }
    );
  }

  Future<void> _onLogin(_Login event, Emitter<AuthState> emit) async {
    emit(const AuthState.loading());
    final result = await authRepository.login(
      email: event.email,
      password: event.password,
    );

    await result.fold(
      (failure) async {
        emit(AuthState.error(message: failure.message));
        // Transition back to unauthenticated state after showing error
        await Future.delayed(const Duration(milliseconds: 100));
        if (!emit.isDone) emit(const AuthState.unauthenticated());
      },
      (token) async {
        add(const AuthEvent.appStarted());
      }
    );
  }

  Future<void> _onGoogleLoginRequested(_GoogleLoginRequested event, Emitter<AuthState> emit) async {
    emit(const AuthState.loading());
    final result = await authRepository.loginWithGoogle();

    await result.fold(
      (failure) async {
        emit(AuthState.error(message: failure.message));
        // Transition back to unauthenticated state after showing error
        await Future.delayed(const Duration(milliseconds: 100));
        if (!emit.isDone) emit(const AuthState.unauthenticated());
      },
      (token) async {
        add(const AuthEvent.appStarted());
      }
    );
  }

  Future<void> _onLogout(_Logout event, Emitter<AuthState> emit) async {
    emit(const AuthState.loading());
    await authRepository.logout();
    emit(const AuthState.unauthenticated());
  }

  Future<void> _onOnboardChild(_OnboardChild event, Emitter<AuthState> emit) async {
    final currentState = state;
    if (currentState is! _OnboardingRequired && currentState is! _Authenticated) return;
    
    emit(const AuthState.loading());
    final result = await authRepository.createChild(
      childId: event.childId,
      name: event.name,
      age: event.age,
      interests: event.interests,
    );

    await result.fold(
      (failure) async {
        emit(AuthState.error(message: failure.message));
        // Transition back to unauthenticated state after showing error
        await Future.delayed(const Duration(milliseconds: 100));
        if (!emit.isDone) emit(const AuthState.unauthenticated());
      },
      (childId) async {
        await authRepository.setSelectedChildId(childId);
        add(const AuthEvent.appStarted());
      }
    );
  }

  Future<void> _onChildSelected(_ChildSelected event, Emitter<AuthState> emit) async {
    final currentState = state;
    if (currentState is! _Authenticated) return;

    await authRepository.setSelectedChildId(event.childId);
    emit(currentState.copyWith(selectedChildId: event.childId));
  }

  Future<void> _onRefreshProfile(_RefreshProfile event, Emitter<AuthState> emit) async {
    final currentState = state;
    if (currentState is! _Authenticated && currentState is! _OnboardingRequired) return;
    
    add(const AuthEvent.appStarted());
  }
}
