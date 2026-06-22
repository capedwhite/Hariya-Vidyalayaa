import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../carbon_engine/carbon_calculator.dart';
import '../../../gamification/gamification_service.dart';
import '../../../../shared/providers/demo_provider.dart';
import '../../../../shared/providers/user_profile_provider.dart';
import '../../data/daily_log_repository.dart';
import 'dashboard_data_provider.dart';

class CheckInState {
  // Travel
  final String? transportTo;
  final String? transportHome;

  // Food & Water
  final String? lunchType;         // 'home_cooked' | 'canteen' | 'packaged' | 'skipped'
  final Set<String> mealIncludes;  // multi: 'chicken_meat' | 'egg' | 'dairy' | 'just_veg'
  final String? foodWaste;         // 'finished_all' | 'small_bit' | 'quite_a_bit' | 'a_lot'
  final bool? usedReusableBottle;

  // Waste & Resources
  final Set<String> plasticItems;  // multi: 'snack_packet' | 'plastic_bottle' | 'cutlery'
  final Set<String> paperItems;    // multi: 'tissues' | 'sheets' | 'paper_cup'
  final bool? refilledBottle;
  final String? plasticWasteLevel; // 'none' | 'a_little' | 'a_lot'
  final String? wasteDisposal;     // 'sorted_bin' | 'mixed_bin' | 'left_around'

  // Energy — school appliances
  // main: 'yes' | 'no' | 'didnt_notice'
  // follow-up: 'yes_i_did' | 'stayed_on' | 'someone_else'
  final String? lightsLeft;
  final String? lightsTurnedOff;
  final String? fansLeft;
  final String? fansTurnedOff;
  final String? projectorLeft;
  final String? projectorTurnedOff;
  final String? tapLeft;
  final String? tapTurnedOff;

  // Result
  final bool isSubmitting;
  final String? error;
  final DailyCo2Result? result;
  final CheckInXpResult? xpResult;

  const CheckInState({
    this.transportTo,
    this.transportHome,
    this.lunchType,
    this.mealIncludes = const {},
    this.foodWaste,
    this.usedReusableBottle,
    this.plasticItems = const {},
    this.paperItems = const {},
    this.refilledBottle,
    this.plasticWasteLevel,
    this.wasteDisposal,
    this.lightsLeft,
    this.lightsTurnedOff,
    this.fansLeft,
    this.fansTurnedOff,
    this.projectorLeft,
    this.projectorTurnedOff,
    this.tapLeft,
    this.tapTurnedOff,
    this.isSubmitting = false,
    this.error,
    this.result,
    this.xpResult,
  });

  // Derived values for the carbon calculator
  String get derivedMealType {
    if (lunchType == 'skipped') return 'vegan';
    if (mealIncludes.contains('chicken_meat')) return 'meat';
    if (mealIncludes.contains('egg') || mealIncludes.contains('dairy')) return 'vegetarian';
    return 'vegan';
  }

  String get derivedWasteLevel {
    switch (plasticWasteLevel) {
      case 'none':      return 'low';
      case 'a_little':  return 'medium';
      case 'a_lot':     return 'high';
      default:          return 'medium';
    }
  }

  bool get canSubmit =>
      transportTo != null &&
      transportHome != null &&
      lunchType != null &&
      plasticWasteLevel != null;

  int completedCount(String category) {
    switch (category) {
      case 'travel':
        return (transportTo != null ? 1 : 0) + (transportHome != null ? 1 : 0);
      case 'food':
        return (lunchType != null ? 1 : 0) +
            (foodWaste != null ? 1 : 0) +
            (usedReusableBottle != null ? 1 : 0);
      case 'waste':
        return (plasticWasteLevel != null ? 1 : 0) + (wasteDisposal != null ? 1 : 0);
      case 'energy':
        return (lightsLeft != null ? 1 : 0) +
            (fansLeft != null ? 1 : 0) +
            (projectorLeft != null ? 1 : 0) +
            (tapLeft != null ? 1 : 0);
      default:
        return 0;
    }
  }

  CheckInState copyWith({
    String? transportTo,
    String? transportHome,
    String? lunchType,
    Set<String>? mealIncludes,
    String? foodWaste,
    Object? usedReusableBottle = _sentinel,
    Set<String>? plasticItems,
    Set<String>? paperItems,
    Object? refilledBottle = _sentinel,
    String? plasticWasteLevel,
    String? wasteDisposal,
    String? lightsLeft,
    String? lightsTurnedOff,
    String? fansLeft,
    String? fansTurnedOff,
    String? projectorLeft,
    String? projectorTurnedOff,
    String? tapLeft,
    String? tapTurnedOff,
    bool? isSubmitting,
    String? error,
    DailyCo2Result? result,
    CheckInXpResult? xpResult,
  }) =>
      CheckInState(
        transportTo:        transportTo        ?? this.transportTo,
        transportHome:      transportHome      ?? this.transportHome,
        lunchType:          lunchType          ?? this.lunchType,
        mealIncludes:       mealIncludes       ?? this.mealIncludes,
        foodWaste:          foodWaste          ?? this.foodWaste,
        usedReusableBottle: usedReusableBottle == _sentinel
            ? this.usedReusableBottle
            : usedReusableBottle as bool?,
        plasticItems:       plasticItems       ?? this.plasticItems,
        paperItems:         paperItems         ?? this.paperItems,
        refilledBottle:     refilledBottle == _sentinel
            ? this.refilledBottle
            : refilledBottle as bool?,
        plasticWasteLevel:  plasticWasteLevel  ?? this.plasticWasteLevel,
        wasteDisposal:      wasteDisposal      ?? this.wasteDisposal,
        lightsLeft:         lightsLeft         ?? this.lightsLeft,
        lightsTurnedOff:    lightsTurnedOff    ?? this.lightsTurnedOff,
        fansLeft:           fansLeft           ?? this.fansLeft,
        fansTurnedOff:      fansTurnedOff      ?? this.fansTurnedOff,
        projectorLeft:      projectorLeft      ?? this.projectorLeft,
        projectorTurnedOff: projectorTurnedOff ?? this.projectorTurnedOff,
        tapLeft:            tapLeft            ?? this.tapLeft,
        tapTurnedOff:       tapTurnedOff       ?? this.tapTurnedOff,
        isSubmitting:       isSubmitting       ?? this.isSubmitting,
        error:              error,
        result:             result             ?? this.result,
        xpResult:           xpResult           ?? this.xpResult,
      );
}

const _sentinel = Object();

class CheckInNotifier extends Notifier<CheckInState> {
  @override
  CheckInState build() => const CheckInState();

  // Travel
  void selectTransportTo(String v)   => state = state.copyWith(transportTo: v);
  void selectTransportHome(String v) => state = state.copyWith(transportHome: v);

  // Food
  void selectLunchType(String v)     => state = state.copyWith(lunchType: v);
  void toggleMealIngredient(String v) {
    final set = Set<String>.from(state.mealIncludes);
    if (set.contains(v)) { set.remove(v); } else { set.add(v); }
    state = state.copyWith(mealIncludes: set);
  }
  void selectFoodWaste(String v)     => state = state.copyWith(foodWaste: v);
  void setReusableBottle(bool v)     => state = state.copyWith(usedReusableBottle: v);

  // Waste
  void togglePlasticItem(String v) {
    final set = Set<String>.from(state.plasticItems);
    if (set.contains(v)) { set.remove(v); } else { set.add(v); }
    state = state.copyWith(plasticItems: set);
  }
  void togglePaperItem(String v) {
    final set = Set<String>.from(state.paperItems);
    if (set.contains(v)) { set.remove(v); } else { set.add(v); }
    state = state.copyWith(paperItems: set);
  }
  void setRefilledBottle(bool v)     => state = state.copyWith(refilledBottle: v);
  void selectPlasticWaste(String v)  => state = state.copyWith(plasticWasteLevel: v);
  void selectWasteDisposal(String v) => state = state.copyWith(wasteDisposal: v);

  // Energy — school appliances
  void setLightsLeft(String v)        => state = state.copyWith(lightsLeft: v);
  void setLightsTurnedOff(String v)   => state = state.copyWith(lightsTurnedOff: v);
  void setFansLeft(String v)          => state = state.copyWith(fansLeft: v);
  void setFansTurnedOff(String v)     => state = state.copyWith(fansTurnedOff: v);
  void setProjectorLeft(String v)     => state = state.copyWith(projectorLeft: v);
  void setProjectorTurnedOff(String v)=> state = state.copyWith(projectorTurnedOff: v);
  void setTapLeft(String v)           => state = state.copyWith(tapLeft: v);
  void setTapTurnedOff(String v)      => state = state.copyWith(tapTurnedOff: v);

  void reset() => state = const CheckInState();

  Future<void> calculate({required double distanceKm, required int currentStreak}) async {
    if (!state.canSubmit) return;

    // CO2 is pure Dart — compute immediately.
    final result = CarbonCalculator.calculate(
      transportTo:   state.transportTo!,
      transportHome: state.transportHome!,
      distanceKm:    distanceKm,
      mealType:      state.derivedMealType,
      wasteLevel:    state.derivedWasteLevel,
    );

    final isDemo  = ref.read(demoModeProvider);
    final profile = await ref.read(currentUserProfileProvider.future);
    final userId  = profile?['id'] as String? ?? 'anonymous';
    final classId = profile?['class_id'] as String? ?? '';
    final currentXp     = profile?['total_xp'] as int? ?? 0;
    final longestStreak = profile?['longest_streak'] as int? ?? 0;
    final repo = ref.read(dailyLogRepositoryProvider);

    // Streak reset: if no log from yesterday the streak is broken — pass 0
    // so calcCheckInXp produces newStreak = 1.
    final yesterdayLog   = await repo.getYesterdayLog(userId);
    final effectiveStreak = yesterdayLog != null
        ? (profile?['current_streak'] as int? ?? 0)
        : 0;

    final xp = GamificationService.calcCheckInXp(
      currentStreak:      effectiveStreak,
      transportTo:        state.transportTo!,
      transportHome:      state.transportHome,
      lunchType:          state.lunchType,
      mealIncludes:       state.mealIncludes,
      foodWaste:          state.foodWaste,
      usedReusableBottle: state.usedReusableBottle,
      plasticItems:       state.plasticItems,
      refilledBottle:     state.refilledBottle,
      plasticWasteLevel:  state.plasticWasteLevel,
      wasteDisposal:      state.wasteDisposal,
      lightsLeft:         state.lightsLeft,
      lightsTurnedOff:    state.lightsTurnedOff,
      fansLeft:           state.fansLeft,
      fansTurnedOff:      state.fansTurnedOff,
      projectorLeft:      state.projectorLeft,
      projectorTurnedOff: state.projectorTurnedOff,
      tapLeft:            state.tapLeft,
      tapTurnedOff:       state.tapTurnedOff,
    );

    state = state.copyWith(result: result, xpResult: xp);

    // 1. Save daily log (Isar + Supabase)
    final logId = _genId();
    await repo.saveCheckIn(
      userId:         userId,
      classId:        classId,
      transportMode:  state.transportTo!,
      distanceKm:     distanceKm,
      mealType:       state.derivedMealType,
      wasteLevel:     state.derivedWasteLevel,
      co2Kg:          result.totalKg,
      transportCo2Kg: result.transportKg,
      foodCo2Kg:      result.foodKg,
      wasteCo2Kg:     result.wasteKg,
      xpEarned:       xp.total,
    );

    // 2. Save XP event
    await repo.saveXpEvent(
      id:          logId,
      userId:      userId,
      source:      'daily_log',
      xp:          xp.total,
      referenceId: logId,
    );

    // 3. Update XP + streak in profile
    final newTotalXp = currentXp + xp.total;
    final newStreak  = xp.newStreak;
    final newLongest = newStreak > longestStreak ? newStreak : longestStreak;
    final newLevel   = GamificationService.levelForXp(newTotalXp);
    // Atomic XP increment in Supabase — avoids read-then-write race condition.
    if (!isDemo) {
      try {
        await Supabase.instance.client.rpc('increment_user_xp', params: {
          'p_user_id': userId,
          'p_amount':  xp.total,
        });
      } catch (_) {}
    }
    // Isar cache + remote streak/level update (XP in Supabase is handled by RPC above).
    await repo.updateXpAndStreak(
      userId:        userId,
      totalXp:       newTotalXp,
      currentStreak: newStreak,
      longestStreak: newLongest,
      climateLevel:  newLevel,
    );

    // 4. Check and award badges
    if (!isDemo) {
      final counts = await repo.getCountsForUser(userId);
      final earned = GamificationService.badgesEarned(
        newStreak:   newStreak,
        mealType:    state.derivedMealType,
        transportTo: state.transportTo!,
        wasteLevel:  state.derivedWasteLevel,
        counts:      counts,
      );
      await repo.awardBadges(userId: userId, badgeCodes: earned);
    }

    // 5. Invalidate dashboard + profile providers so UI refreshes immediately
    ref.invalidate(currentUserProfileProvider);
    ref.invalidate(weekLogsProvider);
    ref.invalidate(todayLogProvider);
    ref.invalidate(studentBadgesProvider);
  }

  static String _genId() {
    final r  = Random.secure();
    final ms = DateTime.now().millisecondsSinceEpoch.toRadixString(16);
    final rnd = r.nextInt(0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return '$ms-$rnd';
  }
}

final checkInProvider = NotifierProvider<CheckInNotifier, CheckInState>(
  CheckInNotifier.new,
);
