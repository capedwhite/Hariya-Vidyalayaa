import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/l10n/language_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/providers/user_profile_provider.dart';
import '../providers/check_in_provider.dart';
import '../providers/dashboard_data_provider.dart';
import '_student_bottom_nav.dart';

// Section accent colors matching Figma
const _kGreen  = Color(0xFF109070); // Travel
const _kOrange = Color(0xFFEA580C); // Food & Water
const _kBlue   = Color(0xFF3591FD); // Waste & Resources
const _kAmber  = Color(0xFFF59E0B); // Energy

const _kOrangeBg = Color(0xFFFFF7ED);
const _kBlueBg   = Color(0xFFE7F2FF);
const _kAmberBg  = Color(0xFFFFFBEB);

class CheckInScreen extends ConsumerStatefulWidget {
  const CheckInScreen({super.key});

  @override
  ConsumerState<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends ConsumerState<CheckInScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
    _tabCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  void _next() {
    if (_tabCtrl.index < 3) {
      _tabCtrl.animateTo(_tabCtrl.index + 1);
    } else {
      _submit();
    }
  }

  Future<void> _submit() async {
    final profile = ref.read(currentUserProfileProvider).value;
    final distance =
        double.tryParse(profile?['home_distance_km']?.toString() ?? '3') ?? 3.0;
    final streak = profile?['current_streak'] as int? ?? 0;
    await ref.read(checkInProvider.notifier).calculate(
          distanceKm: distance,
          currentStreak: streak,
        );
    if (!mounted) return;
    context.go(AppRoutes.studentResult);
  }

  static const _catKeys = ['travel', 'food', 'waste', 'energy'];
  static const _totals  = [2, 3, 2, 4];
  static const _colors  = [_kGreen, _kOrange, _kBlue, _kAmber];
  static const _icons   = [
    Icons.directions_walk_rounded,
    Icons.restaurant_rounded,
    Icons.delete_outline_rounded,
    Icons.bolt_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(appTranslationsProvider);
    final categories = [t.checkInTravel, t.checkInFood, t.checkInWaste, t.checkInEnergy];
    final alreadyDoneAsync = ref.watch(hasCheckedInTodayProvider);

    // Loading — wait before showing the form to avoid a flash of the form
    if (alreadyDoneAsync.isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF4FBF8),
        body: Center(child: CircularProgressIndicator(color: AppTheme.primary)),
      );
    }

    // Already checked in today → show done screen instead of form
    if (alreadyDoneAsync.valueOrNull == true) {
      return _DoneForTodayScreen(
        onGoToDashboard: () => context.go(AppRoutes.studentDashboard),
      );
    }

    final state  = ref.watch(checkInProvider);
    final streak = ref.watch(currentUserProfileProvider).value?['current_streak'] as int? ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF8),
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  _CircleBtn(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => context.go(AppRoutes.studentDashboard),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(t.checkInTitle,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.darkSlate,
                            )),
                        Text(t.checkInSubtitle,
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.gray400,
                              letterSpacing: 0.5,
                            )),
                      ],
                    ),
                  ),
                  _StreakBadge(streak: streak),
                ],
              ),
            ),

            // ── Progress hero ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: _kGreen,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.checkInHero,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              )),
                          const SizedBox(height: 4),
                          Text(t.checkInHeroSub,
                              style: const TextStyle(fontSize: 12, color: Colors.white70)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 28),
                          const SizedBox(height: 4),
                          Text(t.checkInEarnXp,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              )),
                          Text(t.checkInEarnXpSub,
                              style: const TextStyle(fontSize: 9, color: Colors.white70),
                              textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Category tabs ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(4, (i) {
                  final active = _tabCtrl.index == i;
                  final done   = state.completedCount(_catKeys[i]);
                  return _CategoryTab(
                    label:     categories[i],
                    icon:      _icons[i],
                    completed: done,
                    total:     _totals[i],
                    active:    active,
                    color:     _colors[i],
                    onTap:     () => _tabCtrl.animateTo(i),
                  );
                }),
              ),
            ),

            const SizedBox(height: 14),

            // ── Tab pages ─────────────────────────────────────────────────
            Expanded(
              child: TabBarView(
                controller: _tabCtrl,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _TravelPage(state: state),
                  _FoodPage(state: state),
                  _WastePage(state: state),
                  _EnergyPage(state: state),
                ],
              ),
            ),

            // ── Next / Submit button ──────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (_tabCtrl.index > 0)
                    GestureDetector(
                      onTap: () => _tabCtrl.animateTo(_tabCtrl.index - 1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.borderLight),
                        ),
                        child: const Icon(Icons.navigate_before_rounded,
                            size: 20, color: AppTheme.darkSlate),
                      ),
                    ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _next,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _colors[_tabCtrl.index],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _tabCtrl.index < 3 ? t.checkInNext : t.checkInSubmit,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.navigate_next_rounded, size: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const StudentBottomNav(currentIndex: 1),
    );
  }
}

// ── Category tab indicator ────────────────────────────────────────────────────
class _CategoryTab extends ConsumerWidget {
  final String label;
  final IconData icon;
  final int completed;
  final int total;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  const _CategoryTab({
    required this.label,
    required this.icon,
    required this.completed,
    required this.total,
    required this.active,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final done = completed >= total;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: active ? color : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: active ? color : (done ? color : AppTheme.borderLight),
                    width: active ? 2 : 1.5,
                  ),
                  boxShadow: active
                      ? [BoxShadow(color: color.withValues(alpha: 0.25), blurRadius: 6)]
                      : null,
                ),
                child: Icon(icon, color: active ? Colors.white : (done ? color : AppTheme.gray400), size: 20),
              ),
              if (done)
                Positioned(
                  right: 0, top: 0,
                  child: Container(
                    width: 14, height: 14,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                    child: const Icon(Icons.check, color: Colors.white, size: 9),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(label,
              style: TextStyle(
                fontSize: 10,
                color: active ? color : AppTheme.darkSlate,
                fontWeight: FontWeight.w600,
              )),
          Text('$completed/$total',
              style: TextStyle(
                fontSize: 10,
                color: active ? color : AppTheme.gray400,
                fontWeight: FontWeight.w500,
              )),
          const SizedBox(height: 4),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 3, width: 48,
            decoration: BoxDecoration(
              color: active ? color : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Section card ──────────────────────────────────────────────────────────────
class _SectionCard extends ConsumerWidget {
  final String number;
  final String title;
  final String subtitle;
  final String completedLabel;
  final Color accentColor;
  final Color headerBg;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.completedLabel,
    required this.accentColor,
    required this.headerBg,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: AppTheme.gray200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              decoration: BoxDecoration(
                color: headerBg,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: accentColor, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$number. $title',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: accentColor,
                            )),
                        Text(subtitle,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.darkSlate,
                            )),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(completedLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: accentColor,
                        )),
                  ),
                ],
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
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

// ── Question label ────────────────────────────────────────────────────────────
class _Q extends StatelessWidget {
  final int number;
  final String text;
  final Color color;
  const _Q({required this.number, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24, height: 24,
            margin: const EdgeInsets.only(top: 1),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Center(
              child: Text('$number',
                  style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
          ),
        ],
      ),
    );
  }
}

// ── 2×2 icon grid (single-select) ────────────────────────────────────────────
class _IconGrid extends ConsumerWidget {
  final List<(String, IconData, String)> options;
  final String? selected;
  final Color accentColor;
  final ValueChanged<String> onSelect;
  final int columns;

  const _IconGrid({
    required this.options,
    required this.selected,
    required this.accentColor,
    required this.onSelect,
    this.columns = 2,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GridView.count(
      crossAxisCount: columns,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.6,
      children: options.map((opt) {
        final active = selected == opt.$3;
        return _GridCell(
          label: opt.$1,
          icon: opt.$2,
          active: active,
          accentColor: accentColor,
          onTap: () => onSelect(opt.$3),
        );
      }).toList(),
    );
  }
}

// ── Icon grid multi-select ────────────────────────────────────────────────────
class _MultiIconGrid extends ConsumerWidget {
  final List<(String, IconData, String)> options;
  final Set<String> selected;
  final Color accentColor;
  final ValueChanged<String> onToggle;
  final int columns;

  const _MultiIconGrid({
    required this.options,
    required this.selected,
    required this.accentColor,
    required this.onToggle,
    this.columns = 2,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GridView.count(
      crossAxisCount: columns,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.6,
      children: options.map((opt) {
        final active = selected.contains(opt.$3);
        return _GridCell(
          label: opt.$1,
          icon: opt.$2,
          active: active,
          accentColor: accentColor,
          onTap: () => onToggle(opt.$3),
          multi: true,
        );
      }).toList(),
    );
  }
}

class _GridCell extends ConsumerWidget {
  final String label;
  final IconData icon;
  final bool active;
  final Color accentColor;
  final VoidCallback onTap;
  final bool multi;

  const _GridCell({
    required this.label,
    required this.icon,
    required this.active,
    required this.accentColor,
    required this.onTap,
    this.multi = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        decoration: BoxDecoration(
          color: active ? accentColor.withValues(alpha: 0.10) : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? accentColor : const Color(0xFFF3F4F6),
            width: active ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: active ? accentColor : AppTheme.gray400),
            const SizedBox(height: 4),
            Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: active ? accentColor : const Color(0xFF4B5563),
                )),
          ],
        ),
      ),
    );
  }
}

// ── Yes/No row ────────────────────────────────────────────────────────────────
class _YesNo extends ConsumerWidget {
  final bool? value;
  final Color accentColor;
  final ValueChanged<bool> onChanged;

  const _YesNo({required this.value, required this.accentColor, required this.onChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    return Row(
      children: [
        _YesNoBtn(
          label: t.checkInYes,
          icon: Icons.check_circle_rounded,
          selected: value == true,
          color: accentColor,
          onTap: () => onChanged(true),
        ),
        const SizedBox(width: 12),
        _YesNoBtn(
          label: t.checkInNo,
          icon: Icons.cancel_rounded,
          selected: value == false,
          color: AppTheme.gray400,
          onTap: () => onChanged(false),
        ),
      ],
    );
  }
}

class _YesNoBtn extends ConsumerWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _YesNoBtn({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.10) : const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? color : const Color(0xFFF3F4F6),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, size: 22, color: selected ? color : AppTheme.gray400),
              const SizedBox(height: 4),
              Text(label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected ? color : const Color(0xFF374151),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Travel transport grid ─────────────────────────────────────────────────────
class _TransportGrid extends ConsumerWidget {
  final String? selected;
  final ValueChanged<String> onSelect;

  const _TransportGrid({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    final options = [
      (t.checkInWalk,      Icons.directions_walk_rounded,     'walking'),
      (t.checkInBicycle,   Icons.directions_bike_rounded,     'cycling'),
      (t.checkInTempo,     Icons.electric_rickshaw_rounded,   'microbus'),
      (t.checkInBus,       Icons.directions_bus_rounded,      'bus'),
      (t.checkInMotorbike, Icons.two_wheeler_rounded,         'motorbike'),
      (t.checkInCar,       Icons.directions_car_rounded,      'private_vehicle'),
    ];
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1.1,
      children: options.map((opt) {
        final active = selected == opt.$3;
        return _GridCell(
          label: opt.$1,
          icon: opt.$2,
          active: active,
          accentColor: _kGreen,
          onTap: () => onSelect(opt.$3),
        );
      }).toList(),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// TAB PAGES
// ══════════════════════════════════════════════════════════════════════════════

// ── 1. Travel ─────────────────────────────────────────────────────────────────
class _TravelPage extends ConsumerWidget {
  final CheckInState state;
  const _TravelPage({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    final n = ref.read(checkInProvider.notifier);
    final done = state.completedCount('travel');
    return _SectionCard(
      number: '1',
      title: 'Travel & Transport',
      subtitle: "Let's start with how you traveled today.",
      completedLabel: '$done/2 Completed',
      accentColor: _kGreen,
      headerBg: AppTheme.bgMint,
      icon: Icons.directions_walk_rounded,
      children: [
        _Q(number: 1, text: t.checkInQ1Travel, color: _kGreen),
        _TransportGrid(selected: state.transportTo, onSelect: n.selectTransportTo),
        const SizedBox(height: 20),
        _Q(number: 2, text: t.checkInQ2Travel, color: _kGreen),
        _TransportGrid(selected: state.transportHome, onSelect: n.selectTransportHome),
      ],
    );
  }
}

// ── 2. Food & Water ───────────────────────────────────────────────────────────
class _FoodPage extends ConsumerWidget {
  final CheckInState state;
  const _FoodPage({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    final n = ref.read(checkInProvider.notifier);
    final done = state.completedCount('food');

    final lunchOpts = [
      (t.checkInFoodHomeCook, Icons.soup_kitchen_rounded,     'home_cooked'),
      (t.checkInFoodCanteen,  Icons.restaurant_menu_rounded,  'canteen'),
      (t.checkInFoodPackaged, Icons.fastfood_rounded,         'packaged'),
      (t.checkInFoodSkipped,  Icons.remove_circle_outline_rounded, 'skipped'),
    ];

    final includesOpts = [
      (t.checkInFoodChicken, Icons.set_meal_rounded,    'chicken_meat'),
      (t.checkInFoodEgg,     Icons.egg_alt_rounded,     'egg'),
      (t.checkInFoodDairy,   Icons.local_drink_rounded, 'dairy'),
      (t.checkInFoodVeg,     Icons.grass_rounded,       'just_veg'),
    ];

    final wasteOpts = [
      (t.checkInFoodFinished, Icons.done_all_rounded,        'finished_all'),
      (t.checkInFoodSmallBit, Icons.pie_chart_rounded,       'small_bit'),
      (t.checkInFoodQuiteBit, Icons.pie_chart_outline_rounded,'quite_a_bit'),
      (t.checkInFoodALot,     Icons.no_food_rounded,         'a_lot'),
    ];

    return _SectionCard(
      number: '2',
      title: 'Food & Water',
      subtitle: "Let's look at your meals and water choices.",
      completedLabel: '$done/3 Completed',
      accentColor: _kOrange,
      headerBg: _kOrangeBg,
      icon: Icons.restaurant_rounded,
      children: [
        // Q3 — lunch type
        _Q(number: 3, text: t.checkInQ1Food, color: _kOrange),
        _IconGrid(
          options: lunchOpts,
          selected: state.lunchType,
          accentColor: _kOrange,
          onSelect: n.selectLunchType,
        ),
        const SizedBox(height: 18),

        // Q5 — meal includes (multi-select)
        _Q(number: 5, text: t.checkInQ2Food, color: _kOrange),
        _MultiIconGrid(
          options: includesOpts,
          selected: state.mealIncludes,
          accentColor: _kOrange,
          onToggle: n.toggleMealIngredient,
        ),
        const SizedBox(height: 18),

        // Q6 — food waste
        _Q(number: 6, text: t.checkInQ3Food, color: _kOrange),
        _IconGrid(
          options: wasteOpts,
          selected: state.foodWaste,
          accentColor: _kOrange,
          onSelect: n.selectFoodWaste,
        ),
        const SizedBox(height: 18),

        // Q7 — reusable bottle
        _Q(number: 7, text: t.checkInQ4Food, color: _kOrange),
        _YesNo(
          value: state.usedReusableBottle,
          accentColor: _kOrange,
          onChanged: n.setReusableBottle,
        ),
      ],
    );
  }
}

// ── 3. Waste & Resources ──────────────────────────────────────────────────────
class _WastePage extends ConsumerWidget {
  final CheckInState state;
  const _WastePage({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    final n = ref.read(checkInProvider.notifier);
    final done = state.completedCount('waste');

    final plasticOpts = [
      (t.checkInWasteSnackPkt,      Icons.fastfood_rounded,          'snack_packet'),
      (t.checkInWastePlasticBottle, Icons.water_drop_rounded,        'plastic_bottle'),
      (t.checkInWasteCutlery,       Icons.restaurant_rounded,        'cutlery'),
    ];

    final paperOpts = [
      (t.checkInWasteTissues,  Icons.receipt_long_rounded, 'tissues'),
      (t.checkInWasteSheets,   Icons.description_rounded,  'sheets'),
      (t.checkInWastePaperCup, Icons.coffee_rounded,       'paper_cup'),
    ];

    final plasticLevelOpts = [
      (t.checkInWasteNone,   Icons.block_rounded,         'none'),
      (t.checkInWasteLittle, Icons.compress_rounded,      'a_little'),
      (t.checkInWasteLot,    Icons.density_large_rounded, 'a_lot'),
    ];

    final disposalOpts = [
      (t.checkInWasteSortedBin,  Icons.delete_rounded,    'sorted_bin'),
      (t.checkInWasteMixedBin,   Icons.recycling_rounded, 'mixed_bin'),
      (t.checkInWasteLeftAround, Icons.warning_rounded,   'left_around'),
    ];

    return _SectionCard(
      number: '3',
      title: 'Waste & Resources',
      subtitle: "Let's think about how we use and dispose.",
      completedLabel: '$done/2 Completed',
      accentColor: _kBlue,
      headerBg: _kBlueBg,
      icon: Icons.delete_sweep_rounded,
      children: [
        // Q8 — plastic items (multi-select)
        _Q(number: 8, text: t.checkInQ1Waste, color: _kBlue),
        _MultiIconGrid(
          options: plasticOpts,
          selected: state.plasticItems,
          accentColor: _kBlue,
          onToggle: n.togglePlasticItem,
          columns: 3,
        ),
        const SizedBox(height: 18),

        // Q9 — paper items (multi-select)
        _Q(number: 9, text: t.checkInQ2Waste, color: _kBlue),
        _MultiIconGrid(
          options: paperOpts,
          selected: state.paperItems,
          accentColor: _kBlue,
          onToggle: n.togglePaperItem,
          columns: 3,
        ),
        const SizedBox(height: 18),

        // Q10 — refilled bottle
        _Q(number: 10, text: t.checkInQ3Waste, color: _kBlue),
        _YesNo(
          value: state.refilledBottle,
          accentColor: _kBlue,
          onChanged: n.setRefilledBottle,
        ),
        const SizedBox(height: 18),

        // Q11 — how much thrown away
        _Q(number: 11, text: t.checkInQ4Waste, color: _kBlue),
        _IconGrid(
          options: plasticLevelOpts,
          selected: state.plasticWasteLevel,
          accentColor: _kBlue,
          onSelect: n.selectPlasticWaste,
          columns: 3,
        ),
        const SizedBox(height: 18),

        // Q12 — disposal method
        _Q(number: 12, text: t.checkInQ5Waste, color: _kBlue),
        _IconGrid(
          options: disposalOpts,
          selected: state.wasteDisposal,
          accentColor: _kBlue,
          onSelect: n.selectWasteDisposal,
          columns: 3,
        ),
      ],
    );
  }
}

// ── 4. Energy ─────────────────────────────────────────────────────────────────
class _EnergyPage extends ConsumerWidget {
  final CheckInState state;
  const _EnergyPage({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    final n    = ref.read(checkInProvider.notifier);
    final done = state.completedCount('energy');

    return _SectionCard(
      number: '4',
      title: 'Energy Usage',
      subtitle: 'Did you notice any energy being wasted at school today?',
      completedLabel: '$done/4 Completed',
      accentColor: _kAmber,
      headerBg: _kAmberBg,
      icon: Icons.bolt_rounded,
      children: [
        _EnergyQuestion(
          number: 13,
          question: t.checkInQ13Energy,
          followUpLabel: t.checkInEnergyFollowUpPlural,
          mainAnswer: state.lightsLeft,
          followUpAnswer: state.lightsTurnedOff,
          onMain: n.setLightsLeft,
          onFollowUp: n.setLightsTurnedOff,
        ),
        const SizedBox(height: 20),
        _EnergyQuestion(
          number: 14,
          question: t.checkInQ14Energy,
          followUpLabel: t.checkInEnergyFollowUpPlural,
          mainAnswer: state.fansLeft,
          followUpAnswer: state.fansTurnedOff,
          onMain: n.setFansLeft,
          onFollowUp: n.setFansTurnedOff,
        ),
        const SizedBox(height: 20),
        _EnergyQuestion(
          number: 15,
          question: t.checkInQ15Energy,
          followUpLabel: t.checkInEnergyFollowUpSingular,
          mainAnswer: state.projectorLeft,
          followUpAnswer: state.projectorTurnedOff,
          onMain: n.setProjectorLeft,
          onFollowUp: n.setProjectorTurnedOff,
        ),
        const SizedBox(height: 20),
        _EnergyQuestion(
          number: 16,
          question: t.checkInQ16Energy,
          followUpLabel: t.checkInEnergyFollowUpSingular,
          mainAnswer: state.tapLeft,
          followUpAnswer: state.tapTurnedOff,
          onMain: n.setTapLeft,
          onFollowUp: n.setTapTurnedOff,
        ),
      ],
    );
  }
}

// ── Energy question: 3-option picker + conditional follow-up ──────────────────
class _EnergyQuestion extends ConsumerWidget {
  final int number;
  final String question;
  final String followUpLabel;
  final String? mainAnswer;
  final String? followUpAnswer;
  final ValueChanged<String> onMain;
  final ValueChanged<String> onFollowUp;

  const _EnergyQuestion({
    required this.number,
    required this.question,
    required this.followUpLabel,
    required this.mainAnswer,
    required this.followUpAnswer,
    required this.onMain,
    required this.onFollowUp,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(appTranslationsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Q(number: number, text: question, color: _kAmber),
        Row(
          children: [
            _TripleOptionCard(
              label: t.checkInYes,
              icon: Icons.check_rounded,
              value: 'yes',
              selectedValue: mainAnswer,
              selColor: const Color(0xFF16A34A),
              onTap: onMain,
            ),
            const SizedBox(width: 8),
            _TripleOptionCard(
              label: t.checkInNo,
              icon: Icons.close_rounded,
              value: 'no',
              selectedValue: mainAnswer,
              selColor: const Color(0xFFDC2626),
              onTap: onMain,
            ),
            const SizedBox(width: 8),
            _TripleOptionCard(
              label: t.checkInEnergyDidntNotice,
              icon: Icons.visibility_off_outlined,
              value: 'didnt_notice',
              selectedValue: mainAnswer,
              selColor: AppTheme.gray400,
              onTap: onMain,
            ),
          ],
        ),
        if (mainAnswer == 'yes') ...[
          const SizedBox(height: 12),
          Text(
            followUpLabel,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppTheme.darkSlate,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _FollowUpChip(label: t.checkInEnergyYesDid,     value: 'yes_i_did',    selected: followUpAnswer, onTap: onFollowUp),
              const SizedBox(width: 6),
              _FollowUpChip(label: t.checkInEnergyStayedOn,   value: 'stayed_on',    selected: followUpAnswer, onTap: onFollowUp),
              const SizedBox(width: 6),
              _FollowUpChip(label: t.checkInEnergySomeoneDid, value: 'someone_else', selected: followUpAnswer, onTap: onFollowUp),
            ],
          ),
        ],
      ],
    );
  }
}

// ── Three-way option card (Yes / No / Didn't Notice) ─────────────────────────
class _TripleOptionCard extends ConsumerWidget {
  final String label;
  final IconData icon;
  final String value;
  final String? selectedValue;
  final Color selColor;
  final ValueChanged<String> onTap;

  const _TripleOptionCard({
    required this.label,
    required this.icon,
    required this.value,
    required this.selectedValue,
    required this.selColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = selectedValue == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? selColor.withValues(alpha: 0.08) : const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active ? selColor : const Color(0xFFF3F4F6),
              width: active ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: active ? selColor : AppTheme.gray400),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: active ? selColor : AppTheme.gray400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Follow-up chip ────────────────────────────────────────────────────────────
class _FollowUpChip extends ConsumerWidget {
  final String label;
  final String value;
  final String? selected;
  final ValueChanged<String> onTap;

  const _FollowUpChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = selected == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
          decoration: BoxDecoration(
            color: active ? _kAmber.withValues(alpha: 0.10) : const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: active ? _kAmber : const Color(0xFFF3F4F6),
              width: active ? 1.5 : 1,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: active ? _kAmber : AppTheme.gray400,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────
class _CircleBtn extends ConsumerWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40, height: 40,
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
        child: Icon(icon, size: 20, color: AppTheme.darkSlate),
      ),
    );
  }
}

class _StreakBadge extends ConsumerWidget {
  final int streak;
  const _StreakBadge({required this.streak});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.local_fire_department_rounded,
                  color: _kGreen, size: 16),
              const SizedBox(width: 4),
              Text('$streak',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _kGreen,
                  )),
            ],
          ),
          const Text('Day Streak',
              style: TextStyle(fontSize: 10, color: AppTheme.gray400)),
        ],
      ),
    );
  }
}

// ── Already-done-today screen ─────────────────────────────────────────────────

class _DoneForTodayScreen extends ConsumerWidget {
  final VoidCallback onGoToDashboard;
  const _DoneForTodayScreen({required this.onGoToDashboard});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Big green checkmark circle
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppTheme.bgMint,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.borderMint, width: 2),
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppTheme.primary,
                  size: 56,
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                "You're done for today!",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.darkSlate,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                "You've already submitted your daily check-in.\nCome back tomorrow to keep your streak going!",
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.gray400,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onGoToDashboard,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Back to Dashboard',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
