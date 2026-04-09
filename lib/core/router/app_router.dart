// lib/core/router/app_router.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/home_screen.dart';
import '../../features/plants/plants_add_screen.dart';
import '../../features/plants/plants_detail_screen.dart';
import '../../features/plants/plants_edit_screen.dart';
import '../../features/plants/plants_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/hardware/hardware_screen.dart';
import '../../features/hardware/hardware_detail_screen.dart';
import '../../features/hardware/hardware_add_screen.dart';
import '../../features/hardware/hardware_edit_screen.dart';
import '../constants/route_constants.dart';
import '../../shared/widgets/bottom_nav_widget.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: RouteConstants.home,
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        return MainShell(child: child);
      },
      routes: [
        GoRoute(
          path: RouteConstants.home,
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/plants',
          builder: (context, state) => const PlantsScreen(),
        ),
        GoRoute(
          path: '/hardware',
          builder: (context, state) => const HardwareScreen(),
        ),
        GoRoute(
          path: RouteConstants.profile,
          builder: (context, state) => const ProfileScreen(),
        ),
      ],
    ),

    // Plants CRUD
    GoRoute(
      path: '/plants/add',
      builder: (context, state) => const PlantsAddScreen(),
    ),
    GoRoute(
      path: '/plants/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return PlantsDetailScreen(plantId: id);
      },
    ),
    GoRoute(
      path: '/plants/:id/edit',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return PlantsEditScreen(plantId: id);
      },
    ),

    // Hardware CRUD
    GoRoute(
      path: '/hardware/add',
      builder: (context, state) => const HardwareAddScreen(),
    ),
    GoRoute(
      path: '/hardware/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return HardwareDetailScreen(id: id);
      },
    ),
    GoRoute(
      path: '/hardware/:id/edit',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return HardwareEditScreen(id: id);
      },
    ),
  ],
);

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavWidget(child: child),
    );
  }
}
