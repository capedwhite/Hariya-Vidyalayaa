import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/l10n/app_translations.dart';
import '../../../../core/l10n/language_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/providers/user_profile_provider.dart';
import '../../../../shared/widgets/lang_toggle.dart';
import '../../data/auth_repository_impl.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  bool _submitting = false;

  // Internal English keys — never displayed directly
  String? _distanceOption;
  String? _areaOption;       // 'urban' | 'rural'
  String? _transportPreference;
  final _manualDistanceCtrl = TextEditingController();

  // English keys for internal state comparison
  static const _distanceKeys = [
    'Less than 1 km',
    '1–3 km',
    '3–5 km',
    '5–10 km',
    'More than 10 km',
  ];

  static const _distanceMap = {
    'Less than 1 km': 0.5,
    '1–3 km': 2.0,
    '3–5 km': 4.0,
    '5–10 km': 7.5,
    'More than 10 km': 12.0,
  };

  // (English key, icon) pairs — label shown via _localizeTransport
  static const _transportKeys = [
    ('Walk',        Icons.directions_walk_rounded),
    ('Bicycle',     Icons.directions_bike_rounded),
    ('Safa Tempo',  Icons.electric_rickshaw_rounded),
    ('School Bus',  Icons.directions_bus_rounded),
    ('Motorbike',   Icons.two_wheeler_rounded),
    ('Car',         Icons.directions_car_rounded),
  ];

  bool get _canSubmit {
    if (_distanceOption == null || _areaOption == null ||
        _transportPreference == null) {
      return false;
    }
    if (_distanceOption == 'More than 10 km') {
      final val = double.tryParse(_manualDistanceCtrl.text.trim());
      return val != null && val > 10;
    }
    return true;
  }

  @override
  void dispose() {
    _manualDistanceCtrl.dispose();
    super.dispose();
  }

  String _localizeDistanceKey(String key, AppTranslations t) {
    switch (key) {
      case 'Less than 1 km':   return t.onboardingDistanceLt1;
      case '1–3 km':           return t.onboardingDistance1t3;
      case '3–5 km':           return t.onboardingDistance3t5;
      case '5–10 km':          return t.onboardingDistance5t10;
      case 'More than 10 km':  return t.onboardingDistanceGt10;
      default:                 return key;
    }
  }

  String _localizeTransport(String key, AppTranslations t) {
    switch (key) {
      case 'Walk':        return t.checkInWalk;
      case 'Bicycle':     return t.checkInBicycle;
      case 'Safa Tempo':  return t.checkInTempo;
      case 'School Bus':  return t.checkInBus;
      case 'Motorbike':   return t.checkInMotorbike;
      case 'Car':         return t.checkInCar;
      default:            return key;
    }
  }

  Future<void> _finish(AppTranslations t) async {
    if (_submitting || !_canSubmit) return;
    setState(() => _submitting = true);

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId != null) {
        double resolvedDistance;
        if (_distanceOption == 'More than 10 km') {
          resolvedDistance =
              double.tryParse(_manualDistanceCtrl.text.trim()) ?? 12.0;
        } else {
          resolvedDistance = _distanceMap[_distanceOption] ?? 3.0;
        }
        await ref.read(authDatasourceProvider).completeOnboarding(
          userId: userId,
          profileData: {
            'home_distance_km': resolvedDistance,
            'is_rural': _areaOption == 'rural',
          },
        );
      }

      if (!mounted) return;
      await _showImpactPopup(t);

      if (mounted) ref.invalidate(currentUserProfileProvider);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.commonError)),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _showImpactPopup(AppTranslations t) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppTheme.bgMint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.eco_rounded,
                    color: AppTheme.primary, size: 34),
              ),
              const SizedBox(height: 20),
              Text(
                t.onboardingReadyTitle,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.darkSlate,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                t.onboardingReadyBody,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textMuted,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    if (mounted) context.go(AppRoutes.studentCheckIn);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    t.landingGetStarted,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(appTranslationsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF8),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.go(AppRoutes.landing),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.borderLight),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.arrow_back_rounded,
                          size: 20, color: AppTheme.darkSlate),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      t.onboardingTitle,
                      style: Theme.of(context).textTheme.titleLarge!.copyWith(
                            color: AppTheme.darkSlate,
                            fontWeight: FontWeight.w800,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const LangToggle(),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Questions
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  children: [
                    // Q1 — Distance
                    _QuestionCard(
                      number: 1,
                      question: t.onboardingDistanceQ,
                      icon: Icons.directions_walk_rounded,
                      child: Column(
                        children: [
                          ..._distanceKeys.map((key) {
                            final selected = _distanceOption == key;
                            return _OptionTile(
                              label: _localizeDistanceKey(key, t),
                              selected: selected,
                              onTap: () => setState(() {
                                _distanceOption = key;
                                if (key != 'More than 10 km') {
                                  _manualDistanceCtrl.clear();
                                }
                              }),
                            );
                          }),
                          if (_distanceOption == 'More than 10 km') ...[
                            const SizedBox(height: 4),
                            TextFormField(
                              controller: _manualDistanceCtrl,
                              keyboardType: const TextInputType.numberWithOptions(
                                  decimal: true),
                              onChanged: (_) => setState(() {}),
                              autofocus: true,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.darkSlate,
                              ),
                              decoration: InputDecoration(
                                labelText: t.onboardingEnterDistance,
                                suffixText: 'km',
                                filled: true,
                                fillColor: const Color(0xFFF9FAFB),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                      color: AppTheme.borderLight),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                      color: AppTheme.borderLight),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                      color: AppTheme.primary, width: 2),
                                ),
                                labelStyle: const TextStyle(
                                    color: AppTheme.textMuted, fontSize: 14),
                                contentPadding:
                                    const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 14),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Q2 — Area
                    _QuestionCard(
                      number: 2,
                      question: t.onboardingAreaQ,
                      icon: Icons.location_on_rounded,
                      child: Row(
                        children: [
                          Expanded(
                            child: _AreaCard(
                              label: t.onboardingAreaUrban,
                              subtitle: t.onboardingAreaUrbanSub,
                              icon: Icons.location_city_rounded,
                              selected: _areaOption == 'urban',
                              onTap: () =>
                                  setState(() => _areaOption = 'urban'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _AreaCard(
                              label: t.onboardingAreaRural,
                              subtitle: t.onboardingAreaRuralSub,
                              icon: Icons.park_rounded,
                              selected: _areaOption == 'rural',
                              onTap: () =>
                                  setState(() => _areaOption = 'rural'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Q3 — Transport
                    _QuestionCard(
                      number: 3,
                      question: t.onboardingTransport,
                      icon: Icons.commute_rounded,
                      child: GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 2.2,
                        children: _transportKeys.map((entry) {
                          final (key, icon) = entry;
                          final selected = _transportPreference == key;
                          return _TransportChip(
                            label: _localizeTransport(key, t),
                            icon: icon,
                            selected: selected,
                            onTap: () =>
                                setState(() => _transportPreference = key),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Submit button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed:
                      (_canSubmit && !_submitting) ? () => _finish(t) : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        AppTheme.primary.withValues(alpha: 0.4),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _submitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          t.landingGetStarted,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700),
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

// ── Question card wrapper ────────────────────────────────────────────────────
class _QuestionCard extends StatelessWidget {
  final int number;
  final String question;
  final IconData icon;
  final Widget child;

  const _QuestionCard({
    required this.number,
    required this.question,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: AppTheme.bgMint.withValues(alpha: 0.4),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: AppTheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$number',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    question,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.darkSlate,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ],
      ),
    );
  }
}

// ── Single selectable option tile (for distance) ─────────────────────────────
class _OptionTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _OptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.primary.withValues(alpha: 0.08)
              : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppTheme.primary : AppTheme.borderLight,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppTheme.primary : AppTheme.darkSlate,
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle_rounded,
                  color: AppTheme.primary, size: 20),
          ],
        ),
      ),
    );
  }
}

// ── Area tap card (Urban / Rural) ────────────────────────────────────────────
class _AreaCard extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _AreaCard({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.primary.withValues(alpha: 0.08)
              : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppTheme.primary : AppTheme.borderLight,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon,
                size: 28,
                color: selected ? AppTheme.primary : AppTheme.gray400),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: selected ? AppTheme.primary : AppTheme.darkSlate,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Transport chip (6-option grid) ───────────────────────────────────────────
class _TransportChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _TransportChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.primary.withValues(alpha: 0.08)
              : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppTheme.primary : AppTheme.borderLight,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 18,
                color: selected ? AppTheme.primary : AppTheme.gray400),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppTheme.primary : AppTheme.darkSlate,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
