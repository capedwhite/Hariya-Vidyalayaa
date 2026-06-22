import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/router/app_router.dart';

class LandingPt2Screen extends StatelessWidget {
  const LandingPt2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF5FCF7), Color(0xFFEAF7EC)],
          ),
        ),
        child: Stack(
          children: [
            // Hills at bottom (inverted)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 200,
              child: Opacity(
                opacity: 0.6,
                child: Transform.flip(
                  flipY: true,
                  child: Image.asset(
                    'assets/images/landing2_hills.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),

            // Main scrollable content
            SafeArea(
              child: Column(
                children: [
                  // ── Header ────────────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 48, 24, 0),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Column(
                          children: [
                            const Text(
                              'Welcome!',
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primary,
                                height: 1.11,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              "Let's make a difference, together.",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF6B7280),
                                height: 1.55,
                              ),
                            ),
                          ],
                        ),
                        // Confetti decorations
                        const Positioned(
                          left: -14,
                          top: -14,
                          child: _ConfettiDot(color: Color(0xFFF87171), size: 8, shape: BoxShape.circle),
                        ),
                        const Positioned(
                          left: 60,
                          top: -30,
                          child: _ConfettiDot(color: Color(0xFF60A5FA), size: 10, shape: BoxShape.rectangle),
                        ),
                        const Positioned(
                          right: 60,
                          top: -8,
                          child: _ConfettiDot(color: Color(0xFFFACC15), size: 8, shape: BoxShape.circle),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // ── Feature cards ─────────────────────────────────────────
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          _FeatureCard(
                            number: '1',
                            title: 'Make a Change',
                            description: 'Your everyday actions can\ncreate a better planet.',
                            imagePath: 'assets/images/landing2_feature1.png',
                          ),
                          const SizedBox(height: 24),
                          _FeatureCard(
                            number: '2',
                            title: 'Track Your\nCarbon Footprint',
                            description: 'See the impact of your\nchoices in real time.',
                            imagePath: 'assets/images/landing2_feature2.png',
                          ),
                          const SizedBox(height: 24),
                          _FeatureCard(
                            number: '3',
                            title: 'Earn Badges',
                            description: 'Take action, earn badges,\nand celebrate progress!',
                            imagePath: 'assets/images/landing2_feature3.png',
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── Next button ───────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                    child: SizedBox(
                      width: double.infinity,
                      height: 64,
                      child: ElevatedButton(
                        onPressed: () => context.go(AppRoutes.landingPt3),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          foregroundColor: Colors.white,
                          elevation: 4,
                          shadowColor: const Color(0x1A14532D),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Next',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 12),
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
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final String number;
  final String title;
  final String description;
  final String imagePath;

  const _FeatureCard({
    required this.number,
    required this.title,
    required this.description,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        border: Border.all(color: Colors.white),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          // Feature illustration
          Container(
            width: 96,
            height: 96,
            decoration: const BoxDecoration(
              color: Color(0xFFF0FDF4),
              shape: BoxShape.circle,
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(
              imagePath,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.eco_rounded,
                size: 48,
                color: AppTheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 20),

          // Text content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: Color(0xFFDCFCE7),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        number,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primary,
                          height: 1.43,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primary,
                          height: 1.55,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF4B5563),
                    height: 1.375,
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

class _ConfettiDot extends StatelessWidget {
  final Color color;
  final double size;
  final BoxShape shape;
  const _ConfettiDot({required this.color, required this.size, required this.shape});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: shape),
    );
  }
}
