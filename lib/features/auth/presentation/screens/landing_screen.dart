import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/router/app_router.dart';
import '../../../../generated/l10n/app_localizations.dart';
import '../../../../shared/widgets/lang_toggle.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppTheme.bgCard,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Full-bleed school illustration background
          Positioned.fill(
            child: Image.asset(
              'assets/images/landing_bg.png',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const ColoredBox(color: AppTheme.bgTint1),
            ),
          ),

          // Top sky/cloud decoration
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Image.asset(
              'assets/images/landing_top.png',
              fit: BoxFit.cover,
              height: 120,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Language toggle ───────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: const [LangToggle()],
                  ),
                ),

                // ── Logo + brand name ─────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 12, 32, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/logo.png',
                        width: 66,
                        height: 68,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.eco_rounded,
                          size: 56,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Hariya\nVidyalaya',
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary,
                          height: 1.2,
                          letterSpacing: -0.96,
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Slogan ────────────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 14, 32, 0),
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF374151),
                        height: 1.55,
                      ),
                      children: [
                        TextSpan(text: l.landingSlogan1),
                        TextSpan(
                          text: l.landingActions,
                          style: const TextStyle(color: Color(0xFF007E4E)),
                        ),
                        TextSpan(text: l.landingSlogan2),
                        TextSpan(
                          text: l.landingSchool,
                          style: const TextStyle(color: Color(0xFF007E4E)),
                        ),
                        TextSpan(text: l.landingSlogan3),
                        TextSpan(
                          text: l.landingPlanet,
                          style: const TextStyle(color: Color(0xFF007E4E)),
                        ),
                        TextSpan(text: l.landingSlogan4),
                      ],
                    ),
                  ),
                ),

                // Gap proportional to Figma (buttons at ~40% from top)
                Builder(builder: (ctx) {
                  final h = MediaQuery.sizeOf(ctx).height;
                  return SizedBox(height: h * 0.17);
                }),

                // ── Action buttons ────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(40, 0, 40, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _GetStartedButton(
                        onTap: () => context.go(AppRoutes.landingPt2),
                      ),
                      const SizedBox(height: 33),
                      _LogInButton(
                        onTap: () => context.go(AppRoutes.login),
                      ),
                    ],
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

class _GetStartedButton extends StatelessWidget {
  final VoidCallback onTap;
  const _GetStartedButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primary,
          foregroundColor: AppTheme.textOnDark,
          elevation: 6,
          shadowColor: Colors.black.withValues(alpha: 0.15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              AppLocalizations.of(context).landingGetStarted,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_rounded, size: 22, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _LogInButton extends StatelessWidget {
  final VoidCallback onTap;
  const _LogInButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 62,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: const Color(0xFFF4FBF8),
          foregroundColor: AppTheme.primary,
          side: const BorderSide(color: AppTheme.primary),
          elevation: 1,
          shadowColor: Colors.black.withValues(alpha: 0.05),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person_outline_rounded, size: 22, color: AppTheme.primary),
            const SizedBox(width: 8),
            Text(
              AppLocalizations.of(context).landingLogIn,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppTheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
