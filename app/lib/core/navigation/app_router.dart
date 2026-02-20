import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../injection_container.dart';
import '../../features/characters/presentation/bloc/character_bloc.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/onboarding_page.dart';
import '../widgets/parent_shell.dart';
import '../../features/auth/domain/entities/app_user.dart';
import '../providers/app_providers.dart';

// Dashboard / Home
import '../../features/dashboard/presentation/screens/daily_feed_screen.dart';
import '../../features/dashboard/presentation/screens/highlights_screen.dart';
import '../../features/dashboard/presentation/screens/session_detail_screen.dart';

// Analytics / Progress
import '../../features/analytics/presentation/screens/skills_overview_screen.dart';
import '../../features/analytics/presentation/screens/skill_detail_screen.dart';
import '../../features/analytics/presentation/screens/track_detail_screen.dart';
import '../../features/analytics/presentation/screens/misconception_detail_screen.dart';
import '../../features/analytics/presentation/screens/tracks_progress_screen.dart';

// Reports
import '../../features/reports/presentation/screens/weekly_report_screen.dart';
import '../../features/reports/presentation/screens/reports_history_screen.dart';

// Notifications
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/notifications/presentation/screens/notification_preferences_screen.dart';
import '../../features/notifications/presentation/screens/settings_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';

// Characters / Adventure
import '../../features/tracks/presentation/pages/track_selection_page.dart';
import '../../features/characters/presentation/pages/character_selection_page.dart';
import '../../features/conversation/presentation/pages/chat_page.dart';
import '../../features/characters/domain/entities/character.dart';

/// GoRouter configuration for the app
class AppRouter {
  /// Private constructor to prevent instantiation
  AppRouter._();

  /// Route paths
  static const String login = '/login';
  static const String register = '/register';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String sessionDetail = '/home/session/:id';
  static const String highlights = '/home/highlights';
  static const String progress = '/progress';
  static const String skillDetail = '/progress/skills/:id';
  static const String trackDetail = '/progress/tracks/:id';
  static const String misconceptionDetail = '/progress/misconceptions/:id';
  static const String tracks = '/tracks';
  static const String reports = '/reports';
  static const String reportsHistory = '/reports/history';
  static const String notifications = '/notifications';
  static const String settings = '/settings';
  static const String notificationSettings = '/settings/notifications';
  static const String profile = '/settings/profile';
  static const String trackSelection = '/adventure/tracks';
  static const String characterSelection = '/adventure/characters';
  static const String chat = '/adventure/chat';

  /// Mutable auth state used by GoRouter redirects and onboarding route context.
  static final AuthNavigationState defaultAuthState = AuthNavigationState();

  /// Create router configuration
  static GoRouter createRouter({
    AuthNavigationState? authState,
  }) {
    final navState = authState ?? defaultAuthState;
    return GoRouter(
      initialLocation: home,
      debugLogDiagnostics: true,
      refreshListenable: navState,
      redirect: (context, state) {
        final isLoginRoute = state.matchedLocation == login;
        final isOnboardingRoute = state.matchedLocation == onboarding;

        // Not authenticated - redirect to login
        if (!navState.isAuthenticated && !isLoginRoute) {
          return login;
        }

        // Authenticated but needs onboarding
        if (navState.isAuthenticated &&
            navState.needsOnboarding &&
            !isOnboardingRoute) {
          return onboarding;
        }

        // Authenticated and onboarded - don't stay on login/onboarding
        if (navState.isAuthenticated &&
            !navState.needsOnboarding &&
            (isLoginRoute || isOnboardingRoute)) {
          return home;
        }

        return null; // No redirect needed
      },
      routes: [
        // Auth Routes
        GoRoute(
          path: login,
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: register,
          builder: (context, state) => const RegisterPage(),
        ),
        GoRoute(
          path: onboarding,
          builder: (context, state) {
            // User should be passed through extra
            final onboardingUser = (state.extra as AppUser?) ?? navState.user;
            if (onboardingUser == null) {
              // Fallback - shouldn't happen
              return const LoginPage();
            }
            return OnboardingPage(user: onboardingUser);
          },
        ),

        // Main App Shell with Bottom Navigation
        ShellRoute(
          builder: (context, state, child) {
            return ParentShell(child: child);
          },
          routes: [
            // Home Tab Routes
            GoRoute(
              path: home,
              builder: (context, state) {
                return Consumer(
                  builder: (context, ref, child) {
                    final childId = ref.watch(currentChildProvider);
                    if (childId == null) {
                      return const Scaffold(
                          body: Center(child: Text('No child selected')));
                    }
                    return DailyFeedScreen(childId: childId);
                  },
                );
              },
              routes: [
                GoRoute(
                  path: 'session/:id',
                  builder: (context, state) {
                    final sessionId = state.pathParameters['id']!;
                    return Consumer(
                      builder: (context, ref, child) {
                        final childId = ref.watch(currentChildProvider);
                        if (childId == null) return const SizedBox.shrink();
                        return SessionDetailScreen(
                          childId: childId,
                          sessionId: sessionId,
                        );
                      },
                    );
                  },
                ),
                GoRoute(
                  path: 'highlights',
                  builder: (context, state) {
                    return Consumer(
                      builder: (context, ref, child) {
                        final childId = ref.watch(currentChildProvider);
                        if (childId == null) return const SizedBox.shrink();
                        return HighlightsScreen(childId: childId);
                      },
                    );
                  },
                ),
              ],
            ),

            // Progress Tab Routes
            GoRoute(
              path: progress,
              builder: (context, state) {
                return Consumer(
                  builder: (context, ref, child) {
                    final childId = ref.watch(currentChildProvider);
                    if (childId == null) return const SizedBox.shrink();
                    return SkillsOverviewScreen(childId: childId);
                  },
                );
              },
              routes: [
                GoRoute(
                  path: 'skills/:id',
                  builder: (context, state) {
                    final skillId = state.pathParameters['id']!;
                    return Consumer(
                      builder: (context, ref, child) {
                        final childId = ref.watch(currentChildProvider);
                        if (childId == null) return const SizedBox.shrink();
                        return SkillDetailScreen(
                          childId: childId,
                          skillId: skillId,
                        );
                      },
                    );
                  },
                ),
                GoRoute(
                  path: 'tracks/:id',
                  builder: (context, state) {
                    final assignmentId = state.pathParameters['id']!;
                    return Consumer(
                      builder: (context, ref, child) {
                        final childId = ref.watch(currentChildProvider);
                        if (childId == null) return const SizedBox.shrink();
                        return TrackDetailScreen(
                          childId: childId,
                          assignmentId: assignmentId,
                        );
                      },
                    );
                  },
                ),
                GoRoute(
                  path: 'misconceptions/:id',
                  builder: (context, state) {
                    final misconceptionId = state.pathParameters['id']!;
                    return Consumer(
                      builder: (context, ref, child) {
                        final childId = ref.watch(currentChildProvider);
                        if (childId == null) return const SizedBox.shrink();
                        return MisconceptionDetailScreen(
                          childId: childId,
                          misconceptionId: misconceptionId,
                        );
                      },
                    );
                  },
                ),
              ],
            ),

            // Tracks Tab Routes
            GoRoute(
              path: tracks,
              builder: (context, state) {
                return Consumer(
                  builder: (context, ref, child) {
                    final childId = ref.watch(currentChildProvider);
                    if (childId == null) return const SizedBox.shrink();
                    return TracksProgressScreen(childId: childId);
                  },
                );
              },
            ),

            // Settings Tab Routes
            GoRoute(
              path: settings,
              builder: (context, state) {
                return Consumer(
                  builder: (context, ref, child) {
                    final user = ref.watch(authStateProvider).userId;
                    if (user == null) return const SizedBox.shrink();
                    return SettingsScreen(parentId: user);
                  },
                );
              },
              routes: [
                GoRoute(
                  path: 'notifications',
                  builder: (context, state) {
                    return Consumer(
                      builder: (context, ref, child) {
                        final user = ref.watch(authStateProvider).userId;
                        if (user == null) return const SizedBox.shrink();
                        return NotificationPreferencesScreen(parentId: user);
                      },
                    );
                  },
                ),
                GoRoute(
                  path: 'profile',
                  builder: (context, state) {
                    return Consumer(
                      builder: (context, ref, child) {
                        final childId = ref.watch(currentChildProvider);
                        if (childId == null) return const SizedBox.shrink();
                        return ProfileScreen(childId: childId);
                      },
                    );
                  },
                ),
              ],
            ),

            // Additional Routes (accessible from anywhere)
            GoRoute(
              path: reports,
              builder: (context, state) {
                final week = state.uri.queryParameters['week'];
                return Consumer(
                  builder: (context, ref, child) {
                    final childId = ref.watch(currentChildProvider);
                    if (childId == null) return const SizedBox.shrink();
                    return WeeklyReportScreen(
                      childId: childId,
                      initialWeek: week,
                    );
                  },
                );
              },
              routes: [
                GoRoute(
                  path: 'history',
                  builder: (context, state) {
                    return Consumer(
                      builder: (context, ref, child) {
                        final childId = ref.watch(currentChildProvider);
                        if (childId == null) return const SizedBox.shrink();
                        return ReportsHistoryScreen(childId: childId);
                      },
                    );
                  },
                ),
              ],
            ),
            GoRoute(
              path: notifications,
              builder: (context, state) {
                return Consumer(
                  builder: (context, ref, child) {
                    final user = ref.watch(authStateProvider).userId;
                    if (user == null) return const SizedBox.shrink();
                    return NotificationsScreen(parentId: user);
                  },
                );
              },
            ),

          ],
        ),
        // Adventure / Immersive Experience (outside shell for full-screen)
        // Track Selection (Step 1)
        GoRoute(
          path: trackSelection,
          builder: (context, state) {
            return Consumer(
              builder: (context, ref, child) {
                final childId = ref.watch(currentChildProvider);
                if (childId == null) return const SizedBox.shrink();
                // TODO: Get child's age from profile for filtering
                return TrackSelectionPage(childId: childId);
              },
            );
          },
        ),
        // Character Selection (Step 2) - receives trackId
        GoRoute(
          path: characterSelection,
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>?;
            final childId = extra?['childId'] as String?;
            final trackId = extra?['trackId'] as String?;

            return Consumer(
              builder: (context, ref, child) {
                final cid = childId ?? ref.watch(currentChildProvider);
                if (cid == null) return const SizedBox.shrink();
                return BlocProvider(
                  create: (context) => sl<CharacterBloc>(),
                  child: CharacterSelectionPage(
                    childId: cid,
                    trackId: trackId,
                  ),
                );
              },
            );
          },
        ),
        GoRoute(
          path: chat,
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>?;
            final character = extra?['character'] as Character?;
            final childId = extra?['childId'] as String?;
            final sessionId = extra?['sessionId'] as String?;
            final trackId = extra?['trackId'] as String?;

            if (character == null || childId == null) {
              // Fallback if data is missing
              return Consumer(
                builder: (context, ref, child) {
                  final cid = childId ?? ref.watch(currentChildProvider);
                  if (cid == null) {
                    return const Scaffold(
                      body: Center(child: Text('Error: No child selected')),
                    );
                  }
                  return BlocProvider(
                    create: (context) => sl<CharacterBloc>(),
                    child: CharacterSelectionPage(childId: cid),
                  );
                },
              );
            }

            return ChatPage(
              childId: childId,
              character: character,
              existingSessionId: sessionId,
              trackId: trackId,
            );
          },
        ),
      ],
      errorBuilder: (context, state) => _ErrorPage(error: state.error),
    );
  }
}

class AuthNavigationState extends ChangeNotifier {
  bool isAuthenticated = false;
  bool needsOnboarding = false;
  AppUser? user;

  void update({
    required bool isAuthenticated,
    required bool needsOnboarding,
    AppUser? user,
  }) {
    this.isAuthenticated = isAuthenticated;
    this.needsOnboarding = needsOnboarding;
    this.user = user;
    notifyListeners();
  }
}

class _ErrorPage extends StatelessWidget {
  final Exception? error;

  const _ErrorPage({this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, size: 80, color: Colors.red),
            const SizedBox(height: 16),
            const Text('Page Not Found'),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: const TextStyle(fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRouter.home),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    );
  }
}
