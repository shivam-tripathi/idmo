# App Navigation Structure

This document describes the navigation architecture implemented using GoRouter and Riverpod.

## Architecture Overview

- **GoRouter**: Declarative routing with deep linking support
- **Riverpod**: State management for auth state and child selection
- **Material Design 3**: Bottom navigation with NavigationBar

## Route Structure

### Authentication Routes
- `/login` - Login page
- `/onboarding` - First-time child profile setup

### Main App (Shell Routes with Bottom Navigation)

#### Home Tab (`/home`)
- `/home` - Daily Feed with session summaries
- `/home/session/:id` - Session detail view
- `/home/highlights` - Highlights feed

#### Progress Tab (`/progress`)
- `/progress` - Skills Overview (radar chart)
- `/progress/skills/:id` - Individual skill detail
- `/progress/tracks/:id` - Track progress detail
- `/progress/misconceptions/:id` - Misconception detail

#### Tracks Tab (`/tracks`)
- `/tracks` - Tracks Library with browse and search

#### Settings Tab (`/settings`)
- `/settings` - Main settings page
- `/settings/notifications` - Notification preferences

### Additional Routes (Accessible from anywhere)
- `/reports` - Weekly Report
- `/reports/history` - Reports History
- `/notifications` - Notifications Feed

## Navigation Guards

The router includes automatic redirects based on auth state:

1. **Unauthenticated**: Redirect to `/login`
2. **Needs Onboarding**: Redirect to `/onboarding`
3. **Authenticated**: Redirect away from login/onboarding to `/home`

## Deep Linking

All routes support deep linking. Examples:

```dart
// Navigate to a specific session
context.go('/home/session/session_123');

// Navigate to skill detail
context.go('/progress/skills/skill_456');

// Navigate from notification action_url
final actionUrl = notification.actionUrl; // e.g., "/progress/misconceptions/misc_789"
context.go(actionUrl);
```

## Child Switcher

The `ChildSwitcher` widget in the AppBar allows parents to switch between children:

- Dropdown menu with all children
- Persists selection across navigation
- Updates global `currentChildProvider` state

## Bottom Navigation

Four tabs with icons:

1. **Home** - Dashboard icon (Daily Feed)
2. **Progress** - Chart icon (Skills Overview)
3. **Tracks** - Book icon (Tracks Library)
4. **Settings** - Settings icon (App Settings)

Current tab is highlighted automatically based on route.

## State Management

### Global Providers (core/providers/app_providers.dart)

- `authStateProvider` - Current authentication state
- `currentChildProvider` - Selected child ID
- `childrenListProvider` - List of all children
- `selectedChildProvider` - Currently selected child entity
- Repository providers for all features

### Auth Integration

The main app uses both BLoC (for auth) and Riverpod (for navigation state):

1. `AuthBloc` manages authentication logic
2. Auth state is synced to `authStateProvider`
3. Router rebuilds on auth state changes
4. Child selection syncs between BLoC and Riverpod

## Usage Examples

### Navigate to a route
```dart
// Using context.go (replaces current route)
context.go('/progress');

// Using context.push (adds to stack)
context.push('/home/session/123');

// Go back
context.pop();
```

### Access current child
```dart
final currentChildId = ref.watch(currentChildProvider);
final selectedChild = ref.watch(selectedChildProvider);
```

### Navigate from notification
```dart
void handleNotificationTap(NotificationEntity notification) {
  if (notification.actionUrl != null) {
    context.go(notification.actionUrl!);
  }
}
```

## Placeholder Pages

The current implementation includes placeholder pages for all routes. These should be replaced with actual feature implementations:

- `_HomePage` → Dashboard feature
- `_ProgressPage` → Analytics feature
- `_TracksLibraryPage` → Tracks feature
- `_SettingsPage` → Settings feature
- etc.

## Testing Deep Links

To test deep links in development:

```bash
# Android
adb shell am start -W -a android.intent.action.VIEW \
  -d "idmoadventure://home/session/123"

# iOS
xcrun simctl openurl booted "idmoadventure://home/session/123"
```

## Future Enhancements

- [ ] Route transitions/animations
- [ ] Route guards for parent authentication on sensitive pages
- [ ] Offline mode handling
- [ ] Route state restoration
- [ ] Analytics tracking on route changes
