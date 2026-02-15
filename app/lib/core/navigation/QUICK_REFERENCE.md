# Navigation Quick Reference

## Import Statements

```dart
// For navigation
import 'package:go_router/go_router.dart';

// For state management
import 'package:flutter_riverpod/flutter_riverpod.dart';

// For providers
import 'package:app/core/providers/app_providers.dart';
```

## Navigation Commands

### Navigate to Route
```dart
// Replace current route
context.go('/home');

// Push new route (adds to stack)
context.push('/home/session/123');

// Go back
context.pop();

// Go back with result
context.pop(result);
```

### Route Paths
```dart
// Home
'/home'
'/home/session/:id'
'/home/highlights'

// Progress
'/progress'
'/progress/skills/:id'
'/progress/tracks/:id'
'/progress/misconceptions/:id'

// Tracks
'/tracks'

// Reports
'/reports'
'/reports/history'

// Notifications
'/notifications'

// Settings
'/settings'
'/settings/notifications'

// Auth
'/login'
'/onboarding'
```

## Access Current Child

```dart
// In a ConsumerWidget
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Get current child ID
    final childId = ref.watch(currentChildProvider);

    // Get full child entity
    final child = ref.watch(selectedChildProvider);

    if (child != null) {
      return Text('Current child: ${child.name}');
    }

    return const Text('No child selected');
  }
}
```

## Access Repositories

```dart
// In a ConsumerWidget
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardRepo = ref.watch(dashboardRepositoryProvider);
    final analyticsRepo = ref.watch(analyticsRepositoryProvider);
    final profileRepo = ref.watch(profileRepositoryProvider);

    // Use repositories...
  }
}
```

## Load Data with FutureProvider

```dart
// Create a provider
final dailySummaryProvider = FutureProvider.family<DailySummary, String>(
  (ref, childId) async {
    final repo = ref.watch(dashboardRepositoryProvider);
    final result = await repo.getDailySummary(childId, DateTime.now());

    return result.fold(
      (failure) => throw Exception(failure.message),
      (summary) => summary,
    );
  },
);

// Use in widget
class DailySummaryWidget extends ConsumerWidget {
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dailySummaryProvider(childId));

    return summaryAsync.when(
      data: (summary) => Text('Sessions: ${summary.sessionsCompleted}'),
      loading: () => const CircularProgressIndicator(),
      error: (error, stack) => Text('Error: $error'),
    );
  }
}
```

## Handle Notification Navigation

```dart
void handleNotificationTap(NotificationEntity notification) {
  if (notification.actionUrl != null) {
    // Navigate to the URL specified in notification
    context.go(notification.actionUrl!);
  }
}
```

## Bottom Navigation Tabs

The bottom navigation automatically highlights the current tab based on route:

- **Home Tab**: Routes starting with `/home`
- **Progress Tab**: Routes starting with `/progress`
- **Tracks Tab**: Routes starting with `/tracks`
- **Settings Tab**: Routes starting with `/settings`

## Change Selected Child

```dart
// In a widget
void selectChild(String childId) {
  ref.read(currentChildProvider.notifier).state = childId;
}
```

## Check Auth State

```dart
final authState = ref.watch(authStateProvider);

if (authState.isAuthenticated) {
  // User is logged in
}

if (authState.needsOnboarding) {
  // User needs to complete onboarding
}
```

## Complete Example Widget

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:app/core/providers/app_providers.dart';

class MyFeaturePage extends ConsumerWidget {
  const MyFeaturePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Access current child
    final child = ref.watch(selectedChildProvider);

    // Access repository
    final dashboardRepo = ref.watch(dashboardRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(child?.name ?? 'Loading...'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Current Child: ${child?.name ?? "None"}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Navigate to another page
                context.go('/progress');
              },
              child: const Text('Go to Progress'),
            ),
          ],
        ),
      ),
    );
  }
}
```

## StatefulWidget with Riverpod

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MyStatefulPage extends ConsumerStatefulWidget {
  const MyStatefulPage({super.key});

  @override
  ConsumerState<MyStatefulPage> createState() => _MyStatefulPageState();
}

class _MyStatefulPageState extends ConsumerState<MyStatefulPage> {
  @override
  void initState() {
    super.initState();
    // Access ref in initState
    final childId = ref.read(currentChildProvider);
    // Initialize with childId...
  }

  @override
  Widget build(BuildContext context) {
    // Watch providers
    final child = ref.watch(selectedChildProvider);

    return Scaffold(
      body: Text('Child: ${child?.name}'),
    );
  }
}
```

## Common Patterns

### Navigate with Parameters
```dart
// Session detail
context.go('/home/session/${sessionId}');

// Skill detail
context.go('/progress/skills/${skillId}');
```

### Navigate from List Item
```dart
ListView.builder(
  itemBuilder: (context, index) {
    final session = sessions[index];
    return ListTile(
      title: Text(session.title),
      onTap: () => context.go('/home/session/${session.id}'),
    );
  },
)
```

### Navigate with Confirmation
```dart
Future<void> navigateWithConfirmation() async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Confirm'),
      content: const Text('Are you sure?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Confirm'),
        ),
      ],
    ),
  );

  if (confirmed == true) {
    context.go('/settings');
  }
}
```

## Tips

1. **Use `context.go()` for tab navigation** - Replaces the current route
2. **Use `context.push()` for detail pages** - Adds to navigation stack
3. **Always check if child is null** - Child might not be selected yet
4. **Use ConsumerWidget** - For widgets that need to read providers
5. **Use ConsumerStatefulWidget** - For stateful widgets with providers
6. **Avoid rebuilding router** - Router is created once per auth state change
7. **Use ref.watch() in build** - For reactive updates
8. **Use ref.read() in callbacks** - For one-time reads
