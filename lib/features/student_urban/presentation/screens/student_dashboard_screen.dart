import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/l10n/language_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../carbon_engine/carbon_calculator.dart';
import '../../../../shared/isar_collections/isar_daily_log.dart';
import '../../../../shared/providers/realtime_xp_provider.dart';
import '../../../../shared/providers/user_profile_provider.dart';
import '../../../../shared/widgets/lang_toggle.dart';
import '../providers/dashboard_data_provider.dart';
import '../providers/weekly_check_in_provider.dart';
import '_student_bottom_nav.dart';

class StudentDashboardScreen extends ConsumerWidget {
  const StudentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keep real-time XP subscription alive while dashboard is visible
    ref.watch(realtimeXpProvider);
    final profileAsync = ref.watch(currentUserProfileProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (profile) => _DashboardBody(profile: profile),
      ),
      bottomNavigationBar: const StudentBottomNav(currentIndex: 0),
    );
  }
}

class _DashboardBody extends ConsumerWidget {
  final Map<String, dynamic>? profile;
  const _DashboardBody({required this.profile});

  String get displayName => profile?['display_name'] ?? profile?['username'] ?? 'Student';
  String get classId     => profile?['class_id']?.toString() ?? '—';
  int    get totalXp     => profile?['total_xp'] ?? 0;
  int    get streak      => profile?['current_streak'] ?? 0;
  String get level       => profile?['climate_level'] ?? 'New Warrior';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CustomScrollView(
      slivers: [
        // ── App bar / header ─────────────────────────────────────────────
        SliverToBoxAdapter(child: _Header(name: displayName, level: level)),

        // ── Impact overview card ──────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            child: _ImpactCard(xp: totalXp, streak: streak, level: level),
          ),
        ),

        // ── Quick actions ─────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: _QuickActions(),
          ),
        ),

        // ── Sustainability score ──────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: const _SustainabilityScore(),
          ),
        ),

        // ── Weekly impact chart ───────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: const _WeeklyChart(),
          ),
        ),

        // ── Today's challenge ─────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: const _TodayChallenge(),
          ),
        ),

        // ── Weekly check-in card ──────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            child: const _WeeklyCheckInCard(),
          ),
        ),
      ],
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────
class _Header extends ConsumerWidget {
  final String name;
  final String level;
  const _Header({required this.name, required this.level});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
      color: const Color(0xFFF8FAFC),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.bgTint2,
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.primary, width: 2),
            ),
            child: const Icon(Icons.person_rounded,
                color: AppTheme.primary, size: 28),
          ),
          const SizedBox(width: 12),
          // Name + grade
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.darkSlate,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      'Grade 8 • Class 8-A',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.gray400,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.bgMint,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        level,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Notification bell
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: const Icon(Icons.notifications_outlined,
                color: AppTheme.darkSlate, size: 22),
          ),
          const SizedBox(width: 8),
          const LangToggle(),
        ],
      ),
    );
  }
}

// ── Impact overview card ──────────────────────────────────────────────────────
class _ImpactCard extends ConsumerWidget {
  final int xp;
  final int streak;
  final String level;
  const _ImpactCard({required this.xp, required this.streak, required this.level});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);

    // Total CO2 = daily logs this week + weekly household check-in (if submitted)
    final logsAsync = ref.watch(weekLogsProvider);
    final weeklyResult = ref.watch(weeklyCheckInProvider).result;
    final co2Label = logsAsync.when(
      data: (logs) {
        final dailyCo2 = logs.fold(0.0, (s, l) => s + l.co2Kg);
        final householdCo2 = weeklyResult?.totalKg ?? 0.0;
        return '${(dailyCo2 + householdCo2).toStringAsFixed(1)} kg';
      },
      loading: () => '— kg',
      error: (_, _) => '— kg',
    );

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
            t.dashboardImpact,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.white70,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _ImpactStat(label: t.dashboardCo2Saved, value: co2Label),
              _ImpactStat(label: t.dashboardXp, value: '$xp'),
              _ImpactStat(label: t.dashboardStreak, value: '$streak days'),
              _ImpactStat(label: t.dashboardBadge, value: level),
            ],
          ),
        ],
      ),
    );
  }
}

class _ImpactStat extends ConsumerWidget {
  final String label;
  final String value;
  const _ImpactStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.white60,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Quick actions ─────────────────────────────────────────────────────────────
class _QuickActions extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(t.dashboardQuickActions),
        const SizedBox(height: 12),
        Row(
          children: [
            _ActionBtn(
              icon: Icons.check_circle_outline_rounded,
              label: t.dashboardCheckIn,
              color: AppTheme.primary,
              onTap: () => context.go(AppRoutes.studentCheckIn),
            ),
            const SizedBox(width: 10),
            _ActionBtn(
              icon: Icons.quiz_outlined,
              label: t.dashboardQuiz,
              color: AppTheme.infoBlue,
              onTap: () => context.go(AppRoutes.studentLearn),
            ),
            const SizedBox(width: 10),
            _ActionBtn(
              icon: Icons.emoji_events_outlined,
              label: t.dashboardRanking,
              color: AppTheme.gold,
              onTap: () => context.go(AppRoutes.studentClass),
            ),
            const SizedBox(width: 10),
            _ActionBtn(
              icon: Icons.person_outline_rounded,
              label: t.dashboardProfile,
              color: AppTheme.emerald,
              onTap: () => context.go(AppRoutes.studentProfile),
            ),
          ],
        ),
      ],
    );
  }
}

class _ActionBtn extends ConsumerWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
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
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.darkSlate,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Sustainability score ──────────────────────────────────────────────────────

double _transportLegScore(String mode) {
  switch (mode) {
    case 'walking':          return 1.00;
    case 'cycling':          return 1.00;
    case 'microbus':         return 0.50;
    case 'bus':              return 0.50;
    case 'motorbike':        return 0.25;
    case 'private_vehicle':  return 0.00;
    default:                 return 0.00;
  }
}

double _dayTransportScore(IsarDailyLog log) {
  final toScore = _transportLegScore(log.transportMode);
  final home    = log.transportHome;
  if (home.isEmpty) return toScore;
  return (toScore + _transportLegScore(home)) / 2;
}

double _foodScore(String mealType) {
  switch (mealType) {
    case 'vegan':       return 1.0;
    case 'vegetarian':  return 0.7;
    default:            return 0.0;
  }
}

double _wasteScore(String wasteAction) {
  switch (wasteAction) {
    case 'low':    return 1.0;
    case 'medium': return 0.5;
    default:       return 0.0;
  }
}

class _SustainabilityScore extends ConsumerWidget {
  const _SustainabilityScore();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    final logsAsync = ref.watch(weekLogsProvider);

    return logsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (logs) {
        final n = logs.length;
        final transport = n == 0
            ? 0.0
            : logs.map(_dayTransportScore).reduce((a, b) => a + b) / n;
        final food = n == 0
            ? 0.0
            : logs.map((l) => _foodScore(l.mealType)).reduce((a, b) => a + b) / n;
        final waste = n == 0
            ? 0.0
            : logs.map((l) => _wasteScore(l.wasteAction)).reduce((a, b) => a + b) / n;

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
              _SectionTitle(t.dashboardScore),
              const SizedBox(height: 4),
              Text(
                n == 0 ? 'Complete a check-in to see your scores' : 'Based on last $n check-ins',
                style: const TextStyle(fontSize: 11, color: AppTheme.gray400),
              ),
              const SizedBox(height: 16),
              _ScoreBar(label: 'Transport', value: transport, color: AppTheme.primary),
              const SizedBox(height: 12),
              _ScoreBar(label: 'Food',      value: food,      color: const Color(0xFF14B8A6)),
              const SizedBox(height: 12),
              _ScoreBar(label: 'Waste',     value: waste,     color: const Color(0xFFA855F7)),
            ],
          ),
        );
      },
    );
  }
}

class _ScoreBar extends ConsumerWidget {
  final String label;
  final double value;
  final Color color;
  const _ScoreBar({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.darkSlate,
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 8,
              backgroundColor: AppTheme.gray200,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${(value * 100).round()}',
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

// ── Weekly emission savings bar chart ────────────────────────────────────────
class _WeeklyChart extends ConsumerWidget {
  const _WeeklyChart();

  static const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    final logsAsync = ref.watch(weekLogsProvider);

    return logsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (e, _) => const SizedBox.shrink(),
      data: (logs) {
        // Build day → co2 produced map
        final dayMap = <String, double>{};
        final checkedDays = <String>{};
        for (final log in logs) {
          dayMap[log.date] = (dayMap[log.date] ?? 0) + log.co2Kg;
          checkedDays.add(log.date);
        }

        // Convert to savings: only days with a check-in get a non-zero value
        final today = DateTime.now();
        final entries = List.generate(7, (i) {
          final d   = today.subtract(Duration(days: 6 - i));
          final key = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
          final produced = dayMap[key] ?? 0.0;
          final saved = checkedDays.contains(key)
              ? (CarbonCalculator.baseline - produced).clamp(0.0, CarbonCalculator.baseline)
              : 0.0;
          return (label: _dayNames[d.weekday - 1], value: saved, hasData: checkedDays.contains(key));
        });

        final totalSaved = entries.fold(0.0, (s, e) => s + e.value);
        final maxY = entries.map((e) => e.value).fold(CarbonCalculator.baseline, (a, b) => a > b ? a : b) * 1.25;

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
                  Expanded(child: _SectionTitle(t.dashboardWeekly)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.bgMint,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.eco_rounded, color: AppTheme.primary, size: 13),
                        const SizedBox(width: 4),
                        Text(
                          totalSaved == 0 ? '0.0 kg saved' : '${totalSaved.toStringAsFixed(1)} kg saved',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                totalSaved == 0
                    ? 'Complete check-ins to see your savings'
                    : 'CO₂ saved vs daily baseline this week',
                style: const TextStyle(fontSize: 12, color: AppTheme.gray400, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 130,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: maxY,
                    barTouchData: BarTouchData(
                      enabled: true,
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipColor: (_) => AppTheme.darkSlate,
                        tooltipRoundedRadius: 8,
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          final e = entries[group.x];
                          return BarTooltipItem(
                            e.hasData
                                ? '${e.value.toStringAsFixed(1)} kg\nsaved'
                                : 'No check-in',
                            const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          );
                        },
                      ),
                    ),
                    titlesData: FlTitlesData(
                      leftTitles:   AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles:  AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles:    AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 28,
                          getTitlesWidget: (v, _) {
                            final i = v.toInt();
                            if (i < 0 || i >= entries.length) return const SizedBox.shrink();
                            final isToday = i == 6;
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                entries[i].label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                                  color: isToday ? AppTheme.primary : AppTheme.gray400,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    gridData:   FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    barGroups: List.generate(
                      entries.length,
                      (i) {
                        final e = entries[i];
                        final isToday = i == 6;
                        Color barColor;
                        if (!e.hasData) {
                          barColor = AppTheme.gray200;
                        } else if (e.value > 0) {
                          barColor = isToday ? AppTheme.primary : AppTheme.emerald;
                        } else {
                          barColor = const Color(0xFFFCA5A5); // light red — high emissions day
                        }
                        return BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: e.hasData ? (e.value == 0 ? 0.08 : e.value) : 0.08,
                              color: barColor,
                              width: 26,
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(7)),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Legend
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ChartLegend(color: AppTheme.emerald, label: 'CO₂ saved'),
                  const SizedBox(width: 16),
                  _ChartLegend(color: const Color(0xFFFCA5A5), label: 'High emissions'),
                  const SizedBox(width: 16),
                  _ChartLegend(color: AppTheme.gray200, label: 'No data'),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ChartLegend extends ConsumerWidget {
  final Color color;
  final String label;
  const _ChartLegend({required this.color, required this.label});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.gray400, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

// ── Today's challenge ─────────────────────────────────────────────────────────
class _TodayChallenge extends ConsumerWidget {
  const _TodayChallenge();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.bgMint, AppTheme.bgTint1],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderMint),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.directions_bike_rounded,
                    color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.dashboardChallenge,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Walk or cycle to school',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.darkSlate,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Skip the bus just once today and earn bonus XP',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.gray400,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              // XP chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  t.dashboardChallengeXp,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Start Now button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => context.go(AppRoutes.studentCheckIn),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: Text(
                t.dashboardStartNow,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          // XP earn hint below button
          Center(
            child: Text(
              '${t.dashboardChallengeEarn} ${t.dashboardChallengeXp} by completing today\'s check-in',
              style: TextStyle(
                fontSize: 11,
                color: AppTheme.primary,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Section title ─────────────────────────────────────────────────────────────
class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: AppTheme.darkSlate,
        ),
      );
}

// ── Weekly check-in card ──────────────────────────────────────────────────────
class _WeeklyCheckInCard extends ConsumerWidget {
  const _WeeklyCheckInCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final submitted = ref.watch(weeklySubmittedProvider);
    final result    = ref.watch(weeklyCheckInProvider).result;
    final isFriday  = DateTime.now().weekday == DateTime.friday;

    // Determine next Friday label
    final now = DateTime.now();
    final daysUntil = (DateTime.friday - now.weekday + 7) % 7;
    final nextFriday = now.add(Duration(days: daysUntil));
    final fridayLabel = isFriday
        ? 'Due today'
        : 'Due ${_dayName(nextFriday.weekday)}, ${nextFriday.day} ${_month(nextFriday.month)}';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: submitted ? AppTheme.borderMint : AppTheme.borderLight,
        ),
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
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: submitted ? AppTheme.bgMint : AppTheme.bgBlue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  submitted
                      ? Icons.check_circle_rounded
                      : Icons.calendar_month_rounded,
                  color: submitted ? AppTheme.primary : AppTheme.infoBlue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Weekly Check-in',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.darkSlate,
                      ),
                    ),
                    Text(
                      submitted
                          ? 'Completed this week'
                          : fridayLabel,
                      style: TextStyle(
                        fontSize: 11,
                        color: submitted ? AppTheme.primary : AppTheme.gray400,
                        fontWeight: submitted
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              if (submitted && result != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppTheme.bgMint,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.borderMint),
                  ),
                  child: Text(
                    '${result.totalKg.toStringAsFixed(1)} kg',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
            ],
          ),
          if (!submitted) ...[
            const SizedBox(height: 10),
            Text(
              'Track laundry, shopping, water use, and screen time to see your weekly household carbon footprint.',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.gray400,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: GestureDetector(
              onTap: () => context.go(AppRoutes.weeklyCheckin),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: submitted ? AppTheme.bgPage : AppTheme.primary,
                  borderRadius: BorderRadius.circular(12),
                  border: submitted
                      ? Border.all(color: AppTheme.borderLight)
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      submitted
                          ? Icons.visibility_rounded
                          : Icons.edit_note_rounded,
                      color: submitted
                          ? AppTheme.darkSlate
                          : Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      submitted ? 'View Result' : 'Start Weekly Check-in',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: submitted
                            ? AppTheme.darkSlate
                            : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _dayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  static String _month(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return months[month - 1];
  }
}
