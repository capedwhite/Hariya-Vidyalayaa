import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/router/app_router.dart';
import '../providers/weekly_check_in_provider.dart';

// ─── Constants ────────────────────────────────────────────────────────────────

const _kSections = [
  (title: 'Laundry',               icon: Icons.local_laundry_service_rounded),
  (title: 'Shopping & Consumption', icon: Icons.shopping_bag_outlined),
  (title: 'Water Heating',          icon: Icons.water_drop_rounded),
  (title: 'Electronics & Devices',  icon: Icons.devices_rounded),
];

// ─── Screen ───────────────────────────────────────────────────────────────────

class WeeklyCheckInScreen extends ConsumerStatefulWidget {
  const WeeklyCheckInScreen({super.key});

  @override
  ConsumerState<WeeklyCheckInScreen> createState() =>
      _WeeklyCheckInScreenState();
}

class _WeeklyCheckInScreenState extends ConsumerState<WeeklyCheckInScreen> {
  final _ctrl = PageController();
  int _page = 0;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    setState(() => _page = page);
    _ctrl.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  bool _sectionValid(WeeklyCheckInState s, int page) {
    switch (page) {
      case 0:
        return s.section1Valid;
      case 1:
        return s.section2Valid;
      case 2:
        return s.section3Valid;
      case 3:
        return s.section4Valid;
      default:
        return false;
    }
  }

  Future<void> _submit() async {
    final result =
        await ref.read(weeklyCheckInProvider.notifier).submit();
    if (result != null && mounted) {
      context.go(AppRoutes.weeklyResult);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(weeklyCheckInProvider);
    final isFriday = DateTime.now().weekday == DateTime.friday;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            if (!isFriday)
              _FridayBanner(),
            _buildProgress(),
            _buildSectionTitle(),
            Expanded(
              child: PageView(
                controller: _ctrl,
                physics: const NeverScrollableScrollPhysics(),
                children: const [
                  _Section1(),
                  _Section2(),
                  _Section3(),
                  _Section4(),
                ],
              ),
            ),
            _buildNavBar(s),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.go(AppRoutes.studentDashboard),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: const Icon(Icons.arrow_back_rounded,
                  color: AppTheme.darkSlate, size: 20),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Weekly Check-in',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.darkSlate)),
                Text('Track your weekly household impact',
                    style: TextStyle(fontSize: 11, color: AppTheme.gray400)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppTheme.bgMint,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.borderMint),
            ),
            child: Text(
              'Every Friday',
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgress() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: List.generate(_kSections.length, (i) {
          final active = i == _page;
          final done = i < _page;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i < _kSections.length - 1 ? 6 : 0),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: 4,
                decoration: BoxDecoration(
                  color: done
                      ? AppTheme.primary
                      : active
                          ? AppTheme.primary
                          : AppTheme.gray200,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSectionTitle() {
    final section = _kSections[_page];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.bgMint,
              borderRadius: BorderRadius.circular(10),
            ),
            child:
                Icon(section.icon, color: AppTheme.primary, size: 20),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Section ${_page + 1} of ${_kSections.length}',
                style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.gray400),
              ),
              Text(
                section.title,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.darkSlate),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavBar(WeeklyCheckInState s) {
    final valid = _sectionValid(s, _page);
    final isLast = _page == _kSections.length - 1;
    final isFriday = DateTime.now().weekday == DateTime.friday;
    // Submit is only allowed on Fridays; navigation between sections is always allowed
    final canTap = isLast ? (valid && isFriday) : valid;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Friday-only lock notice shown on last page when it's not Friday
        if (isLast && !isFriday)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            color: Colors.white,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFCC80)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock_clock_rounded,
                      color: Color(0xFFD05000), size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Submissions open every Friday. Fill in your answers and come back then!',
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF7C3A00)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppTheme.borderLight)),
      ),
      child: Row(
        children: [
          if (_page > 0) ...[
            GestureDetector(
              onTap: () => _goTo(_page - 1),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: AppTheme.bgPage,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.borderLight),
                ),
                child: const Text('Previous',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.darkSlate)),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: GestureDetector(
              onTap: canTap
                  ? isLast
                      ? _submit
                      : () => _goTo(_page + 1)
                  : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: canTap ? AppTheme.primary : AppTheme.gray300,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (s.isSubmitting)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    else ...[
                      if (isLast && !isFriday)
                        const Icon(Icons.lock_rounded,
                            color: Colors.white70, size: 16)
                      else
                      Text(
                        isLast ? 'Submit' : 'Next',
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        isLast
                            ? Icons.check_rounded
                            : Icons.arrow_forward_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),    // closes main Container (nav bar)
  ],      // closes Column.children
  );      // closes Column
}
}

// ─── Friday Banner ────────────────────────────────────────────────────────────

class _FridayBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final daysUntilFriday = (DateTime.friday - now.weekday + 7) % 7;
    final label = daysUntilFriday == 0
        ? 'Due today!'
        : 'Due in $daysUntilFriday day${daysUntilFriday == 1 ? '' : 's'} (Friday)';

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.bgOrange,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderOrange),
      ),
      child: Row(
        children: [
          const Icon(Icons.event_rounded,
              color: Color(0xFFD05000), size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Weekly check-ins are submitted on Fridays. $label',
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF7C3A00)),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Section 1: Laundry ───────────────────────────────────────────────────────

class _Section1 extends ConsumerWidget {
  const _Section1();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(weeklyCheckInProvider);
    final n = ref.read(weeklyCheckInProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _QuestionCard(
            label: 'Q1. How many times was laundry washed for you this week?',
            child: _OptionGroup(
              selected: s.q1,
              options: const [
                ('0', '0 times'),
                ('1', '1 time'),
                ('2-3', '2–3 times'),
                ('4+', '4+ times'),
              ],
              onSelect: n.setQ1,
            ),
          ),
          const SizedBox(height: 16),
          _QuestionCard(
            label: 'Q2. How was most of your laundry washed?',
            child: _OptionGroup(
              selected: s.q2,
              options: const [
                ('machine', 'Washing machine'),
                ('hand', 'Hand-washed'),
              ],
              onSelect: n.setQ2,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Section 2: Shopping ─────────────────────────────────────────────────────

class _Section2 extends ConsumerWidget {
  const _Section2();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(weeklyCheckInProvider);
    final n = ref.read(weeklyCheckInProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _QuestionCard(
            label:
                'Q3. Did you or your family buy any new clothing or shoes this week?',
            child: _OptionGroup(
              selected: s.q3,
              options: const [
                ('no', 'No'),
                ('1', 'Yes, 1 item'),
                ('2-3', 'Yes, 2–3 items'),
                ('4+', 'Yes, 4 or more'),
              ],
              onSelect: n.setQ3,
            ),
          ),
          const SizedBox(height: 16),
          _QuestionCard(
            label: 'Q4. Did you buy any stationery or school supplies?',
            child: _OptionGroup(
              selected: s.q4,
              options: const [
                ('no', 'No'),
                ('<100', 'Yes — less than NPR 100'),
                ('100-500', 'Yes — NPR 100–500'),
                ('500-1000', 'Yes — NPR 500–1,000'),
                ('>1000', 'Yes — more than NPR 1,000'),
              ],
              onSelect: n.setQ4,
            ),
          ),
          const SizedBox(height: 16),
          _QuestionCard(
            label:
                'Q5. Did you or your family buy any new electronics or gadgets?',
            child: _OptionGroup(
              selected: s.q5,
              options: const [
                ('no', 'No'),
                ('<1000', 'Yes — less than NPR 1,000'),
                ('1000-5000', 'Yes — NPR 1,000–5,000'),
                ('5000-20000', 'Yes — NPR 5,000–20,000'),
                ('>20000', 'Yes — more than NPR 20,000'),
              ],
              onSelect: n.setQ5,
            ),
          ),
          const SizedBox(height: 16),
          _QuestionCard(
            label:
                'Q6. Did you or your family buy packaged toiletries or cleaning products?',
            child: _OptionGroup(
              selected: s.q6,
              options: const [
                ('no', 'No'),
                ('<100', 'Yes — less than NPR 100'),
                ('100-500', 'Yes — NPR 100–500'),
                ('500-1000', 'Yes — NPR 500–1,000'),
                ('>1000', 'Yes — more than NPR 1,000'),
              ],
              onSelect: n.setQ6,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Section 3: Water Heating ─────────────────────────────────────────────────

class _Section3 extends ConsumerWidget {
  const _Section3();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(weeklyCheckInProvider);
    final n = ref.read(weeklyCheckInProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _QuestionCard(
            label:
                'Q7. How many times did you use hot water for showering or bathing?',
            child: _OptionGroup(
              selected: s.q7,
              options: const [
                ('0', '0 times (cold water only)'),
                ('1-3', '1–3 times'),
                ('4-6', '4–6 times'),
                ('7+', '7 or more times'),
              ],
              onSelect: n.setQ7,
            ),
          ),
          const SizedBox(height: 16),
          _QuestionCard(
            label: 'Q8. How was the water mostly heated?',
            child: _OptionGroup(
              selected: s.q8,
              options: const [
                ('electric', 'Electric geyser / electric water heater'),
                ('lpg', 'Gas heater (LPG cylinder)'),
                ('solar', 'Solar water heater'),
                ('cold', 'I used cold water'),
              ],
              onSelect: n.setQ8,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Section 4: Electronics ───────────────────────────────────────────────────

class _Section4 extends ConsumerWidget {
  const _Section4();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(weeklyCheckInProvider);
    final n = ref.read(weeklyCheckInProvider.notifier);
    final needsHours = s.q11.contains('ac') || s.q11.contains('heater');

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _QuestionCard(
            label:
                'Q9. On average, how many hours per day did you use screens for non-school activities?',
            child: _OptionGroup(
              selected: s.q9,
              options: const [
                ('<1', 'Less than 1 hour'),
                ('1-2', '1–2 hours'),
                ('3-4', '3–4 hours'),
                ('5+', '5 or more hours'),
              ],
              onSelect: n.setQ9,
            ),
          ),
          const SizedBox(height: 16),
          _QuestionCard(
            label: 'Q9b. What was your primary device for screen use?',
            child: _OptionGroup(
              selected: s.q9b,
              options: const [
                ('smartphone', 'Smartphone (5W)'),
                ('tablet', 'Tablet (15W)'),
                ('laptop', 'Laptop (50W)'),
                ('desktop', 'Desktop computer + monitor (150W)'),
                ('tv', 'Television (100W)'),
              ],
              onSelect: n.setQ9b,
            ),
          ),
          const SizedBox(height: 16),
          _QuestionCard(
            label:
                'Q10. How many devices did you leave plugged in and charging overnight?',
            child: _OptionGroup(
              selected: s.q10,
              options: const [
                ('none', 'None'),
                ('1', '1 device'),
                ('2-3', '2–3 devices'),
                ('4+', '4 or more devices'),
              ],
              onSelect: n.setQ10,
            ),
          ),
          const SizedBox(height: 16),
          _QuestionCard(
            label: 'Q11. Did you use any of the following at home this week?',
            hint: 'Select all that apply',
            child: _MultiSelect(
              selected: s.q11,
              options: const [
                ('ac', 'Air conditioner'),
                ('heater', 'Electric heater'),
                ('microwave', 'Microwave or electric oven'),
                ('none', 'None of these'),
              ],
              onToggle: n.toggleQ11,
            ),
          ),
          if (needsHours) ...[
            const SizedBox(height: 16),
            _QuestionCard(
              label:
                  'Q11b. On average, how many hours per day was it running?',
              child: _OptionGroup(
                selected: s.q11b,
                options: const [
                  ('<1', 'Less than 1 hour'),
                  ('1-2', '1–2 hours'),
                  ('3-4', '3–4 hours'),
                  ('5+', '5 or more hours'),
                ],
                onSelect: n.setQ11b,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Shared Question Widgets ──────────────────────────────────────────────────

class _QuestionCard extends StatelessWidget {
  final String label;
  final String? hint;
  final Widget child;

  const _QuestionCard({
    required this.label,
    required this.child,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.darkSlate,
                  height: 1.4)),
          if (hint != null) ...[
            const SizedBox(height: 2),
            Text(hint!,
                style: const TextStyle(
                    fontSize: 11, color: AppTheme.gray400)),
          ],
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

// Single-select radio-style option group
class _OptionGroup extends StatelessWidget {
  final String? selected;
  final List<(String, String)> options;
  final ValueChanged<String> onSelect;

  const _OptionGroup({
    required this.selected,
    required this.options,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: options.map((opt) {
        final (value, label) = opt;
        final isSelected = selected == value;
        return GestureDetector(
          onTap: () => onSelect(value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.bgMint : AppTheme.bgPage,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppTheme.primary : AppTheme.borderLight,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.primary
                          : AppTheme.borderMid,
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? Center(
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppTheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: isSelected
                          ? AppTheme.darkSlate
                          : AppTheme.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// Multi-select checkbox-style option group (for Q11)
class _MultiSelect extends StatelessWidget {
  final Set<String> selected;
  final List<(String, String)> options;
  final ValueChanged<String> onToggle;

  const _MultiSelect({
    required this.selected,
    required this.options,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: options.map((opt) {
        final (value, label) = opt;
        final isSelected = selected.contains(value);
        return GestureDetector(
          onTap: () => onToggle(value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.bgMint : AppTheme.bgPage,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppTheme.primary : AppTheme.borderLight,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.primary
                          : AppTheme.borderMid,
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check_rounded,
                          color: Colors.white, size: 12)
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: isSelected
                          ? AppTheme.darkSlate
                          : AppTheme.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
