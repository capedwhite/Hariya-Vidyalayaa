import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/l10n/language_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/providers/user_profile_provider.dart';
import '../../data/auth_repository_impl.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageCtrl = PageController();
  int _currentStep = 0;
  bool _submitting = false;

  // Step 1 - About You
  String? _grade;
  String? _age;

  // Step 2 - School Journey
  String? _distanceKm;
  String? _transportPreference;
  final _manualDistanceCtrl = TextEditingController();

  // Step 3 - Home Energy
  String? _energyType;
  String? _cookingFuel;

  // Step 4 - Habits
  String? _waterSource;
  bool _hasAgriculturalLand = false;

  static const _grades = ['Grade 6', 'Grade 7', 'Grade 8', 'Grade 9', 'Grade 10', 'Grade 11', 'Grade 12'];
  static const _ages = ['10', '11', '12', '13', '14', '15', '16', '17', '18'];
  static const _distances = ['< 1 km', '1–3 km', '3–5 km', '5–10 km', '> 10 km'];
  static const _transports = ['Walking', 'Cycling', 'Safa Tempo', 'School Bus', 'Motorbike', 'Car'];
  static const _energyTypes = ['Grid electricity', 'Solar', 'Biogas', 'Kerosene', 'Mixed'];
  static const _fuels = ['Wood / Firewood', 'LPG Gas', 'Electric', 'Biogas'];
  static const _waterSources = ['Tap water', 'Well', 'River', 'Rainwater'];

  void _nextStep() {
    if (_currentStep < 4) {
      setState(() => _currentStep++);
      _pageCtrl.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageCtrl.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      context.go(AppRoutes.landing);
    }
  }

  Future<void> _finish() async {
    if (_submitting) return;
    setState(() => _submitting = true);

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId != null) {
        final energyMap = {
          'Grid electricity': 'grid',
          'Solar': 'solar',
          'Biogas': 'biogas',
          'Kerosene': 'kerosene',
          'Mixed': 'mixed',
        };
        final fuelMap = {
          'Wood / Firewood': 'wood',
          'LPG Gas': 'gas',
          'Electric': 'electric',
          'Biogas': 'biogas',
        };
        final waterMap = {
          'Tap water': 'tap',
          'Well': 'well',
          'River': 'river',
          'Rainwater': 'rainwater',
        };
        final distanceMap = {
          '< 1 km': 0.5,
          '1–3 km': 2.0,
          '3–5 km': 4.0,
          '5–10 km': 7.5,
        };
        double? resolvedDistance;
        if (_distanceKm == '> 10 km') {
          resolvedDistance = double.tryParse(_manualDistanceCtrl.text.trim()) ?? 12.0;
        } else if (_distanceKm != null) {
          resolvedDistance = distanceMap[_distanceKm] ?? 3.0;
        }

        await ref.read(authDatasourceProvider).completeOnboarding(
          userId: userId,
          profileData: {
            if (_energyType != null) 'energy_type': energyMap[_energyType],
            if (_cookingFuel != null) 'cooking_fuel': fuelMap[_cookingFuel],
            if (_waterSource != null) 'water_source': waterMap[_waterSource],
            if (resolvedDistance != null) 'home_distance_km': resolvedDistance,
            'has_agricultural_land': _hasAgriculturalLand,
          },
        );
      }

      if (!mounted) return;
      await _showImpactPopup();

      // Invalidate AFTER the popup is dismissed so the router fires when
      // the user is already on the check-in screen, not on /onboarding.
      if (mounted) ref.invalidate(currentUserProfileProvider);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Something went wrong. Please try again.')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _showImpactPopup() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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
              const Text(
                'Let\'s find your impact',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.darkSlate,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Your eco profile is ready! Now answer your first daily check-in to see how your choices affect the planet.',
                style: TextStyle(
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
                  child: const Text(
                    'Get Started',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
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
  void dispose() {
    _pageCtrl.dispose();
    _manualDistanceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(appTranslationsProvider);
    final steps = [
      t.onboardingStep1,
      t.onboardingStep2,
      t.onboardingStep3,
      t.onboardingStep4,
      t.onboardingStep5,
    ];
    final stepIcons = [
      Icons.person_outline_rounded,
      Icons.directions_walk_rounded,
      Icons.bolt_rounded,
      Icons.eco_rounded,
      Icons.preview_rounded,
    ];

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
                    onTap: _prevStep,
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
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge!
                          .copyWith(
                            color: AppTheme.darkSlate,
                            fontWeight: FontWeight.w800,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  // Streak badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.borderLight),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.local_fire_department_rounded,
                            color: AppTheme.primary, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '0 ${t.onboardingStreak}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Step indicator
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(5, (i) {
                  final active = i == _currentStep;
                  final done = i < _currentStep;
                  return _StepPill(
                    icon: stepIcons[i],
                    label: steps[i],
                    active: active,
                    done: done,
                  );
                }),
              ),
            ),

            const SizedBox(height: 20),

            // Pages
            Expanded(
              child: PageView(
                controller: _pageCtrl,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _StepPage(
                    sectionNumber: 1,
                    sectionTitle: t.onboardingStep1,
                    icon: Icons.person_outline_rounded,
                    totalQuestions: 2,
                    completedCount:
                        (_grade != null ? 1 : 0) + (_age != null ? 1 : 0),
                    children: [
                      _DropdownQuestion(
                        questionNumber: 1,
                        question: t.onboardingGrade,
                        value: _grade,
                        options: _grades,
                        onChanged: (v) => setState(() => _grade = v),
                      ),
                      const SizedBox(height: 16),
                      _DropdownQuestion(
                        questionNumber: 2,
                        question: t.onboardingAge,
                        value: _age,
                        options: _ages,
                        onChanged: (v) => setState(() => _age = v),
                      ),
                    ],
                  ),
                  _StepPage(
                    sectionNumber: 2,
                    sectionTitle: t.onboardingStep2,
                    icon: Icons.directions_walk_rounded,
                    totalQuestions: 2,
                    completedCount: (_distanceKm != null ? 1 : 0) +
                        (_transportPreference != null ? 1 : 0),
                    children: [
                      _DistanceQuestion(
                        questionNumber: 1,
                        value: _distanceKm,
                        options: _distances,
                        manualCtrl: _manualDistanceCtrl,
                        onChanged: (v) => setState(() => _distanceKm = v),
                        onManualChanged: () => setState(() {}),
                      ),
                      const SizedBox(height: 16),
                      _DropdownQuestion(
                        questionNumber: 2,
                        question: t.onboardingTransport,
                        value: _transportPreference,
                        options: _transports,
                        onChanged: (v) =>
                            setState(() => _transportPreference = v),
                      ),
                    ],
                  ),
                  _StepPage(
                    sectionNumber: 3,
                    sectionTitle: t.onboardingStep3,
                    icon: Icons.bolt_rounded,
                    totalQuestions: 2,
                    completedCount: (_energyType != null ? 1 : 0) +
                        (_cookingFuel != null ? 1 : 0),
                    children: [
                      _DropdownQuestion(
                        questionNumber: 1,
                        question: t.onboardingEnergyType,
                        value: _energyType,
                        options: _energyTypes,
                        onChanged: (v) => setState(() => _energyType = v),
                      ),
                      const SizedBox(height: 16),
                      _DropdownQuestion(
                        questionNumber: 2,
                        question: t.onboardingCookingFuel,
                        value: _cookingFuel,
                        options: _fuels,
                        onChanged: (v) => setState(() => _cookingFuel = v),
                      ),
                    ],
                  ),
                  _StepPage(
                    sectionNumber: 4,
                    sectionTitle: t.onboardingStep4,
                    icon: Icons.eco_rounded,
                    totalQuestions: 2,
                    completedCount: (_waterSource != null ? 1 : 0) + 1,
                    children: [
                      _DropdownQuestion(
                        questionNumber: 1,
                        question: t.onboardingWaterSource,
                        value: _waterSource,
                        options: _waterSources,
                        onChanged: (v) => setState(() => _waterSource = v),
                      ),
                      const SizedBox(height: 16),
                      _YesNoQuestion(
                        questionNumber: 2,
                        question: t.onboardingAgriculture,
                        value: _hasAgriculturalLand,
                        onChanged: (v) =>
                            setState(() => _hasAgriculturalLand = v),
                      ),
                    ],
                  ),
                  // Step 5 – Preview
                  _PreviewPage(
                    grade: _grade,
                    distanceKm: _distanceKm == '> 10 km'
                        ? (_manualDistanceCtrl.text.isNotEmpty
                            ? '${_manualDistanceCtrl.text} km'
                            : '> 10 km')
                        : _distanceKm,
                    energyType: _energyType,
                  ),
                ],
              ),
            ),

            // Next / Submit button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _nextStep,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        AppTheme.primary.withValues(alpha: 0.6),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 28, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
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
                          _currentStep < 4
                              ? t.onboardingNext
                              : t.onboardingFinish,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700),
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

// ── Step pill indicator ───────────────────────────────────────────────────────
class _StepPill extends ConsumerWidget {
  final IconData icon;
  final String label;
  final bool active;
  final bool done;

  const _StepPill({
    required this.icon,
    required this.label,
    required this.active,
    required this.done,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Color iconBg = done
        ? AppTheme.primary
        : active
            ? AppTheme.primary
            : Colors.white;
    final Color iconColor = (done || active) ? Colors.white : AppTheme.gray400;
    final Color textColor =
        active ? AppTheme.primary : AppTheme.gray400;

    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconBg,
            shape: BoxShape.circle,
            border: Border.all(
              color: active ? AppTheme.primary : AppTheme.borderLight,
            ),
          ),
          child: Icon(
            done ? Icons.check_rounded : icon,
            color: iconColor,
            size: 18,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: textColor,
          ),
        ),
      ],
    );
  }
}

// ── A single step page wrapper ─────────────────────────────────────────────
class _StepPage extends ConsumerWidget {
  final int sectionNumber;
  final String sectionTitle;
  final IconData icon;
  final int totalQuestions;
  final int completedCount;
  final List<Widget> children;

  const _StepPage({
    required this.sectionNumber,
    required this.sectionTitle,
    required this.icon,
    required this.totalQuestions,
    required this.completedCount,
    required this.children,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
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
            // Section header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              decoration: BoxDecoration(
                color: AppTheme.bgMint.withValues(alpha: 0.4),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: AppTheme.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$sectionNumber. $sectionTitle',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primary,
                          ),
                        ),
                        Text(
                          'Complete all questions',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.gray400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color:
                          AppTheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '$completedCount/$totalQuestions',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Questions
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: children,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Dropdown question ───────────────────────────────────────────────────────
class _DropdownQuestion extends ConsumerWidget {
  final int questionNumber;
  final String question;
  final String? value;
  final List<String> options;
  final ValueChanged<String?> onChanged;

  const _DropdownQuestion({
    required this.questionNumber,
    required this.question,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: AppTheme.primary,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$questionNumber',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                question,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          initialValue: value,
          onChanged: onChanged,
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.borderLight),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.borderLight),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppTheme.primary, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 14),
          ),
          hint: Text(
            'Select...',
            style: TextStyle(color: AppTheme.gray400, fontSize: 14),
          ),
          items: options
              .map((o) => DropdownMenuItem(value: o, child: Text(o)))
              .toList(),
        ),
      ],
    );
  }
}

// ── Distance question (dropdown + manual input when > 10 km) ────────────────
class _DistanceQuestion extends ConsumerWidget {
  final int questionNumber;
  final String? value;
  final List<String> options;
  final TextEditingController manualCtrl;
  final ValueChanged<String?> onChanged;
  final VoidCallback onManualChanged;

  const _DistanceQuestion({
    required this.questionNumber,
    required this.value,
    required this.options,
    required this.manualCtrl,
    required this.onChanged,
    required this.onManualChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: AppTheme.primary,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$questionNumber',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                t.onboardingDistance,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          initialValue: value,
          onChanged: onChanged,
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.borderLight),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.borderLight),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.primary, width: 2),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          ),
          hint: Text(
            'Select...',
            style: TextStyle(color: AppTheme.gray400, fontSize: 14),
          ),
          items: options
              .map((o) => DropdownMenuItem(value: o, child: Text(o)))
              .toList(),
        ),
        if (value == '> 10 km') ...[
          const SizedBox(height: 10),
          TextFormField(
            controller: manualCtrl,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => onManualChanged(),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppTheme.darkSlate,
            ),
            decoration: InputDecoration(
              labelText: 'Enter exact distance',
              suffixText: 'km',
              filled: true,
              fillColor: const Color(0xFFF9FAFB),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.borderLight),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.borderLight),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: AppTheme.primary, width: 2),
              ),
              labelStyle:
                  const TextStyle(color: AppTheme.textMuted, fontSize: 14),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
          ),
        ],
      ],
    );
  }
}

// ── Yes/No question ─────────────────────────────────────────────────────────
class _YesNoQuestion extends ConsumerWidget {
  final int questionNumber;
  final String question;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _YesNoQuestion({
    required this.questionNumber,
    required this.question,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: AppTheme.primary,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$questionNumber',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                question,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _ToggleBtn(
              label: t.checkInYes,
              selected: value,
              onTap: () => onChanged(true),
            ),
            const SizedBox(width: 12),
            _ToggleBtn(
              label: t.checkInNo,
              selected: !value,
              onTap: () => onChanged(false),
            ),
          ],
        ),
      ],
    );
  }
}

class _ToggleBtn extends ConsumerWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ToggleBtn(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                selected ? AppTheme.primary : AppTheme.borderLight,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppTheme.darkSlate,
          ),
        ),
      ),
    );
  }
}

// ── Preview page (step 5) ───────────────────────────────────────────────────
class _PreviewPage extends ConsumerWidget {
  final String? grade;
  final String? distanceKm;
  final String? energyType;

  const _PreviewPage({this.grade, this.distanceKm, this.energyType});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Icon(Icons.eco_rounded, color: Colors.white, size: 56),
                const SizedBox(height: 16),
                const Text(
                  'New Warrior',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  t.climateIdentityDesc,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    '0 XP to start',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (grade != null)
            _SummaryRow(
                icon: Icons.school_rounded,
                label: 'Grade',
                value: grade!),
          if (distanceKm != null)
            _SummaryRow(
                icon: Icons.directions_walk_rounded,
                label: 'Distance',
                value: distanceKm!),
          if (energyType != null)
            _SummaryRow(
                icon: Icons.bolt_rounded,
                label: 'Energy',
                value: energyType!),
        ],
      ),
    );
  }
}

class _SummaryRow extends ConsumerWidget {
  final IconData icon;
  final String label;
  final String value;
  const _SummaryRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primary, size: 20),
          const SizedBox(width: 12),
          Text(label,
              style: const TextStyle(
                  color: AppTheme.textMuted, fontSize: 13)),
          const Spacer(),
          Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.darkSlate,
                  fontSize: 14)),
        ],
      ),
    );
  }
}
