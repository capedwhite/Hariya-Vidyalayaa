import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/app_theme.dart';
import '../../../../../core/router/app_router.dart';

class PrincipalBottomNav extends StatelessWidget {
  final int currentIndex;
  const PrincipalBottomNav({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      selectedItemColor: AppTheme.primary,
      unselectedItemColor: AppTheme.gray400,
      backgroundColor: Colors.white,
      type: BottomNavigationBarType.fixed,
      selectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
      unselectedLabelStyle: const TextStyle(fontSize: 11),
      elevation: 12,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard_rounded),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.people_rounded),
          label: 'Teachers',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.bar_chart_rounded),
          label: 'Reports',
        ),
      ],
      onTap: (index) {
        switch (index) {
          case 0:
            context.go(AppRoutes.principalDashboard);
          case 1:
            context.go(AppRoutes.principalTeachers);
          case 2:
            context.go(AppRoutes.principalReports);
        }
      },
    );
  }
}
