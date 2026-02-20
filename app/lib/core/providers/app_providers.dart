import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/profile/domain/entities/child_profile.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/skills/domain/repositories/skill_repository.dart';
import '../../features/conversation/domain/repositories/conversation_repository.dart';
import '../../features/characters/domain/repositories/character_repository.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/notifications/domain/repositories/notifications_repository.dart';
import '../../features/dashboard/domain/repositories/dashboard_repository.dart';
import '../../features/analytics/domain/repositories/analytics_repository.dart';
import '../../features/reports/domain/repositories/reports_repository.dart';
import '../../core/api/api_client.dart';
import '../../injection_container.dart';

/// Provider for API Client
final apiClientProvider = Provider<ApiClient>((ref) {
  return sl<ApiClient>();
});

/// Provider for Auth Repository
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return sl<AuthRepository>();
});

/// Provider for Profile Repository
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return sl<ProfileRepository>();
});

/// Provider for Skill Repository
final skillRepositoryProvider = Provider<SkillRepository>((ref) {
  return sl<SkillRepository>();
});

/// Provider for Conversation Repository
final conversationRepositoryProvider = Provider<ConversationRepository>((ref) {
  return sl<ConversationRepository>();
});

/// Provider for Character Repository
final characterRepositoryProvider = Provider<CharacterRepository>((ref) {
  return sl<CharacterRepository>();
});

/// Provider for Notifications Repository
final notificationsRepositoryProvider =
    Provider<NotificationsRepository>((ref) {
  return sl<NotificationsRepository>();
});

/// Provider for Dashboard Repository
final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return sl<DashboardRepository>();
});

/// Provider for Analytics Repository
final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  return sl<AnalyticsRepository>();
});

/// Provider for Reports Repository
final reportsRepositoryProvider = Provider<ReportsRepository>((ref) {
  return sl<ReportsRepository>();
});

/// State provider for the currently selected child ID
final currentChildProvider = StateProvider<String?>((ref) {
  return null;
});

/// Future provider for the list of children
final childrenListProvider = FutureProvider<List<ChildProfile>>((ref) async {
  final repository = ref.watch(authRepositoryProvider);

  // Load children from auth repository
  final result = await repository.getChildren();

  return result.fold(
    (failure) {
      // Return empty list on failure
      // In a production app, you might want to throw an error here
      return <ChildProfile>[];
    },
    (children) {
      // Set default child if none selected and children exist
      if (children.isNotEmpty && ref.read(currentChildProvider) == null) {
        // Use microtask to avoid updating state during build
        Future.microtask(() {
          ref.read(currentChildProvider.notifier).state = children.first.id;
        });
      }
      return children;
    },
  );
});

/// Provider for the currently selected child
final selectedChildProvider = Provider<ChildProfile?>((ref) {
  final currentChildId = ref.watch(currentChildProvider);
  final childrenAsync = ref.watch(childrenListProvider);

  return childrenAsync.when(
    data: (children) {
      if (children.isEmpty) {
        return null;
      }

      if (currentChildId == null) {
        return children.first;
      }

      try {
        return children.firstWhere((child) => child.id == currentChildId);
      } catch (e) {
        return children.first;
      }
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

/// Provider for authentication state
/// This wraps the AuthBloc to work with Riverpod
final authStateProvider = StateProvider<AuthProviderState>((ref) {
  return const AuthProviderState.loading();
});

/// Auth state for Riverpod
class AuthProviderState {
  final bool isAuthenticated;
  final bool needsOnboarding;
  final String? userId;

  const AuthProviderState._({
    required this.isAuthenticated,
    required this.needsOnboarding,
    this.userId,
  });

  const AuthProviderState.loading()
      : isAuthenticated = false,
        needsOnboarding = false,
        userId = null;

  const AuthProviderState.unauthenticated()
      : isAuthenticated = false,
        needsOnboarding = false,
        userId = null;

  const AuthProviderState.authenticated({
    required this.userId,
  })  : isAuthenticated = true,
        needsOnboarding = false;

  const AuthProviderState.onboarding({
    required this.userId,
  })  : isAuthenticated = true,
        needsOnboarding = true;
}
