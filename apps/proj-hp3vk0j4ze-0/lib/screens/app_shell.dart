import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/car_spot_scope.dart';
import 'guide_screen.dart';
import 'park_screen.dart';
import 'spots_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  void _select(int index) {
    if (index == _index) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final controller = CarSpotScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final hasActiveSpot = controller.activeSpot != null;

    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop && _index != 0) {
          _select(0);
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: <Widget>[
            ParkScreen(
              onOpenGuide: () => _select(2),
              onOpenSpots: () => _select(1),
            ),
            SpotsScreen(
              onOpenGuide: () => _select(2),
            ),
            const GuideScreen(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _select,
          destinations: <Widget>[
            const NavigationDestination(
              icon: Icon(Icons.local_parking_outlined),
              selectedIcon: Icon(Icons.local_parking_rounded),
              label: 'Park',
            ),
            const NavigationDestination(
              icon: Icon(Icons.bookmarks_outlined),
              selectedIcon: Icon(Icons.bookmarks_rounded),
              label: 'Saved',
            ),
            NavigationDestination(
              icon: _GuideNavIcon(
                icon: Icons.near_me_outlined,
                showBadge: hasActiveSpot,
                badgeColor: scheme.tertiary,
              ),
              selectedIcon: _GuideNavIcon(
                icon: Icons.near_me_rounded,
                showBadge: hasActiveSpot,
                badgeColor: scheme.tertiary,
              ),
              label: 'Guide',
            ),
          ],
        ),
      ),
    );
  }
}

class _GuideNavIcon extends StatelessWidget {
  const _GuideNavIcon({
    required this.icon,
    required this.showBadge,
    required this.badgeColor,
  });

  final IconData icon;
  final bool showBadge;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: showBadge,
      backgroundColor: badgeColor,
      smallSize: 9,
      child: Icon(icon),
    );
  }
}
