import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/l10n/language_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/lang_toggle.dart';
import '../../../../features/carbon_engine/carbon_calculator.dart';
import '../../../../shared/providers/user_profile_provider.dart';
import '../../data/student_gemini_service.dart';
import '../providers/dashboard_data_provider.dart';
import '_student_bottom_nav.dart';

class StudentAnalysisScreen extends ConsumerWidget {
  const StudentAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t        = ref.watch(appTranslationsProvider);
    final profile  = ref.watch(currentUserProfileProvider).valueOrNull;
    final logsAsync = ref.watch(weekLogsProvider);
    final streak   = profile?['current_streak'] as int? ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF8),
      body: SafeArea(
        child: Column(
          children: [
            _Header(streak: streak, onBack: () => context.go(AppRoutes.studentDashboard)),
            Expanded(
              child: logsAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppTheme.primary),
                ),
                error: (_, _) => Center(
                  child: Text(t.analysisLoadError,
                      style: const TextStyle(color: AppTheme.textMuted)),
                ),
                data: (logs) => logs.isEmpty
                    ? _EmptyState(onCheckIn: () => context.go(AppRoutes.studentCheckIn))
                    : _AnalysisBody(logs: logs),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const StudentBottomNav(currentIndex: 2),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────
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
          Expanded(
            child: Column(
              children: [
                Text(t.aiAnalysisTitle,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800,
                        color: AppTheme.darkSlate)),
                Text(t.analysisWeeklyReport,
                    style: const TextStyle(fontSize: 11, color: AppTheme.gray400)),
              ],
            ),
          ),
          const LangToggle(),
          const SizedBox(width: 8),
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
                Text('$streak ${t.analysisDayStreak}',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                        color: AppTheme.primary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────
class _EmptyState extends ConsumerWidget {
  final VoidCallback onCheckIn;
  const _EmptyState({required this.onCheckIn});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80, height: 80,
              decoration: const BoxDecoration(
                  color: AppTheme.bgMint, shape: BoxShape.circle),
              child: const Icon(Icons.eco_rounded, color: AppTheme.primary, size: 40),
            ),
            const SizedBox(height: 24),
            Text(t.analysisNoData,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800,
                    color: AppTheme.darkSlate)),
            const SizedBox(height: 10),
            Text(
              t.analysisNoDataSub,
              style: const TextStyle(fontSize: 14, color: AppTheme.textMuted, height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: onCheckIn,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(t.analysisStartCheckIn,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Full analysis body ────────────────────────────────────────────────────────
class _AnalysisBody extends ConsumerWidget {
  final List logs;
  const _AnalysisBody({required this.logs});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t            = ref.watch(appTranslationsProvider);
    final analysisAsync = ref.watch(weeklyAnalysisProvider);
    final geminiAsync   = ref.watch(geminiAnalysisProvider);

    return analysisAsync.when(
      loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.primary)),
      error: (_, _) => Center(
          child: Text(t.analysisAnalysisError,
              style: const TextStyle(color: AppTheme.textMuted))),
      data: (analysis) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          _WeeklyImpactCard(analysis: analysis),
          const SizedBox(height: 16),
          _RealWorldImpactCard(analysis: analysis),
          const SizedBox(height: 16),
          _SuggestionsCard(geminiAsync: geminiAsync),
          const SizedBox(height: 16),
          _MotivationalCard(geminiAsync: geminiAsync),
        ],
      ),
    );
  }
}

// ── Weekly Impact Card ────────────────────────────────────────────────────────
class _WeeklyImpactCard extends ConsumerWidget {
  final WeeklyAnalysisData analysis;
  const _WeeklyImpactCard({required this.analysis});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    final a = analysis;
    final total     = a.weekTotalCo2Kg;
    final saved     = a.co2SavedKg;
    final days      = a.daysCheckedIn;
    final xp        = a.weekXp;
    final transport = a.weekTransportCo2Kg;
    final food      = a.weekFoodCo2Kg;
    final waste     = a.weekWasteCo2Kg;
    final pct       = a.co2ChangePercent;

    final changeLabel = pct == 0
        ? t.analysisSameLastWeek
        : pct > 0
            ? '${pct.abs().toStringAsFixed(0)}${t.analysisBetterLastWk}'
            : '${pct.abs().toStringAsFixed(0)}${t.analysisWorseLastWk}';
    final changeColor = pct >= 0 ? AppTheme.emerald : const Color(0xFFDC2626);

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32, height: 32,
                decoration: const BoxDecoration(
                    color: AppTheme.bgMint, shape: BoxShape.circle),
                child: const Icon(Icons.bar_chart_rounded,
                    color: AppTheme.primary, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(t.analysisWeeklyImpact,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800,
                        color: AppTheme.darkSlate)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: changeColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(changeLabel,
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
                        color: changeColor)),
              ),
            ],
          ),
          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(child: _StatBox(
                label: t.analysisCo2Produced,
                value: '${total.toStringAsFixed(2)} kg',
                icon: Icons.co2_rounded,
                iconColor: const Color(0xFFDC2626),
                iconBg: const Color(0xFFFEF2F2),
              )),
              const SizedBox(width: 10),
              Expanded(child: _StatBox(
                label: t.analysisCo2Saved,
                value: '${saved.toStringAsFixed(2)} kg',
                icon: Icons.eco_rounded,
                iconColor: AppTheme.emerald,
                iconBg: AppTheme.bgMint,
              )),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _StatBox(
                label: t.analysisDaysIn,
                value: '$days / 7',
                icon: Icons.calendar_today_rounded,
                iconColor: AppTheme.infoBlue,
                iconBg: AppTheme.bgBlue,
              )),
              const SizedBox(width: 10),
              Expanded(child: _StatBox(
                label: t.analysisXpEarned,
                value: '+$xp XP',
                icon: Icons.star_rounded,
                iconColor: const Color(0xFFD97706),
                iconBg: const Color(0xFFFFFBEB),
              )),
            ],
          ),

          if (total > 0) ...[
            const SizedBox(height: 18),
            Text(t.analysisCo2Breakdown,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                    color: AppTheme.darkSlate)),
            const SizedBox(height: 8),
            _BreakdownBar(
              transportKg: transport,
              foodKg: food,
              wasteKg: waste,
              totalKg: total,
            ),
            const SizedBox(height: 8),
            _BreakdownLegend(
              transportKg: transport,
              foodKg: food,
              wasteKg: waste,
            ),
          ],
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  const _StatBox({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Row(
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 16),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(fontSize: 10, color: AppTheme.gray400,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800,
                        color: AppTheme.darkSlate)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BreakdownBar extends StatelessWidget {
  final double transportKg;
  final double foodKg;
  final double wasteKg;
  final double totalKg;
  const _BreakdownBar({
    required this.transportKg,
    required this.foodKg,
    required this.wasteKg,
    required this.totalKg,
  });

  @override
  Widget build(BuildContext context) {
    final tPct = totalKg > 0 ? transportKg / totalKg : 0.0;
    final fPct = totalKg > 0 ? foodKg      / totalKg : 0.0;
    final wPct = totalKg > 0 ? wasteKg     / totalKg : 0.0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: 10,
        child: Row(
          children: [
            Flexible(flex: (tPct * 1000).round(), child: Container(color: AppTheme.infoBlue)),
            Flexible(flex: (fPct * 1000).round(), child: Container(color: AppTheme.emerald)),
            Flexible(flex: (wPct * 1000).round(), child: Container(color: const Color(0xFFD97706))),
          ],
        ),
      ),
    );
  }
}

class _BreakdownLegend extends StatelessWidget {
  final double transportKg;
  final double foodKg;
  final double wasteKg;
  const _BreakdownLegend({
    required this.transportKg,
    required this.foodKg,
    required this.wasteKg,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _LegendDot(color: AppTheme.infoBlue,
            label: 'Transport ${transportKg.toStringAsFixed(2)} kg'),
        _LegendDot(color: AppTheme.emerald,
            label: 'Food ${foodKg.toStringAsFixed(2)} kg'),
        _LegendDot(color: const Color(0xFFD97706),
            label: 'Waste ${wasteKg.toStringAsFixed(2)} kg'),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label,
            style: const TextStyle(fontSize: 9, color: AppTheme.gray400,
                fontWeight: FontWeight.w600)),
      ],
    );
  }
}

// ── Real World Impact Card ────────────────────────────────────────────────────
class _RealWorldImpactCard extends ConsumerWidget {
  final WeeklyAnalysisData analysis;
  const _RealWorldImpactCard({required this.analysis});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t    = ref.watch(appTranslationsProvider);
    final saved = analysis.co2SavedKg;
    final kwh   = analysis.energySavedKwh;

    final phoneCharges = (saved / ImpactConstants.kgCo2PerPhoneCharge).round();
    final ledHours     = kwh > 0
        ? (kwh * 1000 / 10).round()
        : (saved / ImpactConstants.kgCo2PerLedBulbHour).round();
    final treeWeeks    = (saved / ImpactConstants.kgCo2PerTreeWeek);
    final carKm        = (saved / ImpactConstants.kgCo2PerCarKm);

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32, height: 32,
                decoration: const BoxDecoration(
                    color: AppTheme.bgMint, shape: BoxShape.circle),
                child: const Icon(Icons.public_rounded,
                    color: AppTheme.primary, size: 18),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text('Real World Impact',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800,
                        color: AppTheme.darkSlate)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            saved <= 0
                ? t.analysisLogMoreDays
                : '${t.analysisEquivPrefix}${saved.toStringAsFixed(2)}${t.analysisEquivSuffix}',
            style: const TextStyle(fontSize: 12, color: AppTheme.gray400, height: 1.4),
          ),
          const SizedBox(height: 16),
          _ImpactRow(
            emoji: '📱',
            bg: AppTheme.bgBlue,
            title: t.analysisPhoneTitle,
            value: saved > 0 ? '$phoneCharges charges' : '--',
            sub: t.analysisPhoneSub,
          ),
          const SizedBox(height: 12),
          _ImpactRow(
            emoji: '💡',
            bg: const Color(0xFFFFFBEB),
            title: t.analysisLedTitle,
            value: saved > 0 ? '$ledHours hours' : '--',
            sub: t.analysisLedSub,
          ),
          const SizedBox(height: 12),
          _ImpactRow(
            emoji: '🌳',
            bg: AppTheme.bgMint,
            title: t.analysisTreeTitle,
            value: saved > 0 ? '${treeWeeks.toStringAsFixed(1)} weeks' : '--',
            sub: t.analysisTreeSub,
          ),
          const SizedBox(height: 12),
          _ImpactRow(
            emoji: '🚗',
            bg: const Color(0xFFF3F4F6),
            title: t.analysisCarTitle,
            value: saved > 0 ? '${carKm.toStringAsFixed(1)} km' : '--',
            sub: t.analysisCarSub,
          ),
        ],
      ),
    );
  }
}

class _ImpactRow extends StatelessWidget {
  final String emoji;
  final Color bg;
  final String title;
  final String value;
  final String sub;
  const _ImpactRow({
    required this.emoji,
    required this.bg,
    required this.title,
    required this.value,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42, height: 42,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
          child: Center(child: Text(emoji, style: const TextStyle(fontSize: 20))),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                      color: AppTheme.darkSlate)),
              Text(sub,
                  style: const TextStyle(fontSize: 10, color: AppTheme.gray400)),
            ],
          ),
        ),
        Text(value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800,
                color: AppTheme.primary)),
      ],
    );
  }
}

// ── Personalized Suggestions Card ─────────────────────────────────────────────
class _SuggestionsCard extends ConsumerWidget {
  final AsyncValue<GeminiStudentAnalysis> geminiAsync;
  const _SuggestionsCard({required this.geminiAsync});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32, height: 32,
                decoration: const BoxDecoration(
                    color: Color(0xFFFFFBEB), shape: BoxShape.circle),
                child: const Icon(Icons.tips_and_updates_rounded,
                    color: Color(0xFFD97706), size: 17),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(t.analysisPersonalized,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800,
                        color: AppTheme.darkSlate)),
              ),
              _HariyaBadge(),
            ],
          ),
          const SizedBox(height: 16),
          geminiAsync.when(
            loading: () => _LoadingRows(count: 3),
            error: (_, _) => _fallback(),
            data: (g) => g.suggestions.isEmpty ? _fallback() : _ItemList(items: g.suggestions),
          ),
        ],
      ),
    );
  }

  Widget _fallback() => _ItemList(items: const [
        AiItem(emoji: '🚶', text: 'Walk or cycle once this week to earn +10 bonus XP.'),
        AiItem(emoji: '🥗', text: 'Choose a vegetarian meal tomorrow — saves up to 1.5 kg CO₂.'),
        AiItem(emoji: '♻️', text: 'Bring a reusable bag and bottle to cut your waste score.'),
      ]);
}

// ── Motivational Card ─────────────────────────────────────────────────────────
class _MotivationalCard extends ConsumerWidget {
  final AsyncValue<GeminiStudentAnalysis> geminiAsync;
  const _MotivationalCard({required this.geminiAsync});

  static const _fallbackLine = 'Every check-in is a step toward a greener Nepal. Keep going!';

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
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.format_quote_rounded, color: Colors.white54, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: geminiAsync.when(
              loading: () => Text(
                t.analysisWriting,
                style: const TextStyle(fontSize: 13, color: Colors.white70,
                    fontStyle: FontStyle.italic, height: 1.5),
              ),
              error: (_, _) => const Text(
                _fallbackLine,
                style: TextStyle(fontSize: 14, color: Colors.white,
                    fontWeight: FontWeight.w600, height: 1.5),
              ),
              data: (g) {
                final line = g.motivationalLine.isNotEmpty
                    ? g.motivationalLine
                    : _fallbackLine;
                return Text(line,
                    style: const TextStyle(fontSize: 14, color: Colors.white,
                        fontWeight: FontWeight.w600, height: 1.5));
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shared helpers ────────────────────────────────────────────────────────────

class _HariyaBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(99),
      ),
      child: const Text('Hariya AI',
          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700,
              color: AppTheme.primary)),
    );
  }
}

class _ItemList extends StatelessWidget {
  final List<AiItem> items;
  const _ItemList({required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(item.text,
                  style: const TextStyle(fontSize: 13, color: AppTheme.darkSlate,
                      height: 1.5)),
            ),
          ],
        ),
      )).toList(),
    );
  }
}

class _LoadingRows extends ConsumerWidget {
  final int count;
  const _LoadingRows({required this.count});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SizedBox(
              width: 12, height: 12,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppTheme.primary),
            ),
            const SizedBox(width: 8),
            Text(t.analysisThinking,
                style: const TextStyle(fontSize: 12, color: AppTheme.textMuted,
                    fontStyle: FontStyle.italic)),
          ],
        ),
        const SizedBox(height: 12),
        ...List.generate(count, (i) => Container(
          width: i == 0 ? double.infinity : (i == 1 ? 200.0 : 150.0),
          height: 10,
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: AppTheme.borderLight,
            borderRadius: BorderRadius.circular(6),
          ),
        )),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: child,
    );
  }
}
