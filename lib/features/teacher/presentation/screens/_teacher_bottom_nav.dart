import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/router/app_router.dart';

class TeacherBottomNav extends StatelessWidget {
  final int currentIndex;
  const TeacherBottomNav({super.key, required this.currentIndex});

  static const _routes = [
    AppRoutes.teacherDashboard,
    AppRoutes.teacherContent,
    AppRoutes.teacherQuizzes,
    AppRoutes.teacherStudents,
  ];

  static const _labels = [
    S.teacherNavDashboard,
    S.teacherNavContent,
    S.teacherNavQuizzes,
    S.teacherNavStudents,
  ];

  static const _icons = [
    Icons.dashboard_rounded,
    Icons.video_library_rounded,
    Icons.quiz_rounded,
    Icons.people_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppTheme.borderLight)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(
              4,
              (i) => _NavItem(
                icon: _icons[i],
                label: _labels[i],
                selected: currentIndex == i,
                onTap: () {
                  if (currentIndex != i) context.go(_routes[i]);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppTheme.primary : AppTheme.slate400;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: color,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
