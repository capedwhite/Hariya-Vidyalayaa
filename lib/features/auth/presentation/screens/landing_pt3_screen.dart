import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/router/app_router.dart';

class LandingPt3Screen extends StatelessWidget {
  const LandingPt3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Full-bleed background (celebration scene)
          Image.asset(
            'assets/images/landing3_bg.png',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFFEAF7EC)),
          ),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Header ───────────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 48, 32, 0),
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      Column(
                        children: [
                          const Text(
                            'Compete with\nyour class',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primary,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'See how your actions add up and help\nour Earth more!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF6B7280),
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                      // Confetti decorations
                      Positioned(
                        left: -10,
                        top: 0,
                        child: Transform.rotate(
                          angle: 0.785,
                          child: const _ConfettiShape(color: Color(0xFFF87171), size: 8, shape: BoxShape.rectangle),
                        ),
                      ),
                      const Positioned(
                        left: 36,
                        top: -2,
                        child: _ConfettiShape(color: Color(0xFF3B82F6), size: 8, shape: BoxShape.circle),
                      ),
                      Positioned(
                        right: 46,
                        top: 8,
                        child: Transform.rotate(
                          angle: 0.209,
                          child: const _ConfettiShape(color: Color(0xFFFACC15), size: 8, shape: BoxShape.rectangle),
                        ),
                      ),
                      const Positioned(
                        right: 8,
                        top: 40,
                        child: _ConfettiShape(color: Color(0xFF60A5FA), size: 8, shape: BoxShape.rectangle, borderRadius: 2),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ── Leaderboard card ─────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFF0FDF4)),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0D000000),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Card header
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE7F9EF),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Image.asset(
                                'assets/icons/trophy.png',
                                width: 20,
                                height: 20,
                                errorBuilder: (_, _, _) => const Icon(
                                  Icons.emoji_events_rounded,
                                  size: 20,
                                  color: AppTheme.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Class Leaderboard',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Rank rows
                        _RankRow(
                          rank: 1,
                          name: 'Green Guardians',
                          co2: '12,540 kg',
                          isFirst: true,
                        ),
                        const SizedBox(height: 4),
                        _RankRow(
                          rank: 2,
                          name: 'Eco Explorers',
                          co2: '10,230 kg',
                        ),
                        const SizedBox(height: 4),
                        _RankRow(
                          rank: 3,
                          name: 'Planet Protectors',
                          co2: '8,760 kg',
                          isThird: true,
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(),

                // ── Feature icons row ─────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(36, 0, 36, 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _FeatureIcon(
                        assetPath: 'assets/icons/leaderboard_icon.png',
                        fallbackIcon: Icons.leaderboard_rounded,
                        label: 'Climb the\nleaderboard',
                      ),
                      _FeatureIcon(
                        assetPath: 'assets/icons/track_icon.png',
                        fallbackIcon: Icons.bar_chart_rounded,
                        label: 'Track your\nimpact',
                      ),
                      _FeatureIcon(
                        assetPath: 'assets/icons/together_icon.png',
                        fallbackIcon: Icons.groups_rounded,
                        label: 'Work together\nas a class',
                      ),
                      _FeatureIcon(
                        assetPath: 'assets/icons/celebrate_icon.png',
                        fallbackIcon: Icons.star_rounded,
                        label: 'Celebrate\nyour wins',
                      ),
                    ],
                  ),
                ),

                // ── CTA button ────────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 0, 30, 24),
                  child: SizedBox(
                    height: 60,
                    child: ElevatedButton(
                      onPressed: () => context.go(AppRoutes.roleSelect),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        elevation: 6,
                        shadowColor: Colors.black.withValues(alpha: 0.1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Ready to Get Started!',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 16),
                          Icon(Icons.arrow_forward_rounded, size: 24, color: Colors.white),
                        ],
                      ),
                    ),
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

class _RankRow extends StatelessWidget {
  final int rank;
  final String name;
  final String co2;
  final bool isFirst;
  final bool isThird;

  const _RankRow({
    required this.rank,
    required this.name,
    required this.co2,
    this.isFirst = false,
    this.isThird = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color bgColor = isFirst
        ? const Color(0xFFE7F9EF)
        : Colors.transparent;
    final Color borderColor = isFirst
        ? const Color(0xFFDCFCE7)
        : Colors.transparent;
    final Color rankBg = isFirst
        ? const Color(0xFFFACC15)
        : isThird
            ? const Color(0xFFFFEDD5)
            : const Color(0xFFE5E7EB);
    final Color rankText = isFirst
        ? Colors.white
        : isThird
            ? const Color(0xFFFB923C)
            : const Color(0xFF6B7280);
    final Color nameColor = isFirst
        ? AppTheme.primary
        : const Color(0xFF4B5563);
    final FontWeight nameWeight = isFirst ? FontWeight.w700 : FontWeight.w400;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          // Rank badge
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: rankBg,
              shape: BoxShape.circle,
              border: isFirst
                  ? Border.all(color: Colors.white, width: 2)
                  : null,
              boxShadow: isFirst
                  ? const [BoxShadow(color: Color(0x0D000000), blurRadius: 1, offset: Offset(0, 1))]
                  : null,
            ),
            alignment: Alignment.center,
            child: Text(
              '$rank',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: rankText,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Name
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                fontSize: 16,
                fontWeight: nameWeight,
                color: nameColor,
              ),
            ),
          ),

          // CO2 value
          Text(
            co2,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: nameColor,
            ),
          ),
          const SizedBox(width: 8),

          // Trend icon
          Image.asset(
            isFirst ? 'assets/icons/leaf_up.png' : 'assets/icons/leaf_down.png',
            width: 16,
            height: 16,
            errorBuilder: (_, _, _) => Icon(
              isFirst ? Icons.trending_up : Icons.trending_flat,
              size: 16,
              color: isFirst ? AppTheme.primary : const Color(0xFF9CA3AF),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureIcon extends StatelessWidget {
  final String assetPath;
  final IconData fallbackIcon;
  final String label;

  const _FeatureIcon({
    required this.assetPath,
    required this.fallbackIcon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFE7F9EF),
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: Image.asset(
            assetPath,
            width: 24,
            height: 24,
            errorBuilder: (_, _, _) => Icon(
              fallbackIcon,
              size: 24,
              color: AppTheme.primary,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppTheme.primary,
            height: 1.25,
          ),
        ),
      ],
    );
  }
}

class _ConfettiShape extends StatelessWidget {
  final Color color;
  final double size;
  final BoxShape shape;
  final double borderRadius;

  const _ConfettiShape({
    required this.color,
    required this.size,
    required this.shape,
    this.borderRadius = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: shape,
        borderRadius: shape == BoxShape.rectangle && borderRadius > 0
            ? BorderRadius.circular(borderRadius)
            : null,
      ),
    );
  }
}
