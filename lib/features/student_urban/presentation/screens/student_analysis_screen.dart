import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/l10n/app_translations.dart';
import '../../../../core/l10n/language_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../features/carbon_engine/carbon_calculator.dart';
import '../../../../shared/providers/user_profile_provider.dart';
import '../providers/dashboard_data_provider.dart';
import '_student_bottom_nav.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Root screen
// ─────────────────────────────────────────────────────────────────────────────
class StudentAnalysisScreen extends ConsumerWidget {
  const StudentAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile  = ref.watch(currentUserProfileProvider).valueOrNull;
    final analysis = ref.watch(weeklyAnalysisProvider).valueOrNull;

    final name   = profile?['display_name'] ?? profile?['username'] ?? 'Student';
    final streak = profile?['current_streak'] as int? ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF8),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _Header(streak: streak, onBack: () => context.go(AppRoutes.studentDashboard)),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: _GreetingBanner(name: name, weekXp: analysis?.weekXp ?? 0),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: _WeeklyImpactCard(analysis: analysis),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: _RealWorldImpactCard(analysis: analysis),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: _RankCard(analysis: analysis),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: _AiInsightsCard(analysis: analysis),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: _PotentialImpactCard(analysis: analysis),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                child: _ClosingBanner(onTap: () => context.go(AppRoutes.studentDashboard)),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const StudentBottomNav(currentIndex: 2),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Header: back button | title + subtitle | streak chip
// ─────────────────────────────────────────────────────────────────────────────
class _Header extends ConsumerWidget {
  final int streak;
  final VoidCallback onBack;
  const _Header({required this.streak, required this.onBack});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: onBack,
            child: Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.borderLight),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4, offset: const Offset(0, 1)),
                ],
              ),
              child: const Icon(Icons.arrow_back_rounded, size: 20, color: AppTheme.darkSlate),
            ),
          ),
          // Title
          Expanded(
            child: Column(
              children: [
                Text(
                  t.aiAnalysisTitle,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.darkSlate),
                ),
                Text(
                  t.aiAnalysisSubtitle,
                  style: TextStyle(fontSize: 11, color: AppTheme.gray400),
                ),
              ],
            ),
          ),
          // Streak chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: AppTheme.bgMint,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: AppTheme.borderMint),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.local_fire_department_rounded,
                    color: AppTheme.primary, size: 15),
                const SizedBox(width: 4),
                Text(
                  '$streak Day Streak',
                  style: const TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.primary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Greeting banner (green gradient card)
// ─────────────────────────────────────────────────────────────────────────────
class _GreetingBanner extends ConsumerWidget {
  final String name;
  final int weekXp;
  const _GreetingBanner({required this.name, required this.weekXp});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, AppTheme.darkTeal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.30),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left: greeting text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: t.aiGreetingPrefix,
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w500, color: Colors.white),
                      ),
                      TextSpan(
                        text: name,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  t.aiGreetingSubtext,
                  style: TextStyle(fontSize: 12, color: Colors.white70, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Right: XP inner card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Column(
              children: [
                Text(
                  t.aiGreetingXpLabel,
                  style: TextStyle(
                      fontSize: 8, fontWeight: FontWeight.w700,
                      color: Colors.white70, letterSpacing: 0.6),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded, color: AppTheme.rankGold, size: 20),
                    const SizedBox(width: 4),
                    Text(
                      '$weekXp XP',
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: 108,
                  child: Text(
                    t.aiGreetingXpCaption,
                    style: TextStyle(fontSize: 9, color: Colors.white70, height: 1.3),
                    textAlign: TextAlign.center,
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

// ─────────────────────────────────────────────────────────────────────────────
// Weekly Impact Overview (white card, 4 stats + data-banner)
// ─────────────────────────────────────────────────────────────────────────────
class _WeeklyImpactCard extends ConsumerWidget {
  final WeeklyAnalysisData? analysis;
  const _WeeklyImpactCard({required this.analysis});

  String _changeCaption(AppTranslations t) {
    final pct = analysis?.co2ChangePercent ?? 0;
    if (pct == 0) return t.aiChangeNone;
    return pct > 0
        ? '+${pct.abs().toStringAsFixed(0)}% ${t.aiChangeUp}'
        : '-${pct.abs().toStringAsFixed(0)}% ${t.aiChangeDown}';
  }

  Color _changeColor() {
    final pct = analysis?.co2ChangePercent ?? 0;
    if (pct == 0) return AppTheme.gray400;
    return pct > 0 ? AppTheme.emerald : const Color(0xFFDC2626);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    final a          = analysis;
    final daysLeft   = (7 - (a?.daysCheckedIn ?? 0)).clamp(0, 7);

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row
          Row(
            children: [
              Expanded(
                child: Text(
                  t.aiWeeklyTitle,
                  style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.darkSlate),
                ),
              ),
              const Icon(Icons.info_outline_rounded, color: AppTheme.gray400, size: 18),
            ],
          ),
          const SizedBox(height: 16),
          // 4-stat row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem(
                icon: Icons.eco_rounded,
                iconColor: AppTheme.emerald,
                iconBg: AppTheme.bgMint,
                label: t.aiStatCarbonLabel,
                value: a != null ? a.co2SavedKg.toStringAsFixed(1) : '--',
                unit: t.aiStatCarbonUnit,
                caption: _changeCaption(t),
                captionColor: _changeColor(),
              ),
              _StatItem(
                icon: Icons.bolt_rounded,
                iconColor: const Color(0xFFD97706),
                iconBg: const Color(0xFFFFFBEB),
                label: t.aiStatEnergyLabel,
                value: a != null ? a.energySavedKwh.toStringAsFixed(1) : '--',
                unit: t.aiStatEnergyUnit,
                caption: t.aiStatEnergyCap,
                captionColor: const Color(0xFFD97706),
              ),
              _StatItem(
                icon: Icons.water_drop_rounded,
                iconColor: AppTheme.infoBlue,
                iconBg: AppTheme.bgBlue,
                label: t.aiStatWaterLabel,
                value: '--',
                unit: t.aiStatWaterUnit,
                caption: t.aiStatWaterCap,
                captionColor: AppTheme.gray400,
              ),
              _StatItem(
                icon: Icons.delete_sweep_rounded,
                iconColor: AppTheme.gray400,
                iconBg: const Color(0xFFF3F4F6),
                label: t.aiStatWasteLabel,
                value: a != null ? a.wasteAvoidedKgCo2.toStringAsFixed(1) : '--',
                unit: t.aiStatWasteUnit,
                caption: t.aiStatWasteCap,
                captionColor: AppTheme.gray400,
              ),
            ],
          ),
          // Data-banner
          if (daysLeft > 0) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: AppTheme.bgMint,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderMint),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, color: AppTheme.primary, size: 15),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${t.aiDataBannerPrefix}$daysLeft${t.aiDataBannerSuffix}',
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.primary, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatItem extends ConsumerWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String value;
  final String unit;
  final String caption;
  final Color captionColor;
  const _StatItem({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.value,
    required this.unit,
    required this.caption,
    required this.captionColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Container(
          width: 38, height: 38,
          decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
          child: Icon(icon, color: iconColor, size: 19),
        ),
        const SizedBox(height: 6),
        Text(label,
            style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: AppTheme.gray400),
            textAlign: TextAlign.center),
        const SizedBox(height: 3),
        Text(value,
            style: const TextStyle(
                fontSize: 17, fontWeight: FontWeight.w900, color: AppTheme.darkSlate)),
        Text(unit,
            style: const TextStyle(fontSize: 8, color: AppTheme.gray400)),
        const SizedBox(height: 2),
        Text(caption,
            style: TextStyle(fontSize: 8, fontWeight: FontWeight.w600, color: captionColor),
            textAlign: TextAlign.center),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Real World Impact (white card, 4 equivalent rows)
// ─────────────────────────────────────────────────────────────────────────────
class _RealWorldImpactCard extends ConsumerWidget {
  final WeeklyAnalysisData? analysis;
  const _RealWorldImpactCard({required this.analysis});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    final co2 = analysis?.co2SavedKg ?? 0.0;
    final kwh = analysis?.energySavedKwh ?? 0.0;

    final phoneCharges = (co2 / ImpactConstants.kgCo2PerPhoneCharge).round();
    final ledHours     = (kwh > 0
        ? (kwh * 1000 / 10).round()            // 10W LED → watt-hours = kWh * 1000 / 10
        : (co2 / ImpactConstants.kgCo2PerLedBulbHour).round());
    final treeWeeks    = (co2 / ImpactConstants.kgCo2PerTreeWeek).toStringAsFixed(1);
    final carKm        = (co2 / ImpactConstants.kgCo2PerCarKm).toStringAsFixed(1);

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.aiRealWorldTitle,
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.darkSlate)),
          const SizedBox(height: 4),
          Text(t.aiRealWorldSubtitle,
              style: TextStyle(fontSize: 12, color: AppTheme.gray400)),
          const SizedBox(height: 16),
          _ImpactRow(
            emoji: '📱',
            iconBg: AppTheme.bgBlue,
            prefix: t.aiPhonePrefix,
            bold: t.aiPhoneBold,
            suffix: ' ($phoneCharges${t.aiPhoneSuffix})',
          ),
          const SizedBox(height: 14),
          _ImpactRow(
            emoji: '💡',
            iconBg: const Color(0xFFFFFBEB),
            prefix: t.aiLedPrefix,
            bold: t.aiLedBold,
            suffix: ' for $ledHours${t.aiLedSuffix}',
          ),
          const SizedBox(height: 14),
          _ImpactRow(
            emoji: '🌳',
            iconBg: AppTheme.bgMint,
            prefix: t.aiTreePrefix,
            bold: t.aiTreeBold,
            suffix: ' ($treeWeeks wk${t.aiTreeSuffix})',
          ),
          const SizedBox(height: 14),
          _ImpactRow(
            emoji: '🚗',
            iconBg: const Color(0xFFF3F4F6),
            prefix: t.aiCarPrefix,
            bold: '$carKm ${t.aiCarBold}',
            suffix: t.aiCarSuffix,
          ),
        ],
      ),
    );
  }
}

class _ImpactRow extends ConsumerWidget {
  final String emoji;
  final Color iconBg;
  final String prefix;
  final String bold;
  final String suffix;
  const _ImpactRow({
    required this.emoji,
    required this.iconBg,
    required this.prefix,
    required this.bold,
    required this.suffix,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12)),
          child: Center(child: Text(emoji, style: const TextStyle(fontSize: 20))),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 13, color: AppTheme.darkSlate, height: 1.4),
              children: [
                TextSpan(text: prefix),
                TextSpan(
                  text: bold,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, color: AppTheme.primary),
                ),
                TextSpan(text: suffix),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Rank card (split two-tone)
// ─────────────────────────────────────────────────────────────────────────────
class _RankCard extends ConsumerWidget {
  final WeeklyAnalysisData? analysis;
  const _RankCard({required this.analysis});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    final a            = analysis;
    final pct          = a?.classPercentileBetter ?? 0;
    final rank         = a?.classRank ?? 1;
    final total        = a?.classTotalStudents ?? 1;
    final topPct       = (100 - pct).clamp(1, 100);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Left (cream/gold tint): percentile
            Expanded(
              child: Container(
                color: const Color(0xFFFFFBEB),
                padding: const EdgeInsets.fromLTRB(16, 18, 12, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      t.aiRankBetterPrefix,
                      style: TextStyle(fontSize: 12, color: AppTheme.gray400),
                    ),
                    Text(
                      '$pct%',
                      style: const TextStyle(
                          fontSize: 38, fontWeight: FontWeight.w900,
                          color: Color(0xFFD97706), height: 1.1),
                    ),
                    Text(
                      t.aiRankBetterSuffix,
                      style: TextStyle(fontSize: 12, color: AppTheme.gray400),
                    ),
                  ],
                ),
              ),
            ),
            // Right (mint): rank
            Expanded(
              child: Container(
                color: AppTheme.bgMint,
                padding: const EdgeInsets.fromLTRB(12, 18, 12, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      t.aiRankLabel,
                      style: TextStyle(
                          fontSize: 9, fontWeight: FontWeight.w700,
                          color: AppTheme.gray400, letterSpacing: 1),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$rank / $total',
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w900, color: AppTheme.primary),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '${t.aiRankTopPrefix}$topPct${t.aiRankTopSuffix}',
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Trophy column
            Container(
              color: AppTheme.bgMint,
              padding: const EdgeInsets.only(right: 16),
              child: const Icon(Icons.emoji_events_rounded, color: AppTheme.primary, size: 32),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// AI Insights & Suggestions (white card)
// ─────────────────────────────────────────────────────────────────────────────
class _AiInsightsCard extends ConsumerWidget {
  final WeeklyAnalysisData? analysis;
  const _AiInsightsCard({required this.analysis});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    final suggestions = analysis?.suggestions ?? [
      AiSuggestion(emoji: '🚶', text: 'Complete a check-in to get personalised AI suggestions.'),
    ];

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.aiInsightsTitle,
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.darkSlate)),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon column
              Column(
                children: [
                  Container(
                    width: 48, height: 48,
                    decoration: const BoxDecoration(
                        color: AppTheme.bgMint, shape: BoxShape.circle),
                    child: const Icon(Icons.tips_and_updates_rounded,
                        color: AppTheme.primary, size: 24),
                  ),
                  const SizedBox(height: 6),
                  Text(t.aiInsightsLabel,
                      style: TextStyle(
                          fontSize: 9, fontWeight: FontWeight.w700, color: AppTheme.primary)),
                ],
              ),
              // Divider
              Container(
                width: 1, height: 90,
                margin: const EdgeInsets.symmetric(horizontal: 14),
                color: AppTheme.borderLight,
              ),
              // Suggestions list
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: suggestions.map((s) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.emoji, style: const TextStyle(fontSize: 17)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(s.text,
                                style: const TextStyle(
                                    fontSize: 13, color: AppTheme.darkSlate, height: 1.4)),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Potential Weekly Impact (light green card)
// ─────────────────────────────────────────────────────────────────────────────
class _PotentialImpactCard extends ConsumerWidget {
  final WeeklyAnalysisData? analysis;
  const _PotentialImpactCard({required this.analysis});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    final co2   = analysis?.potentialCo2SaveKg ?? 0.0;
    final kwh   = analysis?.potentialEnergySaveKwh ?? 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.bgMint,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderMint),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.aiPotentialTitle,
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.darkSlate)),
          const SizedBox(height: 4),
          Text(t.aiPotentialSubtitle,
              style: TextStyle(fontSize: 12, color: AppTheme.gray400)),
          const SizedBox(height: 16),
          _PotentialRow(
            icon: Icons.eco_rounded,
            iconColor: AppTheme.emerald,
            iconBg: AppTheme.primary.withValues(alpha: 0.12),
            label: t.aiPotentialCo2,
            value: co2 > 0 ? '-${co2.toStringAsFixed(1)} kg' : '--',
          ),
          const SizedBox(height: 10),
          _PotentialRow(
            icon: Icons.bolt_rounded,
            iconColor: const Color(0xFFD97706),
            iconBg: const Color(0xFFFFFBEB),
            label: t.aiPotentialEnergy,
            value: kwh > 0 ? '+${kwh.toStringAsFixed(1)} kWh' : '--',
          ),
          const SizedBox(height: 10),
          _PotentialRow(
            icon: Icons.water_drop_rounded,
            iconColor: AppTheme.infoBlue,
            iconBg: AppTheme.bgBlue,
            label: t.aiPotentialWater,
            value: t.aiPotentialNa,
          ),
        ],
      ),
    );
  }
}

class _PotentialRow extends ConsumerWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String value;
  const _PotentialRow({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
          child: Icon(icon, color: iconColor, size: 16),
        ),
        const SizedBox(width: 12),
        Text(label,
            style: const TextStyle(
                fontSize: 12, fontWeight: FontWeight.w700,
                color: AppTheme.darkSlate, letterSpacing: 0.5)),
        const Spacer(),
        Text(value,
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.darkSlate)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Closing banner
// ─────────────────────────────────────────────────────────────────────────────
class _ClosingBanner extends ConsumerWidget {
  final VoidCallback onTap;
  const _ClosingBanner({required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    return _Card(
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52, height: 52,
                decoration: const BoxDecoration(
                    color: AppTheme.bgMint, shape: BoxShape.circle),
                child: const Icon(Icons.public_rounded, color: AppTheme.primary, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.aiClosingHeading,
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w800,
                            color: AppTheme.darkSlate, height: 1.4)),
                    SizedBox(height: 6),
                    Text(t.aiClosingSubtext,
                        style: TextStyle(
                            fontSize: 12, color: AppTheme.gray400, height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: Text(
                t.aiClosingButton,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            t.aiClosingCaption,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w700,
                color: AppTheme.gray400, letterSpacing: 1.2),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared card container
// ─────────────────────────────────────────────────────────────────────────────
class _Card extends ConsumerWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
      child: child,
    );
  }
}
