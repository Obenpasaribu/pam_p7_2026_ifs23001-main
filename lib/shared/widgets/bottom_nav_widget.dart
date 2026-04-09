// lib/shared/widgets/bottom_nav_widget.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/route_constants.dart';

class _NavItem {
  const _NavItem({
    required this.label,
    required this.route,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final String route;
  final IconData icon;
  final IconData activeIcon;
}

class BottomNavWidget extends StatelessWidget {
  const BottomNavWidget({super.key, required this.child});

  final Widget child;

  static const List<_NavItem> _items = [
    _NavItem(
      label: 'Home',
      route: RouteConstants.home,
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
    ),
    _NavItem(
      label: 'Plants',
      route: '/plants',
      icon: Icons.nature_outlined,
      activeIcon: Icons.nature,
    ),
    _NavItem(
      label: 'Hardware',
      route: '/hardware',
      icon: Icons.computer_outlined,
      activeIcon: Icons.computer,
    ),
    _NavItem(
      label: 'Profile',
      route: RouteConstants.profile,
      icon: Icons.person_outline,
      activeIcon: Icons.person,
    ),
  ];

  int _getSelectedIndex(String location) {
    if (location == RouteConstants.home) return 0;
    if (location.startsWith('/plants')) return 1;
    if (location.startsWith('/hardware')) return 2;
    if (location.startsWith(RouteConstants.profile)) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    final int selectedIndex = _getSelectedIndex(location);

    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) => context.go(_items[index].route),
      destinations: _items.map((item) {
        return NavigationDestination(
          icon: Icon(item.icon),
          selectedIcon: Icon(item.activeIcon),
          label: item.label,
        );
      }).toList(),
    );
  }
}
