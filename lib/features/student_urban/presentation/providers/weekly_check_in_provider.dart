import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../features/carbon_engine/weekly_carbon_calculator.dart';

// ─── State ────────────────────────────────────────────────────────────────────

class WeeklyCheckInState {
  // Section 1: Laundry
  final String? q1;
  final String? q2;

  // Section 2: Shopping
  final String? q3;
  final String? q4;
  final String? q5;
  final String? q6;

  // Section 3: Water Heating
  final String? q7;
  final String? q8;

  // Section 4: Electronics
  final String? q9;
  final String? q9b;
  final String? q10;
  final Set<String> q11;
  final String? q11b;

  // Result
  final WeeklyCo2Result? result;
  final bool isSubmitting;
  final bool hasSubmittedThisWeek;

  const WeeklyCheckInState({
    this.q1,
    this.q2,
    this.q3,
    this.q4,
    this.q5,
    this.q6,
    this.q7,
    this.q8,
    this.q9,
    this.q9b,
    this.q10,
    this.q11 = const {},
    this.q11b,
    this.result,
    this.isSubmitting = false,
    this.hasSubmittedThisWeek = false,
  });

  WeeklyCheckInState copyWith({
    String? q1,
    String? q2,
    String? q3,
    String? q4,
    String? q5,
    String? q6,
    String? q7,
    String? q8,
    String? q9,
    String? q9b,
    String? q10,
    Set<String>? q11,
    Object? q11b = _sentinel,
    WeeklyCo2Result? result,
    bool? isSubmitting,
    bool? hasSubmittedThisWeek,
  }) {
    return WeeklyCheckInState(
      q1:                  q1  ?? this.q1,
      q2:                  q2  ?? this.q2,
      q3:                  q3  ?? this.q3,
      q4:                  q4  ?? this.q4,
      q5:                  q5  ?? this.q5,
      q6:                  q6  ?? this.q6,
      q7:                  q7  ?? this.q7,
      q8:                  q8  ?? this.q8,
      q9:                  q9  ?? this.q9,
      q9b:                 q9b ?? this.q9b,
      q10:                 q10 ?? this.q10,
      q11:                 q11 ?? this.q11,
      q11b:                identical(q11b, _sentinel) ? this.q11b : q11b as String?,
      result:              result           ?? this.result,
      isSubmitting:        isSubmitting     ?? this.isSubmitting,
      hasSubmittedThisWeek: hasSubmittedThisWeek ?? this.hasSubmittedThisWeek,
    );
  }

  // ── Per-section validation ─────────────────────────────────────────────────

  bool get section1Valid => q1 != null && q2 != null;

  bool get section2Valid =>
      q3 != null && q4 != null && q5 != null && q6 != null;

  bool get section3Valid => q7 != null && q8 != null;

  bool get section4Valid {
    if (q9 == null || q9b == null || q10 == null || q11.isEmpty) return false;
    final needsHours = q11.contains('ac') || q11.contains('heater');
    return !needsHours || q11b != null;
  }

  bool get allValid =>
      section1Valid && section2Valid && section3Valid && section4Valid;
}

// Sentinel for nullable copyWith
const _sentinel = Object();

// ─── Notifier ─────────────────────────────────────────────────────────────────

class WeeklyCheckInNotifier extends Notifier<WeeklyCheckInState> {
  static const _prefKey = 'weekly_checkin_week';

  @override
  WeeklyCheckInState build() {
    _init();
    return const WeeklyCheckInState();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    if (saved == _thisWeekKey()) {
      state = state.copyWith(hasSubmittedThisWeek: true);
    }
  }

  // Returns the ISO Monday date string for the current week
  String _thisWeekKey() {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    return '${monday.year}-'
        '${monday.month.toString().padLeft(2, '0')}-'
        '${monday.day.toString().padLeft(2, '0')}';
  }

  // ── Section 1 setters ──────────────────────────────────────────────────────

  void setQ1(String v) => state = state.copyWith(q1: v);
  void setQ2(String v) => state = state.copyWith(q2: v);

  // ── Section 2 setters ──────────────────────────────────────────────────────

  void setQ3(String v) => state = state.copyWith(q3: v);
  void setQ4(String v) => state = state.copyWith(q4: v);
  void setQ5(String v) => state = state.copyWith(q5: v);
  void setQ6(String v) => state = state.copyWith(q6: v);

  // ── Section 3 setters ──────────────────────────────────────────────────────

  void setQ7(String v) => state = state.copyWith(q7: v);
  void setQ8(String v) => state = state.copyWith(q8: v);

  // ── Section 4 setters ──────────────────────────────────────────────────────

  void setQ9(String v)  => state = state.copyWith(q9: v);
  void setQ9b(String v) => state = state.copyWith(q9b: v);
  void setQ10(String v) => state = state.copyWith(q10: v);

  void toggleQ11(String appliance) {
    final current = Set<String>.from(state.q11);
    if (appliance == 'none') {
      // Selecting "none" clears all others
      state = state.copyWith(q11: {'none'}, q11b: null);
      return;
    }
    // Selecting any specific appliance clears "none"
    current.remove('none');
    if (current.contains(appliance)) {
      current.remove(appliance);
    } else {
      current.add(appliance);
    }
    // If neither AC nor heater remain, clear q11b
    final needsHours = current.contains('ac') || current.contains('heater');
    state = state.copyWith(q11: current, q11b: needsHours ? state.q11b : null);
  }

  void setQ11b(String v) => state = state.copyWith(q11b: v);

  // ── Submit ─────────────────────────────────────────────────────────────────

  Future<WeeklyCo2Result?> submit() async {
    if (!state.allValid) return null;
    state = state.copyWith(isSubmitting: true);

    final input = WeeklyCheckInInput(
      q1LaundryTimes:  state.q1!,
      q2LaundryMethod: state.q2!,
      q3Clothing:      state.q3!,
      q4Stationery:    state.q4!,
      q5Electronics:   state.q5!,
      q6Toiletries:    state.q6!,
      q7HotWater:      state.q7!,
      q8WaterMethod:   state.q8!,
      q9ScreenTime:    state.q9!,
      q9bDevice:       state.q9b!,
      q10Charging:     state.q10!,
      q11Appliances:   state.q11,
      q11bHours:       state.q11b,
    );

    final result = WeeklyCarbonCalculator.calculate(input);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, _thisWeekKey());

    state = state.copyWith(
      result: result,
      isSubmitting: false,
      hasSubmittedThisWeek: true,
    );

    return result;
  }
}

// ─── Provider ─────────────────────────────────────────────────────────────────

final weeklyCheckInProvider =
    NotifierProvider<WeeklyCheckInNotifier, WeeklyCheckInState>(
  WeeklyCheckInNotifier.new,
);

// Quick read: was this week already submitted?
final weeklySubmittedProvider = Provider<bool>((ref) {
  return ref.watch(weeklyCheckInProvider).hasSubmittedThisWeek;
});
