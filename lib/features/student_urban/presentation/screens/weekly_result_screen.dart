import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/router/app_router.dart';
import '../../../../features/carbon_engine/weekly_carbon_calculator.dart';
import '../providers/weekly_check_in_provider.dart';

class WeeklyResultScreen extends ConsumerWidget {
  const WeeklyResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(weeklyCheckInProvider).result;

    if (result == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded,
                  color: AppTheme.gray400, size: 48),
              const SizedBox(height: 12),
              const Text('No result found.',
                  style: TextStyle(color: AppTheme.gray400)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go(AppRoutes.studentDashboard),
                child: const Text('Back to Dashboard'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHero(context, result)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: _BreakdownCard(result: result),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: _ImpactCard(result: result),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: _TipsCard(result: result),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                child: _buildDashboardButton(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(BuildContext context, WeeklyCo2Result result) {
    final total = result.totalKg;
    final Color accentColor;
    final String label;
    if (total < 5) {
      accentColor = AppTheme.emerald;
      label = 'Low impact week!';
    } else if (total < 15) {
      accentColor = AppTheme.gold;
      label = 'Moderate impact';
    } else {
      accentColor = const Color(0xFFE85008);
      label = 'High impact — room to improve';
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [accentColor, accentColor.withValues(alpha: 0.75)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => context.go(AppRoutes.studentDashboard),
                child: const Icon(Icons.arrow_back_rounded,
                    color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              const Text('Weekly Result',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white)),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                total.toStringAsFixed(2),
                style: const TextStyle(
                    fontSize: 52,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(' kg CO₂e',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.white70)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('this week from household activities',
              style: const TextStyle(fontSize: 13, color: Colors.white70)),
          const SizedBox(height: 12),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardButton(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go(AppRoutes.studentDashboard),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppTheme.primary,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.home_rounded, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text('Back to Dashboard',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
          ],
        ),
      ),
    );
  }
}

// ─── Breakdown Card ───────────────────────────────────────────────────────────

class _BreakdownCard extends StatelessWidget {
  final WeeklyCo2Result result;
  const _BreakdownCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final total = result.totalKg;

    final rows = [
      ('Laundry', result.laundryKg, AppTheme.infoBlue),
      ('Clothing & Shoes', result.clothingKg, const Color(0xFFA855F7)),
      ('Stationery', result.stationeryKg, AppTheme.gold),
      ('Electronics spend', result.electronicsKg, const Color(0xFF14B8A6)),
      ('Toiletries', result.toiletriesKg, AppTheme.categoryWaste),
      ('Water heating', result.waterKg, AppTheme.categoryEnergy),
      ('Screen time', result.screenKg, AppTheme.primary),
      ('Overnight charging', result.chargingKg, AppTheme.emerald),
      if (result.acKg > 0) ('Air conditioner', result.acKg, const Color(0xFF6366F1)),
      if (result.heaterKg > 0) ('Electric heater', result.heaterKg, AppTheme.categoryEnergy),
      if (result.microwaveKg > 0) ('Microwave / oven', result.microwaveKg, AppTheme.categoryFood),
    ];

    return _ResultCard(
      title: 'Emission Breakdown',
      icon: Icons.bar_chart_rounded,
      child: Column(
        children: rows.map((row) {
          final (label, kg, color) = row;
          if (kg <= 0.001) return const SizedBox.shrink();
          final pct = total > 0 ? kg / total : 0.0;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 130,
                  child: Text(label,
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.darkSlate)),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: pct.clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: AppTheme.gray200,
                      valueColor: AlwaysStoppedAnimation(color),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 52,
                  child: Text(
                    '${kg.toStringAsFixed(2)} kg',
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.darkSlate),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Impact Card ──────────────────────────────────────────────────────────────

class _ImpactCard extends StatelessWidget {
  final WeeklyCo2Result result;
  const _ImpactCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final total = result.totalKg;
    // Real-world equivalents
    final phonesCharged = (total / 0.005).round();
    final ledHours = (total / 0.008).round();
    final kmDriven = (total / 0.171).round();

    return _ResultCard(
      title: 'Real-world Impact',
      icon: Icons.eco_rounded,
      child: Column(
        children: [
          _ImpactRow(
            icon: Icons.phone_android_rounded,
            color: AppTheme.infoBlue,
            text: 'Like charging a smartphone $phonesCharged times',
          ),
          _ImpactRow(
            icon: Icons.lightbulb_rounded,
            color: AppTheme.gold,
            text: 'Equivalent to running an LED bulb for $ledHours hours',
          ),
          _ImpactRow(
            icon: Icons.directions_car_rounded,
            color: const Color(0xFFE85008),
            text: 'Same as driving a car $kmDriven km',
          ),
        ],
      ),
    );
  }
}

class _ImpactRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _ImpactRow(
      {required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 17),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(text,
                  style: const TextStyle(
                      fontSize: 13, color: AppTheme.darkSlate)),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Tips Card ────────────────────────────────────────────────────────────────

class _TipsCard extends StatelessWidget {
  final WeeklyCo2Result result;
  const _TipsCard({required this.result});

  List<String> _tips() {
    final tips = <String>[];
    if (result.clothingKg > 10) {
      tips.add('Buying second-hand clothing can cut fashion emissions by up to 80%.');
    }
    if (result.screenKg > 0.3) {
      tips.add('Reducing daily screen time by 1 hour can save over 2 kg CO₂ a month.');
    }
    if (result.waterKg > 0.5) {
      tips.add('Switching to a solar water heater eliminates hot-water emissions entirely.');
    }
    if (result.chargingKg > 0.05) {
      tips.add('Unplug chargers overnight — idle charging adds up across the week.');
    }
    if (result.acKg > 0) {
      tips.add('Setting AC 2°C higher can reduce its energy use by up to 10%.');
    }
    if (result.laundryKg > 0.2) {
      tips.add('Washing clothes in cold water uses 90% less energy per cycle.');
    }
    if (tips.isEmpty) {
      tips.add('Great week! Keep tracking to spot trends over time.');
      tips.add('Share your low-impact habits with classmates to inspire them.');
    }
    return tips.take(3).toList();
  }

  @override
  Widget build(BuildContext context) {
    final tips = _tips();
    return _ResultCard(
      title: 'Tips to Reduce',
      icon: Icons.tips_and_updates_rounded,
      child: Column(
        children: tips.map((tip) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.arrow_right_rounded,
                    color: AppTheme.primary, size: 20),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(tip,
                      style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.darkSlate,
                          height: 1.4)),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Shared card wrapper ──────────────────────────────────────────────────────

class _ResultCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _ResultCard(
      {required this.title, required this.icon, required this.child});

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
          Row(
            children: [
              Icon(icon, color: AppTheme.primary, size: 18),
              const SizedBox(width: 8),
              Text(title,
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.darkSlate)),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
