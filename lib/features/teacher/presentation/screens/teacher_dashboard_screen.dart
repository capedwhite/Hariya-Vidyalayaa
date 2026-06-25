import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../../../../core/app_theme.dart';
import '../../../../generated/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../../shared/providers/user_profile_provider.dart';
import '../../../../shared/widgets/lang_toggle.dart';
import '../providers/teacher_dashboard_provider.dart';
import '_teacher_bottom_nav.dart';

class TeacherDashboardScreen extends ConsumerWidget {
  const TeacherDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keep realtime subscription alive while this screen is visible
    ref.watch(teacherClassProgressRealtimeProvider);

    final profileAsync   = ref.watch(currentUserProfileProvider);
    final dashboardAsync = ref.watch(teacherDashboardProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF8),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (profile) {
          final name = profile?['display_name'] ?? profile?['username'] ?? 'Teacher';
          return dashboardAsync.when(
            loading: () => _DashboardBody(
              name: name,
              data: null,
              isLoading: true,
            ),
            error: (e, _) => _DashboardBody(
              name: name,
              data: null,
              isLoading: false,
              error: e.toString(),
            ),
            data: (data) => _DashboardBody(name: name, data: data, className: data.className),
          );
        },
      ),
      bottomNavigationBar: const TeacherBottomNav(currentIndex: 0),
    );
  }
}

// ── Main body ─────────────────────────────────────────────────────────────────

class _DashboardBody extends ConsumerWidget {
  final String name;
  final String className;
  final TeacherDashboardData? data;
  final bool isLoading;
  final String? error;

  const _DashboardBody({
    required this.name,
    required this.data,
    this.className = '',
    this.isLoading = false,
    this.error,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _TeacherHeader(name: name, className: className)),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
            child: _ClassCodeCard(),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: _StatsGrid(data: data, isLoading: isLoading),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: _ParticipationCard(data: data, isLoading: isLoading),
          ),
        ),
        if (data != null && data!.notCheckedIn.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: _NotCheckedInCard(students: data!.notCheckedIn),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            child: _TopStudentsCard(
              students:    data?.topStudentsThisWeek ?? [],
              allStudents: data?.allStudents ?? [],
              isLoading:   isLoading,
            ),
          ),
        ),
        if (error != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Text(
                'Error loading data: $error',
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
          ),
      ],
    ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _TeacherHeader extends ConsumerWidget {
  final String name;
  final String className;
  const _TeacherHeader({required this.name, this.className = ''});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.teacherWelcome,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.gray400,
                  ),
                ),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.darkSlate,
                  ),
                ),
                if (className.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.bgMint,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.borderMint),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.class_rounded,
                            color: AppTheme.primary, size: 13),
                        const SizedBox(width: 4),
                        Text(
                          className,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Avatar
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.bgTint2,
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.primary, width: 2),
            ),
            child: const Icon(Icons.person_rounded, color: AppTheme.primary, size: 28),
          ),
          const SizedBox(width: 8),
          const LangToggle(),
          const SizedBox(width: 8),
          // Logout button
          GestureDetector(
            onTap: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text(l.commonLogOut),
                  content: Text(l.commonLogOutConfirm),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(l.commonCancel),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(
                        l.commonLogOut,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );
              if (confirmed == true && context.mounted) {
                await ref.read(authNotifierProvider.notifier).logout();
                if (context.mounted) context.go(AppRoutes.login);
              }
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: Color(0xFFEF4444),
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Class Code Card ───────────────────────────────────────────────────────────

class _ClassCodeCard extends ConsumerWidget {
  const _ClassCodeCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final codeAsync = ref.watch(teacherClassCodeProvider);
    final classCode = codeAsync.valueOrNull ?? '—';
    final isLoading = codeAsync.isLoading;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(24),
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
            l.teacherClassCode,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.white60,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white54),
                    )
                  : Text(
                      classCode,
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
              const Spacer(),
              _CodeBtn(
                icon: Icons.copy_rounded,
                label: l.teacherCopyCodeButton,
                onTap: () {
                  Clipboard.setData(ClipboardData(text: classCode));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l.teacherCodeCopied)),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l.teacherShareCodeHint,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}

class _CodeBtn extends ConsumerWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _CodeBtn({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Stats Grid ────────────────────────────────────────────────────────────────

class _StatsGrid extends ConsumerWidget {
  final TeacherDashboardData? data;
  final bool isLoading;
  const _StatsGrid({required this.data, required this.isLoading});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final pct = data == null
        ? '—'
        : '${(data!.participationRate * 100).round()}%';
    final checkedIn = data == null
        ? '—'
        : '${data!.checkedInToday} checked in';
    final co2Week = data == null
        ? '—'
        : '${data!.totalCo2Week.toStringAsFixed(1)} kg';
    final co2Today = data == null
        ? '—'
        : '${data!.totalCo2Today.toStringAsFixed(1)} kg';

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: [
        _StatCard(
          icon: Icons.people_rounded,
          label: l.teacherStudents,
          value: isLoading ? '—' : '${data?.totalStudents ?? 0}',
          sub: l.teacherInClass,
          color: AppTheme.infoBlue,
        ),
        _StatCard(
          icon: Icons.check_circle_rounded,
          label: l.teacherParticipation,
          value: isLoading ? '—' : pct,
          sub: isLoading ? '' : checkedIn,
          color: AppTheme.primary,
        ),
        _StatCard(
          icon: Icons.eco_rounded,
          label: l.teacherCo2Saved,
          value: isLoading ? '—' : co2Week,
          sub: l.teacherThisWeek,
          color: AppTheme.emerald,
        ),
        _StatCard(
          icon: Icons.today_rounded,
          label: l.teacherCo2Today,
          value: isLoading ? '—' : co2Today,
          sub: l.teacherClassTotal,
          color: AppTheme.rankGold,
        ),
      ],
    );
  }
}

class _StatCard extends ConsumerWidget {
  final IconData icon;
  final String label;
  final String value;
  final String sub;
  final Color color;
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.sub,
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
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const Spacer(),
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppTheme.gray400,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
              Text(
                sub,
                style: const TextStyle(fontSize: 11, color: AppTheme.gray400),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Participation Card ─────────────────────────────────────────────────────────

class _ParticipationCard extends ConsumerWidget {
  final TeacherDashboardData? data;
  final bool isLoading;
  const _ParticipationCard({required this.data, required this.isLoading});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final checked = data?.checkedInToday ?? 0;
    final total   = data?.totalStudents  ?? 0;
    final rate    = data?.participationRate ?? 0.0;
    final remaining = data?.notCheckedInCount ?? 0;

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
          Row(
            children: [
              Text(
                l.teacherParticipation,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.darkSlate,
                ),
              ),
              const Spacer(),
              Text(
                isLoading ? '—' : '$checked/$total',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: isLoading ? null : rate,
              minHeight: 12,
              backgroundColor: AppTheme.gray200,
              valueColor: const AlwaysStoppedAnimation(AppTheme.primary),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isLoading
                ? l.teacherLoadingParticipation
                : remaining == 0
                    ? l.teacherAllCheckedIn
                    : l.teacherStudentsYetToCheckin(remaining),
            style: const TextStyle(fontSize: 12, color: AppTheme.gray400),
          ),
        ],
      ),
    );
  }
}

// ── Not Checked In Card ────────────────────────────────────────────────────────

class _NotCheckedInCard extends ConsumerWidget {
  final List<Map<String, dynamic>> students;
  const _NotCheckedInCard({required this.students});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    // Show at most 5; add a "+N more" label if there are more
    final shown = students.take(5).toList();
    final extra = students.length - shown.length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderOrange),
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
          Row(
            children: [
              const Icon(Icons.pending_rounded,
                  color: Color(0xFFD97706), size: 20),
              const SizedBox(width: 8),
              Text(
                l.teacherNotCheckedIn,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.darkSlate,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...shown.map((s) {
            final name = s['display_name'] as String? ??
                s['username'] as String? ??
                '?';
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: AppTheme.bgOrange,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : '?',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFD97706),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.darkSlate,
                    ),
                  ),
                ],
              ),
            );
          }),
          if (extra > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l.teacherMoreStudents(extra),
                style: TextStyle(fontSize: 12, color: AppTheme.gray400),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Top Students Card ─────────────────────────────────────────────────────────

class _TopStudentsCard extends ConsumerWidget {
  final List<Map<String, dynamic>> students;
  final List<Map<String, dynamic>> allStudents;
  final bool isLoading;
  const _TopStudentsCard({
    required this.students,
    required this.allStudents,
    required this.isLoading,
  });

  void _showAllStudents(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sorted = [...allStudents]
      ..sort((a, b) => ((b['total_xp'] as int?) ?? 0)
          .compareTo((a['total_xp'] as int?) ?? 0));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.92,
        minChildSize: 0.4,
        builder: (_, ctrl) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.gray200,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    Text(
                      l.teacherAllStudentsRanking,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.darkSlate,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  controller: ctrl,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  itemCount: sorted.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final s = sorted[i];
                    final name = s['display_name'] as String? ??
                        s['username'] as String? ?? 'Student';
                    final xp = s['total_xp'] as int? ?? 0;
                    final isTop = i == 0;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: isTop
                            ? AppTheme.rankGold.withValues(alpha: 0.06)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isTop
                              ? AppTheme.rankGold.withValues(alpha: 0.3)
                              : AppTheme.borderLight,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: i == 0
                                  ? AppTheme.rankGold.withValues(alpha: 0.15)
                                  : i == 1
                                      ? AppTheme.rankSilver
                                          .withValues(alpha: 0.12)
                                      : i == 2
                                          ? AppTheme.rankBronze
                                              .withValues(alpha: 0.12)
                                          : AppTheme.bgMint,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${i + 1}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: i == 0
                                      ? AppTheme.rankGold
                                      : i == 1
                                          ? AppTheme.rankSilver
                                          : i == 2
                                              ? AppTheme.rankBronze
                                              : AppTheme.primary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              name,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.darkSlate,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.bgMint,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$xp XP',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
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
          Row(
            children: [
              Expanded(
                child: Text(
                  l.teacherTopStudents,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.darkSlate,
                  ),
                ),
              ),
              if (allStudents.isNotEmpty)
                GestureDetector(
                  onTap: () => _showAllStudents(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppTheme.bgMint,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.borderMint),
                    ),
                    child: Text(
                      l.teacherViewAll,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l.teacherTopStudentsThisWeek,
            style: const TextStyle(fontSize: 11, color: AppTheme.gray400),
          ),
          const SizedBox(height: 16),
          if (isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(color: AppTheme.primary),
              ),
            )
          else if (students.isEmpty)
            Text(
              l.teacherNoActivityThisWeek,
              style: const TextStyle(fontSize: 13, color: AppTheme.gray400),
            )
          else
            ...students.asMap().entries.map((e) {
              final i = e.key;
              final s = e.value;
              final name = s['display_name'] as String? ??
                  s['username'] as String? ??
                  'Student';
              final xp = s['week_xp'] as int? ?? 0;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: i == 0
                            ? AppTheme.rankGold.withValues(alpha: 0.15)
                            : AppTheme.bgMint,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: i == 0
                                ? AppTheme.rankGold
                                : AppTheme.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.darkSlate,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.bgMint,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.trending_up_rounded,
                              color: AppTheme.primary, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            '+$xp XP',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primary,
                            ),
                          ),
                        ],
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
