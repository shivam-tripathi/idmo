import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../navigation/app_router.dart';
import 'child_switcher.dart';
import '../theme/brand_theme.dart';
import '../providers/app_providers.dart';
import 'package:app/features/notifications/presentation/providers/notifications_provider.dart';
import 'bouncy_tap.dart';

/// Parent shell with bottom navigation and child switcher
class ParentShell extends ConsumerWidget {
  final Widget child;

  const ParentShell({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parentId = ref.watch(authStateProvider).userId;
    final childId = ref.watch(currentChildProvider);
    final unreadCountAsync = parentId != null 
        ? ref.watch(unreadCountProvider(UnreadCountParams(
            parentId: parentId,
            childId: childId,
          )))
        : const AsyncValue.data(0);

    return Scaffold(
      appBar: AppBar(
        title: const ChildSwitcher(),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFEDF2FF),
                Colors.white,
              ],
            ),
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRouter.notifications),
            icon: Badge(
              label: unreadCountAsync.maybeWhen(
                data: (count) => count > 0 ? Text(count.toString()) : null,
                orElse: () => null,
              ),
              isLabelVisible: unreadCountAsync.maybeWhen(
                data: (count) => count > 0,
                orElse: () => false,
              ),
              child: const Icon(Icons.notifications_none_rounded),
            ),
            color: BrandTheme.primaryPurple,
          ),
          const SizedBox(width: 8),
        ],
        centerTitle: false,
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: BrandTheme.parentGradient,
        ),
        child: child,
      ),
      bottomNavigationBar: const _BottomNavBar(),
    );
  }
}

class _BottomNavBar extends ConsumerWidget {
  const _BottomNavBar();

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).matchedLocation;

    if (location.startsWith(AppRouter.home)) {
      return 0;
    }
    if (location.startsWith(AppRouter.progress)) {
      return 1;
    }
    if (location.startsWith(AppRouter.tracks)) {
      return 2;
    }
    if (location.startsWith(AppRouter.settings)) {
      return 3;
    }
    return 0;
  }

  void _onItemTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go(AppRouter.home);
        break;
      case 1:
        context.go(AppRouter.progress);
        break;
      case 2:
        context.go(AppRouter.tracks);
        break;
      case 3:
        context.go(AppRouter.settings);
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = _calculateSelectedIndex(context);
    final childId = ref.watch(currentChildProvider);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavBarItem(
                icon: Icons.dashboard_rounded,
                label: 'Home',
                isSelected: selectedIndex == 0,
                onTap: () => _onItemTapped(context, 0),
              ),
              _NavBarItem(
                icon: Icons.auto_graph_rounded,
                label: 'Progress',
                isSelected: selectedIndex == 1,
                onTap: () => _onItemTapped(context, 1),
              ),
              // Show play button to start new session
              _PlayNavBarButton(
                onTap: () {
                  if (childId != null) {
                    context.go(AppRouter.trackSelection);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please select a child first')),
                    );
                  }
                },
              ),
              _NavBarItem(
                icon: Icons.map_rounded,
                label: 'Tracks',
                isSelected: selectedIndex == 2,
                onTap: () => _onItemTapped(context, 2),
              ),
              _NavBarItem(
                icon: Icons.settings_rounded,
                label: 'Settings',
                isSelected: selectedIndex == 3,
                onTap: () => _onItemTapped(context, 3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? BrandTheme.primaryPurple : const Color(0xFF636E72);
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: color,
              size: 26,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlayNavBarButton extends StatelessWidget {
  final VoidCallback onTap;

  const _PlayNavBarButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BouncyTap(
      onTap: onTap,
      child: Container(
        height: 52,
        width: 52,
        decoration: BoxDecoration(
          gradient: BrandTheme.adventureGradient,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: BrandTheme.primaryPurple.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(
          Icons.play_arrow_rounded,
          color: Colors.white,
          size: 32,
        ),
      ),
    );
  }
}
