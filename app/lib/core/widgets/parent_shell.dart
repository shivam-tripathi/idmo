import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../navigation/app_router.dart';
import 'child_switcher.dart';
import '../theme/brand_theme.dart';
import '../providers/app_providers.dart';
import 'bouncy_tap.dart';

/// Parent shell with bottom navigation and child switcher
class ParentShell extends StatelessWidget {
  final Widget child;

  const ParentShell({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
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
            icon: const Icon(Icons.notifications_none_rounded),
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
      floatingActionButton: Consumer(
        builder: (context, ref, _) {
          final childId = ref.watch(currentChildProvider);
          if (childId == null) return const SizedBox.shrink();
          
          return BouncyTap(
            onTap: () => context.push(AppRouter.characterSelection),
            child: Container(
              height: 70,
              width: 70,
              decoration: BoxDecoration(
                gradient: BrandTheme.adventureGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: BrandTheme.primaryPurple.withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 45,
              ),
            ),
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: const _BottomNavBar(),
    );
  }
}

class _BottomNavBar extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final selectedIndex = _calculateSelectedIndex(context);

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
          child: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) => _onItemTapped(context, index),
            backgroundColor: Colors.transparent,
            elevation: 0,
            height: 64,
            indicatorColor: BrandTheme.primaryPurple.withOpacity(0.1),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.dashboard_rounded),
                selectedIcon: Icon(Icons.dashboard_rounded, color: BrandTheme.primaryPurple),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.auto_graph_rounded),
                selectedIcon: Icon(Icons.auto_graph_rounded, color: BrandTheme.primaryPurple),
                label: 'Progress',
              ),
              NavigationDestination(
                icon: Icon(Icons.map_rounded),
                selectedIcon: Icon(Icons.map_rounded, color: BrandTheme.primaryPurple),
                label: 'Tracks',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_rounded),
                selectedIcon: Icon(Icons.settings_rounded, color: BrandTheme.primaryPurple),
                label: 'Settings',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
