import 'dart:io';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/l10n/language_provider.dart';
import '../../../../shared/providers/user_profile_provider.dart';
import '../providers/dashboard_data_provider.dart';
import '../providers/student_challenge_provider.dart';
import '../providers/task_submission_provider.dart';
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
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: _TotalImpactCard(),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: _MotivationalBanner(),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: _AchievementsCard(),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                child: _ClassChallengesSection(),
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
    final t = ref.watch(appTranslationsProvider);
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
                Text(
                  t.classTitle,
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
    final t = ref.watch(appTranslationsProvider);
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
          label: t.classRank,
          value: rankStr,
          icon: Icons.emoji_events_rounded,
          color: AppTheme.rankGold,
        ),
        const SizedBox(width: 10),
        _StatChip(
          label: t.classCheckInRate,
          value: pctStr,
          icon: Icons.check_circle_rounded,
          color: AppTheme.primary,
        ),
        const SizedBox(width: 10),
        _StatChip(
          label: t.classCo2Saved,
          value: co2Str,
          icon: Icons.eco_rounded,
          color: AppTheme.emerald,
        ),
      ],
    );
  }
}

class _StatChip extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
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
    final t = ref.watch(appTranslationsProvider);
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
          Text(
            t.classCarbonImpact,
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
    final t = ref.watch(appTranslationsProvider);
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
                Text(
                  t.classLeaderboard,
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

class _ScopeBtn extends ConsumerWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _ScopeBtn({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

class _LeaderRow extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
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

class _AchievementsCard extends ConsumerWidget {
  static const _badges = [
    ('class_50pct', 'Halfway There', Icons.group_rounded, AppTheme.infoBlue),
    ('streak_7', 'Week Warriors', Icons.local_fire_department_rounded,
        AppTheme.primary),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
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
            t.classAchievements,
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

// ── Active Challenge Card ─────────────────────────────────────────────────────

// ── Total Impact Pie Chart ────────────────────────────────────────────────────

class _TotalImpactCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final breakdown = ref.watch(myImpactBreakdownProvider).valueOrNull
        ?? Co2Breakdown.empty;
    final total = breakdown.total;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
            'My Total Impact',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.darkSlate,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'All-time CO₂ breakdown by category',
            style: TextStyle(fontSize: 11, color: AppTheme.gray400),
          ),
          const SizedBox(height: 16),
          if (total == 0)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Complete your first daily check-in\nto see your impact',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AppTheme.gray400),
                ),
              ),
            )
          else
            Row(
              children: [
                SizedBox(
                  width: 130,
                  height: 130,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 30,
                      sections: [
                        PieChartSectionData(
                          value: breakdown.transport,
                          color: AppTheme.primary,
                          title: '',
                          radius: 30,
                        ),
                        PieChartSectionData(
                          value: breakdown.food,
                          color: AppTheme.emerald,
                          title: '',
                          radius: 30,
                        ),
                        PieChartSectionData(
                          value: breakdown.waste,
                          color: const Color(0xFFE85008),
                          title: '',
                          radius: 30,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _LegendRow(
                        color: AppTheme.primary,
                        label: 'Transport',
                        value: breakdown.transport,
                        total: total,
                      ),
                      const SizedBox(height: 10),
                      _LegendRow(
                        color: AppTheme.emerald,
                        label: 'Food',
                        value: breakdown.food,
                        total: total,
                      ),
                      const SizedBox(height: 10),
                      _LegendRow(
                        color: const Color(0xFFE85008),
                        label: 'Waste',
                        value: breakdown.waste,
                        total: total,
                      ),
                      const Divider(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.darkSlate,
                            ),
                          ),
                          Text(
                            '${total.toStringAsFixed(1)} kg CO₂',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.darkSlate,
                            ),
                          ),
                        ],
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

class _LegendRow extends ConsumerWidget {
  final Color color;
  final String label;
  final double value;
  final double total;
  const _LegendRow({
    required this.color,
    required this.label,
    required this.value,
    required this.total,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pct = total > 0 ? (value / total * 100).round() : 0;
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(label,
              style: const TextStyle(fontSize: 12, color: AppTheme.darkSlate)),
        ),
        Text(
          '$pct%',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

// ── Motivational Banner ───────────────────────────────────────────────────────

class _MotivationalBanner extends ConsumerWidget {
  static const _messages = [
    'Every small choice adds up. Keep going!',
    "Nepal's future is greener because of you",
    "You're making a difference, one day at a time",
    'Your choices inspire your classmates',
    'The planet thanks you for today',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(classStatsProvider).valueOrNull
        ?? ClassStatsData.empty;
    final pct = (stats.participationRate * 100).round();

    String heading;
    if (pct >= 100) {
      heading = 'Full class participation! Incredible!';
    } else if (pct >= 75) {
      heading = 'Excellent job, class! Almost there!';
    } else if (pct >= 50) {
      heading = 'Great effort — keep the momentum!';
    } else {
      heading = 'Every check-in helps the planet!';
    }

    final msgIdx = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays
        % _messages.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, AppTheme.emerald],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _messages[msgIdx],
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              '$pct% class participation today',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Class Challenges Section ──────────────────────────────────────────────────

class _ClassChallengesSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile    = ref.watch(currentUserProfileProvider).valueOrNull;
    final classId    = profile?['class_id'] as String? ?? '';
    final challenges = ref.watch(studentChallengesProvider).valueOrNull ?? [];

    if (challenges.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.rankGold.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.emoji_events_rounded,
                  color: AppTheme.rankGold, size: 18),
            ),
            const SizedBox(width: 10),
            const Text(
              'Class Challenges',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppTheme.darkSlate,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...challenges.map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ChallengeSubmissionCard(challenge: c, classId: classId),
            )),
      ],
    );
  }
}

// ── Individual challenge card with submission status + top 3 ──────────────────

class _ChallengeSubmissionCard extends ConsumerWidget {
  final Map<String, dynamic> challenge;
  final String classId;
  const _ChallengeSubmissionCard(
      {required this.challenge, required this.classId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final challengeId   = challenge['id'] as String;
    final title         = challenge['title'] as String? ?? '';
    final description   = challenge['description'] as String?;
    final xpReward      = (challenge['xp_reward'] as num?)?.toInt() ?? 50;

    final submissions    = ref.watch(challengeSubmissionsProvider(challengeId)).valueOrNull ?? [];
    final hasSubmitted   = ref.watch(hasSubmittedProvider(challengeId)).valueOrNull ?? false;
    final totalStudents  = (ref.watch(classStatsProvider).valueOrNull ?? ClassStatsData.empty).totalStudents;
    final submittedCount = submissions.length;
    final submitRate     = totalStudents > 0 ? submittedCount / totalStudents : 0.0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: hasSubmitted ? AppTheme.primary : AppTheme.borderLight,
          width: hasSubmitted ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Title row ──────────────────────────────────────────────────────
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.bgMint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.flag_rounded,
                    color: AppTheme.primary, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.darkSlate,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.rankGold.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '+$xpReward XP',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.rankGold,
                  ),
                ),
              ),
            ],
          ),

          if (description != null && description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(
                  fontSize: 12, color: AppTheme.gray400, height: 1.4),
            ),
          ],

          const SizedBox(height: 14),

          // ── Submission progress bar ────────────────────────────────────────
          Row(
            children: [
              const Icon(Icons.people_alt_rounded,
                  size: 14, color: AppTheme.gray400),
              const SizedBox(width: 6),
              Text(
                '$submittedCount / ${totalStudents > 0 ? totalStudents : '?'} submitted',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.darkSlate,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: submitRate.clamp(0.0, 1.0),
              backgroundColor: AppTheme.gray200,
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
              minHeight: 7,
            ),
          ),

          // ── Top 3 submitters with photos ──────────────────────────────────
          if (submissions.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text(
              'FIRST TO SUBMIT',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppTheme.gray400,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: List.generate(
                submissions.take(3).length,
                (i) {
                  final s        = submissions[i];
                  final name     = (s['display_name'] ?? s['username'] ?? '?') as String;
                  final photoUrl = s['proof_url'] as String?;
                  const medals   = ['🥇', '🥈', '🥉'];
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: i < 2 ? 8 : 0),
                      child: GestureDetector(
                        onTap: photoUrl != null
                            ? () => _showPhotoDialog(context, photoUrl, name)
                            : null,
                        child: Column(
                          children: [
                            Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: photoUrl != null
                                      ? Image.network(
                                          photoUrl,
                                          width: double.infinity,
                                          height: 72,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) =>
                                              _top3Placeholder(),
                                        )
                                      : _top3Placeholder(),
                                ),
                                Positioned(
                                  top: 4,
                                  left: 4,
                                  child: Text(medals[i],
                                      style:
                                          const TextStyle(fontSize: 18)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.darkSlate,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],

          const SizedBox(height: 14),

          // ── Submit button / done badge ─────────────────────────────────────
          SizedBox(
            width: double.infinity,
            child: hasSubmitted
                ? Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.bgMint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_rounded,
                            color: AppTheme.primary, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'Submitted!',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  )
                : ElevatedButton(
                    onPressed: () => showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => _SubmitProofSheet(
                        challenge: challenge,
                        classId: classId,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Submit Proof',
                      style: TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  static Widget _top3Placeholder() => Container(
        width: double.infinity,
        height: 72,
        decoration: BoxDecoration(
          color: AppTheme.bgTint1,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.image_outlined,
            color: AppTheme.gray300, size: 26),
      );

  static void _showPhotoDialog(
      BuildContext context, String url, String name) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                url,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Center(
                  child: Text('Could not load photo',
                      style: TextStyle(color: Colors.white)),
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                      color: Colors.black54, shape: BoxShape.circle),
                  child: const Icon(Icons.close,
                      color: Colors.white, size: 18),
                ),
              ),
            ),
            Positioned(
              bottom: 8,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    name,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Submit proof bottom sheet ─────────────────────────────────────────────────

class _SubmitProofSheet extends ConsumerStatefulWidget {
  final Map<String, dynamic> challenge;
  final String classId;
  const _SubmitProofSheet({required this.challenge, required this.classId});

  @override
  ConsumerState<_SubmitProofSheet> createState() => _SubmitProofSheetState();
}

class _SubmitProofSheetState extends ConsumerState<_SubmitProofSheet> {
  final _descCtrl = TextEditingController();
  File? _imageFile;
  bool _submitting = false;

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (picked != null && mounted) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  Future<void> _submit() async {
    if (_descCtrl.text.trim().isEmpty) return;
    final challengeId = widget.challenge['id'] as String;
    final xpReward    = (widget.challenge['xp_reward'] as num?)?.toInt() ?? 50;

    setState(() => _submitting = true);
    try {
      final isTopThree = await ref.read(submitProofProvider.notifier).submit(
            challengeId: challengeId,
            classId:     widget.classId,
            description: _descCtrl.text.trim(),
            imageFile:   _imageFile,
            xpReward:    xpReward,
          );
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(isTopThree
            ? 'Submitted! You\'re in the top 3 — +${xpReward + 10} XP!'
            : 'Submitted! +$xpReward XP earned!'),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
      ));
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Submit failed: ${e.toString()}'),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom    = MediaQuery.of(context).viewInsets.bottom;
    final title     = widget.challenge['title'] as String? ?? 'Challenge';
    final canSubmit = _descCtrl.text.trim().isNotEmpty;

    return Container(
      margin: EdgeInsets.only(bottom: bottom),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.gray200,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Challenge name
            Row(
              children: [
                const Icon(Icons.flag_rounded,
                    color: AppTheme.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.darkSlate,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Describe what you did and optionally add a photo as proof.',
              style: TextStyle(fontSize: 12, color: AppTheme.gray400),
            ),
            const SizedBox(height: 20),

            // Description field
            const Text(
              'WHAT DID YOU DO?',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppTheme.gray400,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _descCtrl,
              maxLines: 4,
              onChanged: (_) => setState(() {}),
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText:
                    'e.g. I walked to school today and brought a reusable bag…',
                filled: true,
                fillColor: AppTheme.bgTint1,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppTheme.borderLight),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppTheme.borderLight),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                      color: AppTheme.primary, width: 1.5),
                ),
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
            const SizedBox(height: 14),

            // Photo picker
            const Text(
              'PHOTO PROOF (optional)',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppTheme.gray400,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 6),
            GestureDetector(
              onTap: _pickImage,
              child: _imageFile != null
                  ? Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            _imageFile!,
                            height: 160,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _imageFile = null),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close,
                                  color: Colors.white, size: 16),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Container(
                      height: 100,
                      decoration: BoxDecoration(
                        color: AppTheme.bgTint1,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppTheme.borderLight, width: 1.5),
                      ),
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add_photo_alternate_rounded,
                                color: AppTheme.gray400, size: 28),
                            SizedBox(height: 4),
                            Text(
                              'Tap to add photo',
                              style: TextStyle(
                                  fontSize: 12, color: AppTheme.gray400),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 20),

            // Submit button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: canSubmit && !_submitting ? _submit : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppTheme.gray200,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : const Text(
                        'Submit Proof',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
