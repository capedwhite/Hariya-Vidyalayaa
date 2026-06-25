import 'dart:io';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/app_theme.dart';
import '../../../../generated/l10n/app_localizations.dart';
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
                child: _ClassTransportPieCard(),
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

// ── Header ────────────────────────────────────────────────────────────────────

class _ClassHeader extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final participationAsync = ref.watch(classParticipationProvider);
    final participation = participationAsync.valueOrNull ?? ClassParticipation.empty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.classTitle,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.darkSlate,
                  ),
                ),
                Text(
                  participation.totalStudents > 0
                      ? l.classStudentsCount(participation.totalStudents)
                      : l.classYourClass,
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
                Text(
                  l.classThisWeek,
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
  }
}

// ── Stats row ─────────────────────────────────────────────────────────────────

class _ClassStatsRow extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final statsAsync         = ref.watch(classStatsProvider);
    final participationAsync = ref.watch(classParticipationProvider);

    final stats         = statsAsync.valueOrNull ?? ClassStatsData.empty;
    final participation = participationAsync.valueOrNull ?? ClassParticipation.empty;

    final rankStr = stats.classRank == 0 ? '—' : '#${stats.classRank}';
    final pctStr  = participation.totalStudents == 0
        ? '0%'
        : '${(participation.rate * 100).round()}%';
    final co2Str  = '${stats.weekCo2.toStringAsFixed(1)} kg';

    return Row(
      children: [
        _StatChip(
          label: l.classRank,
          value: rankStr,
          icon: Icons.emoji_events_rounded,
          color: AppTheme.rankGold,
        ),
        const SizedBox(width: 10),
        _StatChip(
          label: l.classCheckInRate,
          value: pctStr,
          icon: Icons.check_circle_rounded,
          color: AppTheme.primary,
        ),
        const SizedBox(width: 10),
        _StatChip(
          label: l.classCo2Saved,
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
              style: const TextStyle(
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

// ── Carbon card (green hero) ──────────────────────────────────────────────────

class _ClassCarbonCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final statsAsync         = ref.watch(classStatsProvider);
    final participationAsync = ref.watch(classParticipationProvider);

    final stats         = statsAsync.valueOrNull ?? ClassStatsData.empty;
    final participation = participationAsync.valueOrNull ?? ClassParticipation.empty;

    final co2Str = '${stats.weekCo2.toStringAsFixed(1)} kg';
    final pctStr = participation.totalStudents == 0
        ? '0%'
        : '${(participation.rate * 100).round()}%';
    final pctVal = participation.rate.clamp(0.0, 1.0);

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
            l.classCarbonImpact,
            style: const TextStyle(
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
          Text(
            l.classCo2ThisWeek,
            style: const TextStyle(fontSize: 13, color: Colors.white70),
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
            '$pctStr of class has checked in (cumulative)',
            style: const TextStyle(fontSize: 11, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

// ── Leaderboard card (with weekly metrics panel at top) ───────────────────────

class _LeaderboardCard extends ConsumerStatefulWidget {
  @override
  ConsumerState<_LeaderboardCard> createState() => _LeaderboardCardState();
}

class _LeaderboardCardState extends ConsumerState<_LeaderboardCard> {
  bool _schoolScope = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final profile   = ref.watch(currentUserProfileProvider).valueOrNull;
    final myId      = profile?['id'] as String? ?? '';
    final myUsername = (profile?['display_name'] ?? profile?['username'] ?? '') as String;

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
          // ── Title + scope toggle ──────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Text(
                  l.classLeaderboard,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.darkSlate,
                  ),
                ),
                const Spacer(),
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.gray200,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ScopeBtn(
                        label: l.classScopeClass,
                        active: !_schoolScope,
                        onTap: () => setState(() => _schoolScope = false),
                      ),
                      _ScopeBtn(
                        label: l.classScopeSchool,
                        active: _schoolScope,
                        onTap: () => setState(() => _schoolScope = true),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Weekly metrics panel (class scope only) ───────────────────────
          if (!_schoolScope) const _ClassWeeklyMetricsPanel(),

          const SizedBox(height: 8),

          // ── Student rows ──────────────────────────────────────────────────
          listAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) => Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l.leaderboardLoadError,
                  style: const TextStyle(color: AppTheme.gray400)),
            ),
            data: (students) {
              if (students.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Text(l.leaderboardNoStudents,
                      style: const TextStyle(color: AppTheme.gray400)),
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

// ── Weekly metrics panel ──────────────────────────────────────────────────────

class _ClassWeeklyMetricsPanel extends ConsumerWidget {
  const _ClassWeeklyMetricsPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final metricsAsync = ref.watch(classWeeklyMetricsProvider);
    final m = metricsAsync.valueOrNull ?? ClassWeeklyMetrics.empty;
    final goalProgress = m.weeklyGoalKg > 0
        ? (m.co2SavedKg / m.weeklyGoalKg).clamp(0.0, 1.0)
        : 0.0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 4 stat tiles
          Row(
            children: [
              _MetricTile(
                icon: Icons.eco_rounded,
                color: AppTheme.emerald,
                value: '${m.co2SavedKg.toStringAsFixed(1)} kg',
                label: l.classMetricCo2Saved,
              ),
              const SizedBox(width: 8),
              _MetricTile(
                icon: Icons.directions_walk_rounded,
                color: AppTheme.primary,
                value: '${m.greenTrips}',
                label: l.classMetricGreenTrips,
              ),
              const SizedBox(width: 8),
              _MetricTile(
                icon: Icons.quiz_rounded,
                color: AppTheme.infoBlue,
                value: '${m.quizzesPassed}',
                label: l.classMetricQuizzesPassed,
              ),
              const SizedBox(width: 8),
              _MetricTile(
                icon: Icons.park_rounded,
                color: const Color(0xFF16A34A),
                value: m.treesEquivalent.toStringAsFixed(1),
                label: l.classMetricTreesEquiv,
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Weekly CO2 goal progress bar
          Row(
            children: [
              const Icon(Icons.flag_rounded, color: AppTheme.emerald, size: 14),
              const SizedBox(width: 4),
              Text(
                l.classWeeklyGoalLabel(m.co2SavedKg.toStringAsFixed(1), m.weeklyGoalKg.toStringAsFixed(0)),
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.darkSlate),
              ),
              const Spacer(),
              Text(
                '${(goalProgress * 100).round()}%',
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.emerald),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: goalProgress,
              minHeight: 8,
              backgroundColor: AppTheme.gray200,
              valueColor:
                  const AlwaysStoppedAnimation(AppTheme.emerald),
            ),
          ),
          const Divider(height: 24),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;
  const _MetricTile(
      {required this.icon,
      required this.color,
      required this.value,
      required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.18)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: color,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w600,
                color: AppTheme.gray400,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Scope toggle button ───────────────────────────────────────────────────────

class _ScopeBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _ScopeBtn(
      {required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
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

// ── Leaderboard row ───────────────────────────────────────────────────────────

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

// ── Class transport mode pie chart ────────────────────────────────────────────

const _kTransportColors = <String, Color>{
  'walking':          Color(0xFF16A34A),
  'cycling':          Color(0xFF0EA5E9),
  'microbus':         Color(0xFFF59E0B),
  'bus':              Color(0xFF8B5CF6),
  'private_vehicle':  Color(0xFFEF4444),
  'motorbike':        Color(0xFFEC4899),
  'unknown':          Color(0xFF9CA3AF),
};


class _ClassTransportPieCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final breakdownAsync = ref.watch(classTransportBreakdownProvider);
    final breakdown      = breakdownAsync.valueOrNull ?? {};
    final total          = breakdown.values.fold(0, (s, v) => s + v);
    final transportLabels = {
      'walking':         l.transportWalk,
      'cycling':         l.transportCycle,
      'microbus':        l.transportMicrobus,
      'bus':             l.transportBus,
      'private_vehicle': l.transportCar,
      'motorbike':       l.transportMotorbike,
      'unknown':         l.transportOther,
    };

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
            l.classTransportTitle,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.darkSlate,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            l.classTransportSubtitle,
            style: const TextStyle(fontSize: 11, color: AppTheme.gray400),
          ),
          const SizedBox(height: 16),
          if (breakdownAsync.isLoading)
            const Center(
                child: CircularProgressIndicator(color: AppTheme.primary))
          else if (total == 0)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  l.classNoCheckinsYet,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: AppTheme.gray400),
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
                      sections: breakdown.entries.map((e) {
                        final color = _kTransportColors[e.key] ??
                            const Color(0xFF9CA3AF);
                        return PieChartSectionData(
                          value: e.value.toDouble(),
                          color: color,
                          title: '',
                          radius: 30,
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...breakdown.entries.map((e) {
                        final color = _kTransportColors[e.key] ??
                            const Color(0xFF9CA3AF);
                        final label =
                            transportLabels[e.key] ?? e.key;
                        final pct = total > 0
                            ? (e.value / total * 100).round()
                            : 0;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(label,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.darkSlate)),
                              ),
                              Text(
                                '$pct% (${e.value})',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: color,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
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

// ── Motivational banner ───────────────────────────────────────────────────────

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
    final participation = ref.watch(classParticipationProvider).valueOrNull
        ?? ClassParticipation.empty;
    final pct = (participation.rate * 100).round();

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

    final msgIdx =
        DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays %
            _messages.length;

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
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              participation.totalStudents == 0
                  ? '0% class has checked in'
                  : '$pct% of class has checked in',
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

// ── Class challenges section ──────────────────────────────────────────────────

class _ClassChallengesSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile    = ref.watch(currentUserProfileProvider).valueOrNull;
    final classId    = profile?['class_id'] as String? ?? '';
    final async      = ref.watch(studentChallengesProvider);
    final challenges = async.valueOrNull ?? [];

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
        if (async.isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: CircularProgressIndicator(color: AppTheme.primary),
            ),
          )
        else if (challenges.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: Column(
              children: [
                Icon(Icons.assignment_outlined,
                    color: AppTheme.gray300, size: 40),
                const SizedBox(height: 12),
                const Text(
                  'No challenges added by teacher yet',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.gray400,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Check back later — your teacher will add eco-challenges here.',
                  style: TextStyle(fontSize: 12, color: AppTheme.gray400),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          ...challenges.map((c) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ChallengeSubmissionCard(
                    challenge: c, classId: classId),
              )),
      ],
    );
  }
}

// ── Individual challenge submission card ──────────────────────────────────────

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
    final totalStudents  =
        (ref.watch(classParticipationProvider).valueOrNull ?? ClassParticipation.empty)
            .totalStudents;
    final submittedCount = submissions.length;
    final submitRate     =
        totalStudents > 0 ? submittedCount / totalStudents : 0.0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: hasSubmitted
                ? AppTheme.borderMint
                : AppTheme.borderLight),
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
        children: [
          // Card header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.bgMint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.eco_rounded,
                      color: AppTheme.primary, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.darkSlate,
                        ),
                      ),
                      if (description != null)
                        Text(
                          description,
                          style: const TextStyle(
                              fontSize: 11, color: AppTheme.gray400),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.bgMint,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.borderMint),
                  ),
                  child: Text(
                    '+$xpReward XP',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Class progress bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '$submittedCount of $totalStudents submitted',
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.gray400),
                    ),
                    const Spacer(),
                    Text(
                      '${(submitRate * 100).round()}%',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: submitRate,
                    minHeight: 6,
                    backgroundColor: AppTheme.gray200,
                    valueColor:
                        const AlwaysStoppedAnimation(AppTheme.primary),
                  ),
                ),
              ],
            ),
          ),
          // Submit button
          Padding(
            padding: const EdgeInsets.all(16),
            child: _SubmitButton(
                challengeId: challengeId,
                classId: classId,
                hasSubmitted: hasSubmitted,
                xpReward: xpReward),
          ),
        ],
      ),
    );
  }
}

class _SubmitButton extends ConsumerStatefulWidget {
  final String challengeId;
  final String classId;
  final bool hasSubmitted;
  final int xpReward;
  const _SubmitButton(
      {required this.challengeId,
      required this.classId,
      required this.hasSubmitted,
      required this.xpReward});

  @override
  ConsumerState<_SubmitButton> createState() => _SubmitButtonState();
}

class _SubmitButtonState extends ConsumerState<_SubmitButton> {
  File? _photo;
  bool _submitting = false;

  Future<void> _pickAndSubmit() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    setState(() {
      _photo = File(picked.path);
      _submitting = true;
    });
    try {
      await ref.read(submitProofProvider.notifier).submit(
            classId: widget.classId,
            challengeId: widget.challengeId,
            description: 'Eco-challenge completed',
            imageFile: _photo,
            xpReward: widget.xpReward,
          );
      if (mounted) {
        final l = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.classSubmittedSuccess)),
        );
      }
    } catch (e) {
      if (mounted) {
        final l = AppLocalizations.of(context);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.classSubmitError(e.toString()))));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.hasSubmitted) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.bgMint,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderMint),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_rounded,
                color: AppTheme.primary, size: 16),
            SizedBox(width: 6),
            Text(
              'Submitted — awaiting review',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
              ),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _submitting ? null : _pickAndSubmit,
        icon: _submitting
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            : const Icon(Icons.camera_alt_rounded, size: 16),
        label: Text(_submitting ? 'Submitting…' : 'Submit with Photo'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(
              fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
