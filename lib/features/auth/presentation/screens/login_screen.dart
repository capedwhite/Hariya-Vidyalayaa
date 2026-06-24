import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/l10n/language_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/lang_toggle.dart';
import '../providers/auth_provider.dart';

enum _Role { student, teacher, principal }

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _nameCtrl      = TextEditingController();
  final _pinCtrl       = TextEditingController();
  final _classCodeCtrl = TextEditingController();
  final _formKey       = GlobalKey<FormState>();

  _Role _role = _Role.student;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _pinCtrl.dispose();
    _classCodeCtrl.dispose();
    super.dispose();
  }

  bool get _needsClassCode => _role == _Role.student;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authNotifierProvider.notifier).login(
          classCode: _needsClassCode ? _classCodeCtrl.text.trim().toUpperCase() : '',
          username:  _nameCtrl.text.trim(),
          pin:       _pinCtrl.text.trim(),
          role:      _role.name,
        );
    if (!mounted) return;
    final authState = ref.read(authNotifierProvider);
    if (authState.error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(authState.error!)));
      return;
    }
    // Route based on role (demo carries demoRole; real auth uses profile or selected role)
    final profile = authState.profile;
    final resolvedRole = authState.demoRole ?? profile?['role'] as String? ?? _role.name;
    switch (resolvedRole) {
      case 'teacher':
        context.go(AppRoutes.teacherDashboard);
      case 'principal':
        context.go(AppRoutes.principalDashboard);
      default:
        // First-time students haven't completed onboarding yet
        final onboardingDone = profile?['onboarding_complete'] as bool? ?? true;
        if (!onboardingDone) {
          context.go(AppRoutes.onboarding);
        } else {
          context.go(AppRoutes.studentDashboard);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(appTranslationsProvider);
    final authState = ref.watch(authNotifierProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F7F5),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Language toggle
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: const [LangToggle()],
                ),
              ),
              // Top illustration area
              SizedBox(
                height: 116,
                child: Center(
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: const BoxDecoration(
                      color: AppTheme.bgTint1,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _roleIcon(_role),
                      size: 52,
                      color: _roleColor(_role),
                    ),
                  ),
                ),
              ),

              // Main card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // ── Role toggle ───────────────────────────────────────
                        _RoleToggle(
                          selected: _role,
                          onChanged: (r) {
                            setState(() {
                              _role = r;
                              _formKey.currentState?.reset();
                            });
                          },
                        ),
                        const SizedBox(height: 20),

                        // Title
                        Text(
                          _roleTitle(_role),
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall!
                              .copyWith(
                                color: AppTheme.darkTeal,
                                fontWeight: FontWeight.w800,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _roleSubtitle(_role),
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium!
                              .copyWith(color: AppTheme.textMuted),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),

                        // Class code (students only)
                        if (_needsClassCode) ...[
                          _LoginInput(
                            controller: _classCodeCtrl,
                            label: t.loginClassCodeHint,
                            icon: Icons.qr_code_rounded,
                            textCapitalization: TextCapitalization.characters,
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Required' : null,
                          ),
                          const SizedBox(height: 14),
                        ],

                        // Username
                        _LoginInput(
                          controller: _nameCtrl,
                          label: t.loginNameHint,
                          icon: Icons.person_outline_rounded,
                          validator: (v) =>
                              (v == null || v.trim().isEmpty) ? 'Required' : null,
                        ),
                        const SizedBox(height: 14),

                        // PIN
                        _LoginInput(
                          controller: _pinCtrl,
                          label: t.loginPinHint,
                          icon: Icons.lock_outline_rounded,
                          keyboardType: TextInputType.number,
                          obscureText: true,
                          maxLength: 6,
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Required';
                            if (v.length < 6) return 'PIN must be 6 digits';
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),

                        // Login button
                        SizedBox(
                          height: 56,
                          child: ElevatedButton(
                            onPressed: authState.isLoading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _roleColor(_role),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            child: authState.isLoading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        t.loginButton,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.25),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),

                        // Demo hint
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F9F6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                color: AppTheme.primary,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _demoHint(_role),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Why Join footer
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    Text(
                      t.loginWhyJoin,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _WhyItem(icon: Icons.star_rounded,        label: t.loginWhyXp),
                        _WhyItem(icon: Icons.bar_chart_rounded,   label: t.loginWhyTrack),
                        _WhyItem(icon: Icons.emoji_events_rounded,label: t.loginWhyCompete),
                        _WhyItem(icon: Icons.loop_rounded,        label: t.loginWhyHabits),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  IconData _roleIcon(_Role r) => switch (r) {
        _Role.student   => Icons.school_rounded,
        _Role.teacher   => Icons.person_rounded,
        _Role.principal => Icons.business_center_rounded,
      };

  Color _roleColor(_Role r) => switch (r) {
        _Role.student   => AppTheme.primary,
        _Role.teacher   => AppTheme.infoBlue,
        _Role.principal => const Color(0xFF7C3AED),
      };

  String _roleTitle(_Role r) => switch (r) {
        _Role.student   => 'Student Login',
        _Role.teacher   => 'Teacher Login',
        _Role.principal => 'Principal Login',
      };

  String _roleSubtitle(_Role r) => switch (r) {
        _Role.student   => 'Enter your class code and credentials',
        _Role.teacher   => 'Enter your username and PIN',
        _Role.principal => 'Enter your username and PIN',
      };

  String _demoHint(_Role r) => switch (r) {
        _Role.student   => 'Demo: class ECO8A · user student1 · PIN 123456',
        _Role.teacher   => 'Demo: user teacher1 · PIN 123456',
        _Role.principal => 'Demo: user principal1 · PIN 123456',
      };
}

// ── Role toggle ────────────────────────────────────────────────────────────────
class _RoleToggle extends ConsumerWidget {
  final _Role selected;
  final ValueChanged<_Role> onChanged;
  const _RoleToggle({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: _Role.values.map((r) => Expanded(
          child: GestureDetector(
            onTap: () => onChanged(r),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: selected == r ? _colorFor(r) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                boxShadow: selected == r
                    ? [BoxShadow(
                        color: _colorFor(r).withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      )]
                    : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _iconFor(r),
                    size: 18,
                    color: selected == r ? Colors.white : const Color(0xFF9CA3AF),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _labelFor(r),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: selected == r ? Colors.white : const Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
            ),
          ),
        )).toList(),
      ),
    );
  }

  Color _colorFor(_Role r) => switch (r) {
        _Role.student   => AppTheme.primary,
        _Role.teacher   => AppTheme.infoBlue,
        _Role.principal => const Color(0xFF7C3AED),
      };

  IconData _iconFor(_Role r) => switch (r) {
        _Role.student   => Icons.school_rounded,
        _Role.teacher   => Icons.person_rounded,
        _Role.principal => Icons.business_center_rounded,
      };

  String _labelFor(_Role r) => switch (r) {
        _Role.student   => 'Student',
        _Role.teacher   => 'Teacher',
        _Role.principal => 'Principal',
      };
}

// ── Text field ─────────────────────────────────────────────────────────────────
class _LoginInput extends ConsumerWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final int? maxLength;
  final TextCapitalization textCapitalization;
  final String? Function(String?)? validator;

  const _LoginInput({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.obscureText = false,
    this.maxLength,
    this.textCapitalization = TextCapitalization.none,
    this.validator,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      maxLength: maxLength,
      textCapitalization: textCapitalization,
      validator: validator,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppTheme.darkSlate,
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.primary, size: 20),
        counterText: '',
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE2E8E6)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE2E8E6)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppTheme.primary, width: 2),
        ),
        labelStyle: const TextStyle(color: AppTheme.textMuted, fontSize: 14),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      ),
    );
  }
}

// ── Why join item ──────────────────────────────────────────────────────────────
class _WhyItem extends ConsumerWidget {
  final IconData icon;
  final String label;
  const _WhyItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            color: AppTheme.bgTint1,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppTheme.primary, size: 24),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppTheme.textMuted,
          ),
        ),
      ],
    );
  }
}
