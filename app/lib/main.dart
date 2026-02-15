import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/utils/bloc_observer.dart';
import 'core/utils/logger.dart';
import 'injection_container.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'core/navigation/app_router.dart';
import 'core/providers/app_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set up BlocObserver
  Bloc.observer = SimpleBlocObserver();

  AppLogger.i('App starting...');

  try {
    // Initialize dependency injection
    await initDependencies();
    AppLogger.i('Dependencies initialized successfully');
  } catch (e, stackTrace) {
    AppLogger.e('Failed to initialize dependencies', e, stackTrace);
  }

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  late final AuthBloc _authBloc;
  late final AuthNavigationState _authNavigationState;
  late final GoRouter router;

  @override
  void initState() {
    super.initState();
    _authBloc = sl<AuthBloc>()..add(const AuthEvent.appStarted());
    _authNavigationState = AuthNavigationState();
    router = AppRouter.createRouter(authState: _authNavigationState);
  }

  @override
  void dispose() {
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthBloc>.value(
      value: _authBloc,
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, authState) {
          authState.when(
            initial: () {
              const authProviderState = AuthProviderState.loading();
              ref.read(authStateProvider.notifier).state = authProviderState;
              _authNavigationState.update(
                isAuthenticated: authProviderState.isAuthenticated,
                needsOnboarding: authProviderState.needsOnboarding,
              );
            },
            loading: () {
              const authProviderState = AuthProviderState.loading();
              ref.read(authStateProvider.notifier).state = authProviderState;
              _authNavigationState.update(
                isAuthenticated: authProviderState.isAuthenticated,
                needsOnboarding: authProviderState.needsOnboarding,
              );
            },
            unauthenticated: () {
              const authProviderState = AuthProviderState.unauthenticated();
              ref.read(authStateProvider.notifier).state = authProviderState;
              _authNavigationState.update(
                isAuthenticated: authProviderState.isAuthenticated,
                needsOnboarding: authProviderState.needsOnboarding,
              );
            },
            onboardingRequired: (user) {
              final authProviderState =
                  AuthProviderState.onboarding(userId: user.parent.parentId);
              ref.read(authStateProvider.notifier).state = authProviderState;
              _authNavigationState.update(
                isAuthenticated: authProviderState.isAuthenticated,
                needsOnboarding: authProviderState.needsOnboarding,
                user: user,
              );
            },
            authenticated: (user, children, selectedChildId) {
              final authProviderState =
                  AuthProviderState.authenticated(userId: user.parent.parentId);
              ref.read(authStateProvider.notifier).state = authProviderState;
              _authNavigationState.update(
                isAuthenticated: authProviderState.isAuthenticated,
                needsOnboarding: authProviderState.needsOnboarding,
              );

              if (children.isNotEmpty) {
                final isValidSelection =
                    selectedChildId.isNotEmpty &&
                    children.any((child) => child.id == selectedChildId);
                ref.read(currentChildProvider.notifier).state =
                    isValidSelection ? selectedChildId : children.first.id;
              }
            },
            error: (message) {
              const authProviderState = AuthProviderState.unauthenticated();
              ref.read(authStateProvider.notifier).state = authProviderState;
              _authNavigationState.update(
                isAuthenticated: authProviderState.isAuthenticated,
                needsOnboarding: authProviderState.needsOnboarding,
              );
            },
          );
        },
        child: MaterialApp.router(
          title: 'IDMO Adventure',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple,
              brightness: Brightness.light,
            ),
            useMaterial3: true,
            textTheme: GoogleFonts.fredokaTextTheme(),
          ),
          routerConfig: router,
        ),
      ),
    );
  }
}
