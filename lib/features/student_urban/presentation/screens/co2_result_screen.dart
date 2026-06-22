import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/router/app_router.dart';
import '../providers/check_in_provider.dart';

class Co2ResultScreen extends ConsumerStatefulWidget {
  const Co2ResultScreen({super.key});

  @override
  ConsumerState<Co2ResultScreen> createState() => _Co2ResultScreenState();
}

class _Co2ResultScreenState extends ConsumerState<Co2ResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeCtrl;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fade = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(checkInProvider);
    final result = state.result;
    final xpResult = state.xpResult;

    if (result == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(AppRoutes.studentCheckIn);
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final xpTotal   = xpResult?.total ?? 50;
    final streak    = xpResult?.newStreak ?? 1;
    final reduced   = result.savedVsBaselineKg.clamp(0.0, 9.99);
    final savedKwh  = (reduced * 0.4).clamp(0.0, 9.99);
    final waterL    = _waterFor(state.derivedMealType);
    final wasteN    = state.derivedWasteLevel == 'low' ? 1 : 0;

    // XP progress within current level band
    final (levelName, levelXp, nextXp) = _levelInfo(xpTotal);

    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF0),
      body: FadeTransition(
        opacity: _fade,
        child: Stack(
          children: [
            // ── Confetti decoration ───────────────────────────────────────
            const Positioned.fill(child: _ConfettiPainter()),

            // ── Grass at bottom ───────────────────────────────────────────
            Positioned(
              left: 0, right: 0, bottom: 0,
              child: _GrassDecoration(),
            ),

            // ── Scrollable content ────────────────────────────────────────
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 32, 20, 140),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header
                    const Text(
                      'Daily Check-In Complete!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "You've completed the Carbon Emission Check In",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E293B).withValues(alpha: 0.54),
                      ),
                    ),

                    // ── XP Badge ──────────────────────────────────────────
                    const SizedBox(height: 20),
                    _XpBadge(xp: xpTotal, streak: streak),

                    // ── Impact section ────────────────────────────────────
                    const SizedBox(height: 16),
                    _ImpactSection(
                      reducedCo2: reduced,
                      savedKwh: savedKwh,
                      waterL: waterL,
                      wasteN: wasteN,
                    ),

                    // ── Level progress ────────────────────────────────────
                    const SizedBox(height: 16),
                    _LevelProgress(
                      levelName: levelName,
                      currentXp: xpTotal,
                      levelXp: levelXp,
                      nextXp: nextXp,
                    ),

                    // ── View Dashboard button ─────────────────────────────
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          ref.read(checkInProvider.notifier).reset();
                          context.go(AppRoutes.studentDashboard);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.dashboard_rounded, size: 20),
                            SizedBox(width: 10),
                            Text(
                              'View Dashboard',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _waterFor(String meal) {
    switch (meal) {
      case 'vegan':        return 8;
      case 'vegetarian':   return 5;
      default:             return 2;
    }
  }

  (String, int, int) _levelInfo(int xp) {
    if (xp < 100)  return ('New Warrior',   0,   100);
    if (xp < 300)  return ('Eco Explorer',  100, 300);
    if (xp < 700)  return ('Green Guardian',300, 700);
    if (xp < 1500) return ('Climate Champion', 700, 1500);
    return ('Legend', 1500, 1500);
  }
}

// ── XP Badge ──────────────────────────────────────────────────────────────────
class _XpBadge extends StatelessWidget {
  final int xp;
  final int streak;
  const _XpBadge({required this.xp, required this.streak});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 44, height: 44,
          decoration: const BoxDecoration(
            color: AppTheme.bgMint,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.star_rounded,
              color: Color(0xFFFACC15), size: 28),
        ),
        const SizedBox(width: 8),
        Text(
          '$xp XP',
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w900,
            color: AppTheme.primary,
            letterSpacing: -1.5,
          ),
        ),
        if (streak >= 2) ...[
          const SizedBox(width: 16),
          Column(
            children: [
              const Icon(Icons.local_fire_department_rounded,
                  color: Color(0xFFF97316), size: 24),
              Text(
                '$streak days',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFF97316),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

// ── Impact section ────────────────────────────────────────────────────────────
class _ImpactSection extends StatelessWidget {
  final double reducedCo2;
  final double savedKwh;
  final int waterL;
  final int wasteN;

  const _ImpactSection({
    required this.reducedCo2,
    required this.savedKwh,
    required this.waterL,
    required this.wasteN,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFE8F3E5), width: 2),
      ),
      child: Column(
        children: [
          const Text(
            'Your Impact Today',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Because of your choices, you have',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.primary.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _ImpactStat(
                icon: Icons.co2_rounded,
                color: AppTheme.primary,
                label: 'Reduced\nEmissions',
                value: reducedCo2.toStringAsFixed(1),
                unit: 'kg',
                subtext: 'of greenhouse\ngases avoided',
              ),
              _ImpactStat(
                icon: Icons.park_rounded,
                color: const Color(0xFF22C55E),
                label: 'Saved\nEnergy',
                value: savedKwh.toStringAsFixed(1),
                unit: 'kWh',
                subtext: 'of energy\nconsumed',
              ),
              _ImpactStat(
                icon: Icons.water_drop_rounded,
                color: const Color(0xFF3B82F6),
                label: 'Conserved\nWater',
                value: '$waterL',
                unit: 'L',
                subtext: 'of water\nconserved',
              ),
              _ImpactStat(
                icon: Icons.delete_sweep_rounded,
                color: const Color(0xFFA855F7),
                label: 'Waste\nAvoided',
                value: '$wasteN',
                unit: '',
                subtext: 'pieces out\nof landfill',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ImpactStat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String unit;
  final String subtext;

  const _ImpactStat({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.unit,
    required this.subtext,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE2EEDD)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: AppTheme.primary,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primary,
                  ),
                ),
                if (unit.isNotEmpty)
                  TextSpan(
                    text: ' $unit',
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtext,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1E293B).withValues(alpha: 0.6),
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Level progress bar ────────────────────────────────────────────────────────
class _LevelProgress extends StatelessWidget {
  final String levelName;
  final int currentXp;
  final int levelXp;
  final int nextXp;

  const _LevelProgress({
    required this.levelName,
    required this.currentXp,
    required this.levelXp,
    required this.nextXp,
  });

  double get _progress {
    if (nextXp <= levelXp) return 1.0;
    return ((currentXp - levelXp) / (nextXp - levelXp)).clamp(0.0, 1.0);
  }

  int get _remaining => (nextXp - currentXp).clamp(0, nextXp);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8F3E5), width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _levelLabel(levelName),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
                  Text(
                    levelName,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primary.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$_remaining XP',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primary,
                    ),
                  ),
                  Text(
                    'to next level',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: _progress,
              minHeight: 12,
              backgroundColor: const Color(0xFFE9F2E1),
              valueColor: const AlwaysStoppedAnimation(AppTheme.primary),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$currentXp / $nextXp XP',
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppTheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  String _levelLabel(String level) {
    const idx = {
      'New Warrior': 'Level 1',
      'Eco Explorer': 'Level 2',
      'Green Guardian': 'Level 3',
      'Climate Champion': 'Level 4',
      'Legend': 'Level 5',
    };
    return idx[level] ?? 'Level 1';
  }
}

// ── Confetti painter ──────────────────────────────────────────────────────────
class _ConfettiPainter extends StatelessWidget {
  const _ConfettiPainter();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _ConfettiCustomPainter());
  }
}

class _ConfettiCustomPainter extends CustomPainter {
  static const _colors = [
    Color(0xFFEF4444), Color(0xFF3B82F6), Color(0xFFFACC15),
    Color(0xFF22C55E), Color(0xFFA855F7), Color(0xFFF97316),
    Color(0xFF06B6D4), Color(0xFFEC4899),
  ];

  static final _pieces = List.generate(40, (i) {
    final rng = math.Random(i * 7 + 13);
    return (
      rng.nextDouble(),             // x fraction
      rng.nextDouble() * 0.5,       // y fraction (top half)
      rng.nextDouble() * 20 + 6,   // size
      rng.nextDouble() * math.pi,  // rotation
      _colors[i % _colors.length],
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _pieces) {
      final paint = Paint()..color = p.$5.withValues(alpha: 0.7);
      canvas.save();
      canvas.translate(p.$1 * size.width, p.$2 * size.height);
      canvas.rotate(p.$4);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: p.$3, height: p.$3 * 0.45),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── Grass decoration at bottom ────────────────────────────────────────────────
class _GrassDecoration extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: Stack(
        children: [
          // Grass gradient
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: Container(
              height: 60,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF8CC63F), Color(0xFFA2D184)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          // Grass tip bumps
          Positioned(
            left: 0, right: 0, bottom: 50,
            child: CustomPaint(painter: _GrassTipPainter()),
          ),
          // Sparkles
          const Positioned(
            left: 80, bottom: 70,
            child: Text('✦', style: TextStyle(
              color: Color(0xFFFACC15), fontSize: 14)),
          ),
          const Positioned(
            right: 80, bottom: 58,
            child: Text('✦', style: TextStyle(
              color: Color(0xFFFACC15), fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _GrassTipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF8CC63F);
    final path = Path();
    const bladeW = 24.0;
    final count = (size.width / bladeW).ceil() + 1;
    path.moveTo(0, size.height);
    for (int i = 0; i < count; i++) {
      final x = i * bladeW;
      path.lineTo(x, size.height);
      path.lineTo(x + bladeW * 0.5, 0);
      path.lineTo(x + bladeW, size.height);
    }
    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
