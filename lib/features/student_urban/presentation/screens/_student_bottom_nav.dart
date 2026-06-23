import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/l10n/language_provider.dart';
import '../../../../core/router/app_router.dart';

class StudentBottomNav extends ConsumerWidget {
  final int currentIndex;
  const StudentBottomNav({super.key, required this.currentIndex});

  static const _routes = [
    AppRoutes.studentDashboard,
    AppRoutes.studentCheckIn,
    AppRoutes.studentAnalysis,
    AppRoutes.studentClass,
    AppRoutes.studentLearn,
  ];

  static const _icons = [
    Icons.home_rounded,
    Icons.check_circle_outline_rounded,
    Icons.bar_chart_rounded,
    Icons.group_rounded,
    Icons.play_circle_outline_rounded,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t    = ref.watch(appTranslationsProvider);
    final lang = ref.watch(languageProvider);

    final labels = [
      t.navHome,
      t.navCheckIn,
      t.navAnalysis,
      t.navClass,
      t.navLearn,
    ];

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
            children: [
              ...List.generate(5, (i) => _NavItem(
                icon: _icons[i],
                label: labels[i],
                selected: currentIndex == i,
                onTap: () {
                  if (currentIndex != i) context.go(_routes[i]);
                },
              )),
              _LangToggle(
                lang: lang,
                onToggle: () => ref.read(languageProvider.notifier).toggle(),
              ),
            ],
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
        width: 54,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w700,
                color: color,
                letterSpacing: 0.4,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _LangToggle extends StatelessWidget {
  final String lang;
  final VoidCallback onToggle;
  const _LangToggle({required this.lang, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final isNe   = lang == 'ne';
    final label  = isNe ? 'EN' : 'ने';
    final bgColor = isNe ? AppTheme.primary : AppTheme.bgMint;
    final fgColor = isNe ? Colors.white : AppTheme.primary;

    return GestureDetector(
      onTap: onToggle,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 46,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.primary, width: 1.2),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: fgColor,
                ),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'LANG',
              style: const TextStyle(
                fontSize: 7,
                fontWeight: FontWeight.w700,
                color: AppTheme.slate400,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
