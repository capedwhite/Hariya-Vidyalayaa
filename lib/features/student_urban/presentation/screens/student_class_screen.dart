import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../shared/providers/user_profile_provider.dart';
import '../providers/dashboard_data_provider.dart';
import '_student_bottom_nav.dart';

class StudentClassScreen extends ConsumerWidget {
  const StudentClassScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF8),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _ClassHeader()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                child: _ClassStatsRow(),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: _ClassCarbonCard(),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: _LeaderboardCard(),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                child: _AchievementsCard(),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const StudentBottomNav(currentIndex: 3),
    );
  }
}

class _ClassHeader extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classListAsync = ref.watch(classLeaderboardProvider);
    final studentCount   = classListAsync.valueOrNull?.length ?? 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  S.classTitle,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.darkSlate,
                  ),
                ),
                Text(
                  studentCount > 0 ? '$studentCount Students' : 'Your Class',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.gray400,
                    fontWeight: FontWeight.w500,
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
            child: Row(
              children: [
                const Icon(Icons.local_fire_department_rounded,
                    color: AppTheme.primary, size: 16),
                const SizedBox(width: 4),
                const Text(
                  'This Week',
                  style: TextStyle(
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
  }
}

class _ClassStatsRow extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(classStatsProvider);
    final stats = statsAsync.valueOrNull ?? ClassStatsData.empty;
    final rankStr = stats.classRank == 0 ? '—' : '#${stats.classRank}';
    final pctStr  = stats.totalStudents == 0
        ? '—'
        : '${(stats.participationRate * 100).round()}%';
    final co2Str  = '${stats.weekCo2.toStringAsFixed(1)} kg';
    return Row(
      children: [
        _StatChip(
          label: S.classRank,
          value: rankStr,
          icon: Icons.emoji_events_rounded,
          color: AppTheme.rankGold,
        ),
        const SizedBox(width: 10),
        _StatChip(
          label: S.classCheckInRate,
          value: pctStr,
          icon: Icons.check_circle_rounded,
          color: AppTheme.primary,
        ),
        const SizedBox(width: 10),
        _StatChip(
          label: S.classCo2Saved,
          value: co2Str,
          icon: Icons.eco_rounded,
          color: AppTheme.emerald,
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatChip(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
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
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: AppTheme.gray400,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}

class _ClassCarbonCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(classStatsProvider);
    final stats = statsAsync.valueOrNull ?? ClassStatsData.empty;
    final co2Str = '${stats.weekCo2.toStringAsFixed(1)} kg';
    final pctStr = stats.totalStudents == 0
        ? '—'
        : '${(stats.participationRate * 100).round()}%';
    final pctVal = stats.participationRate.clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            S.classCarbonImpact,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.white70,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              statsAsync.isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : Text(
                      co2Str,
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
              const Spacer(),
              const Icon(Icons.trending_down_rounded,
                  color: Colors.white, size: 32),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'CO₂ this week',
            style: TextStyle(fontSize: 13, color: Colors.white70),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: pctVal,
              minHeight: 10,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$pctStr class participation today',
            style: const TextStyle(fontSize: 11, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _LeaderboardCard extends ConsumerStatefulWidget {
  @override
  ConsumerState<_LeaderboardCard> createState() => _LeaderboardCardState();
}

class _LeaderboardCardState extends ConsumerState<_LeaderboardCard> {
  bool _schoolScope = false; // false = class, true = school

  @override
  Widget build(BuildContext context) {
    final profile     = ref.watch(currentUserProfileProvider).valueOrNull;
    final myId        = profile?['id'] as String? ?? '';
    final myUsername  = (profile?['display_name'] ?? profile?['username'] ?? '') as String;

    final listAsync = _schoolScope
        ? ref.watch(schoolLeaderboardProvider)
        : ref.watch(classLeaderboardProvider);

    return Container(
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
          // ── Header + toggle ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                const Text(
                  S.classLeaderboard,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.darkSlate,
                  ),
                ),
                const Spacer(),
                // Scope toggle pill
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.gray200,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ScopeBtn(
                        label: 'Class',
                        active: !_schoolScope,
                        onTap: () => setState(() => _schoolScope = false),
                      ),
                      _ScopeBtn(
                        label: 'School',
                        active: _schoolScope,
                        onTap: () => setState(() => _schoolScope = true),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // ── List ──────────────────────────────────────────────────────────
          listAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) => const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Could not load leaderboard',
                  style: TextStyle(color: AppTheme.gray400)),
            ),
            data: (students) {
              if (students.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Text('No students yet',
                      style: TextStyle(color: AppTheme.gray400)),
                );
              }
              return Column(
                children: List.generate(students.length, (i) {
                  final s    = students[i];
                  final sid  = s['id'] as String? ?? '';
                  final name = s['display_name'] as String? ??
                               s['username'] as String? ?? 'Student';
                  final xp   = s['total_xp'] as int? ?? 0;
                  final isMe = sid == myId ||
                      (myId.isEmpty && name == myUsername);
                  return _LeaderRow(
                    name: name,
                    xp: xp,
                    rank: i + 1,
                    isMe: isMe,
                  );
                }),
              );
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _ScopeBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _ScopeBtn({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppTheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : AppTheme.gray400,
          ),
        ),
      ),
    );
  }
}

class _LeaderRow extends StatelessWidget {
  final String name;
  final int xp;
  final int rank;
  final bool isMe;
  const _LeaderRow(
      {required this.name,
      required this.xp,
      required this.rank,
      required this.isMe});

  Color get _rankColor {
    if (rank == 1) return AppTheme.rankGold;
    if (rank == 2) return AppTheme.rankSilver;
    if (rank == 3) return AppTheme.rankBronze;
    return AppTheme.gray300;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isMe ? AppTheme.bgMint : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: isMe ? Border.all(color: AppTheme.borderMint) : null,
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: _rankColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$rank',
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
            child: Text(
              isMe ? '$name (You)' : name,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isMe ? FontWeight.w700 : FontWeight.w500,
                color: AppTheme.darkSlate,
              ),
            ),
          ),
          Text(
            '$xp XP',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isMe ? AppTheme.primary : AppTheme.gray400,
            ),
          ),
        ],
      ),
    );
  }
}

class _AchievementsCard extends StatelessWidget {
  static const _badges = [
    ('class_50pct', 'Halfway There', Icons.group_rounded, AppTheme.infoBlue),
    ('streak_7', 'Week Warriors', Icons.local_fire_department_rounded,
        AppTheme.primary),
  ];

  @override
  Widget build(BuildContext context) {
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
          const Text(
            S.classAchievements,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.darkSlate,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: _badges.map((b) {
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: b.$4.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border:
                        Border.all(color: b.$4.withValues(alpha: 0.2)),
                  ),
                  child: Column(
                    children: [
                      Icon(b.$3, color: b.$4, size: 28),
                      const SizedBox(height: 8),
                      Text(
                        b.$2,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: b.$4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
