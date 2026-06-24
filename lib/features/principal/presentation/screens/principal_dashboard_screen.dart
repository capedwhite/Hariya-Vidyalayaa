import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/l10n/app_translations.dart';
import '../../../../core/l10n/language_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/providers/user_profile_provider.dart';
import '../../../../shared/widgets/lang_toggle.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/principal_dashboard_provider.dart';
import '../widgets/principal_bottom_nav.dart';

class PrincipalDashboardScreen extends ConsumerWidget {
  const PrincipalDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(currentUserProfileProvider);
    final dashAsync    = ref.watch(principalDashboardProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF8),
      bottomNavigationBar: const PrincipalBottomNav(currentIndex: 0),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primary)),
        error: (e, _) => Center(child: Text('$e')),
        data: (profile) {
          final name = profile?['display_name'] as String? ??
              profile?['username'] as String? ?? 'Principal';
          return dashAsync.when(
            loading: () => _buildBody(
              name: name,
              data: PrincipalDashboardData.empty,
              isLoading: true,
            ),
            error: (e, _) => Center(child: Text('$e')),
            data: (data) => _buildBody(name: name, data: data),
          );
        },
      ),
    );
  }

  Widget _buildBody({
    required String name,
    required PrincipalDashboardData data,
    bool isLoading = false,
  }) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _PrincipalHeader(name: name)),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            child: _SchoolHeroCard(data: data, isLoading: isLoading),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: _SchoolStatsGrid(data: data, isLoading: isLoading),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: _TopClassesCard(data: data, isLoading: isLoading),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            child: _OverallParticipationCard(data: data, isLoading: isLoading),
          ),
        ),
      ],
    );
  }
}

class _PrincipalHeader extends ConsumerWidget {
  final String name;
  const _PrincipalHeader({required this.name});

  Future<void> _logout(BuildContext context, WidgetRef ref, AppTranslations t) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.commonLogOut),
        content: Text(t.commonLogOutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.commonLogOut,
                style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await ref.read(authNotifierProvider.notifier).logout();
      if (context.mounted) context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.commonGoodMorning,
                  style: const TextStyle(fontSize: 14, color: AppTheme.gray400),
                ),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.darkSlate,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.bgMint,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderMint),
            ),
            child: Text(
              t.principalTitle,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const LangToggle(),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => _logout(context, ref, t),
            child: Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: Color(0xFFFFEDED),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: Colors.red,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SchoolHeroCard extends ConsumerWidget {
  final PrincipalDashboardData data;
  final bool isLoading;
  const _SchoolHeroCard({required this.data, this.isLoading = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, AppTheme.darkTeal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.principalSchoolCo2,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white60,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      data.co2Today.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1,
                      ),
                    ),
              const SizedBox(width: 8),
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text(
                  'kg CO₂ today',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _HeroChip(label: '${data.totalClasses} Classes'),
              const SizedBox(width: 8),
              _HeroChip(label: '${data.totalStudents} Students'),
              if (data.topClassName != '—') ...[
                const SizedBox(width: 8),
                _HeroChip(label: '★ ${data.topClassName}'),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroChip extends ConsumerWidget {
  final String label;
  const _HeroChip({required this.label});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _SchoolStatsGrid extends ConsumerWidget {
  final PrincipalDashboardData data;
  final bool isLoading;
  const _SchoolStatsGrid({required this.data, this.isLoading = false});

  String _pct(double v) => '${(v * 100).round()}%';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _PrincipalStatCard(
          icon: Icons.class_rounded,
          label: 'Total Classes',
          value: isLoading ? '—' : '${data.totalClasses}',
          color: AppTheme.infoBlue,
        ),
        _PrincipalStatCard(
          icon: Icons.people_rounded,
          label: 'Total Students',
          value: isLoading ? '—' : '${data.totalStudents}',
          color: AppTheme.primary,
        ),
        _PrincipalStatCard(
          icon: Icons.check_circle_rounded,
          label: 'Check-in Rate',
          value: isLoading ? '—' : _pct(data.participationRate),
          color: AppTheme.emerald,
        ),
        _PrincipalStatCard(
          icon: Icons.calendar_month_rounded,
          label: 'CO₂ This Month',
          value: isLoading
              ? '—'
              : '${data.co2ThisMonth.toStringAsFixed(1)} kg',
          color: AppTheme.rankGold,
        ),
      ],
    );
  }
}

class _PrincipalStatCard extends ConsumerWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _PrincipalStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: value.length > 6 ? 18 : 24,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
              Text(
                label,
                style: TextStyle(fontSize: 11, color: AppTheme.gray400),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TopClassesCard extends ConsumerWidget {
  final PrincipalDashboardData data;
  final bool isLoading;
  const _TopClassesCard({required this.data, this.isLoading = false});

  Color _rankColor(int i) {
    switch (i) {
      case 0: return AppTheme.rankGold;
      case 1: return AppTheme.rankSilver;
      case 2: return AppTheme.rankBronze;
      default: return AppTheme.gray200;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    final classes = data.classes.take(5).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.principalTopClasses,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.darkSlate,
            ),
          ),
          const SizedBox(height: 16),
          if (isLoading)
            const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          else if (classes.isEmpty)
            Text(
              'No class data yet',
              style: TextStyle(color: AppTheme.gray400),
            )
          else
            ...List.generate(classes.length, (i) {
              final c = classes[i];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: _rankColor(i),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.className,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.darkSlate,
                            ),
                          ),
                          Text(
                            c.teacherName,
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.gray400,
                            ),
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: c.participationRate.clamp(0.0, 1.0),
                              minHeight: 5,
                              backgroundColor: AppTheme.gray200,
                              valueColor: const AlwaysStoppedAnimation(
                                  AppTheme.primary),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${c.checkedInToday}/${c.totalStudents}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _OverallParticipationCard extends ConsumerWidget {
  final PrincipalDashboardData data;
  final bool isLoading;
  const _OverallParticipationCard({
    required this.data,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    final pct = data.participationRate;
    final pctStr = '${(pct * 100).round()}%';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.principalParticipation,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.darkSlate,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                          color: AppTheme.primary, strokeWidth: 2),
                    )
                  : Text(
                      pctStr,
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.primary,
                        height: 1,
                      ),
                    ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${data.checkedInToday} of ${data.totalStudents} students',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.darkSlate,
                      ),
                    ),
                    Text(
                      'checked in today',
                      style: TextStyle(
                          fontSize: 12, color: AppTheme.gray400),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: pct.clamp(0.0, 1.0),
                        minHeight: 10,
                        backgroundColor: AppTheme.gray200,
                        valueColor:
                            const AlwaysStoppedAnimation(AppTheme.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
