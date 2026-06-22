/// Pure Dart XP and level logic.
class GamificationService {
  GamificationService._();

  // ─── Level thresholds ─────────────────────────────────────────────────────
  // Designed for ~45-55 XP average per daily check-in.
  // 5 school days/week: ~250 XP/week without streak bonuses.
  // New Warrior → Eco Explorer:    ~3-4 days
  // Eco Explorer → Green Guardian: ~2-3 weeks
  // Green Guardian → Champion:     ~5-7 weeks
  // Champion → Legend:             ~3-4 months
  static const _thresholds = [
    (0,    'New Warrior'),
    (150,  'Eco Explorer'),
    (500,  'Green Guardian'),
    (1000, 'Climate Champion'),
    (2000, 'Legend'),
  ];

  static String levelForXp(int totalXp) {
    String level = _thresholds.first.$2;
    for (final t in _thresholds) {
      if (totalXp >= t.$1) level = t.$2;
    }
    return level;
  }

  static int nextLevelXp(int totalXp) {
    for (var i = 0; i < _thresholds.length - 1; i++) {
      if (totalXp < _thresholds[i + 1].$1) return _thresholds[i + 1].$1;
    }
    return _thresholds.last.$1;
  }

  static double levelProgress(int totalXp) {
    for (var i = 0; i < _thresholds.length - 1; i++) {
      final lo = _thresholds[i].$1;
      final hi = _thresholds[i + 1].$1;
      if (totalXp >= lo && totalXp < hi) return (totalXp - lo) / (hi - lo);
    }
    return 1.0;
  }

  // ─── XP per action ────────────────────────────────────────────────────────
  // Base completion reward
  static const int xpBase = 25;

  // Travel — to school (bigger reward because it's the main commute)
  static const int xpWalkTo     = 12;
  static const int xpCycleTo    = 10;
  static const int xpBusTo      = 4;   // microbus or bus
  // Travel — home
  static const int xpWalkHome   = 8;
  static const int xpCycleHome  = 6;
  static const int xpBusHome    = 3;

  // Food
  static const int xpVeganIncludes = 12;  // just_veg selected
  static const int xpVegIncludes   = 6;   // egg or dairy (no meat)
  static const int xpHomeCook      = 6;   // home-cooked lunch
  static const int xpCanteen       = 3;   // canteen meal
  static const int xpNoFoodWaste   = 8;   // finished all
  static const int xpLowFoodWaste  = 4;   // small bit
  static const int xpReusableBottle = 5;

  // Waste & Resources
  static const int xpNoPlastic      = 8;  // no plastic items used
  static const int xpRefilledBottle = 4;
  static const int xpNoWaste        = 8;  // plastic waste level = none
  static const int xpLittleWaste    = 4;  // plastic waste level = a_little
  static const int xpSortedBin      = 6;  // disposed in sorted bin

  // Energy — school appliance awareness
  static const int xpTurnedOffAppliance = 6;  // actively turned off a wasted appliance
  static const int xpNothingWasted      = 3;  // appliance was not left on

  // Streak bonuses — awarded on top of the base check-in
  static const int xpStreak3  = 15;
  static const int xpStreak7  = 30;
  static const int xpStreak14 = 50;
  static const int xpStreak30 = 100;

  // Other activities
  static const int xpVideoComplete = 20;
  static const int xpQuizCorrect   = 5;
  static const int xpQuizAllCorrect = 15;  // bonus for perfect score
  static const int xpEcoChallenge  = 40;
  static const int xpTaskVerified  = 100;

  /// Calculate XP earned for a daily check-in using granular field values.
  static CheckInXpResult calcCheckInXp({
    required int currentStreak,
    // Travel
    required String transportTo,
    String? transportHome,
    // Food
    String? lunchType,
    Set<String> mealIncludes = const {},
    String? foodWaste,
    bool? usedReusableBottle,
    // Waste
    Set<String> plasticItems = const {},
    bool? refilledBottle,
    String? plasticWasteLevel,
    String? wasteDisposal,
    // Energy — school appliances
    String? lightsLeft,
    String? lightsTurnedOff,
    String? fansLeft,
    String? fansTurnedOff,
    String? projectorLeft,
    String? projectorTurnedOff,
    String? tapLeft,
    String? tapTurnedOff,
  }) {
    int total = xpBase;
    final breakdown = <String, int>{'Check-in': xpBase};

    // ── Streak ──────────────────────────────────────────────────────────────
    final newStreak = currentStreak + 1;
    if (newStreak >= 30) {
      total += xpStreak30;
      breakdown['30-day streak!'] = xpStreak30;
    } else if (newStreak >= 14) {
      total += xpStreak14;
      breakdown['14-day streak!'] = xpStreak14;
    } else if (newStreak >= 7) {
      total += xpStreak7;
      breakdown['7-day streak!'] = xpStreak7;
    } else if (newStreak >= 3) {
      total += xpStreak3;
      breakdown['3-day streak'] = xpStreak3;
    }

    // ── Travel — to school ───────────────────────────────────────────────────
    switch (transportTo) {
      case 'walking':
        total += xpWalkTo; breakdown['Walking to school'] = xpWalkTo;
      case 'cycling':
        total += xpCycleTo; breakdown['Cycling to school'] = xpCycleTo;
      case 'bus': case 'microbus':
        total += xpBusTo; breakdown['Public transport'] = xpBusTo;
    }

    // ── Travel — home ────────────────────────────────────────────────────────
    switch (transportHome) {
      case 'walking':
        total += xpWalkHome; breakdown['Walking home'] = xpWalkHome;
      case 'cycling':
        total += xpCycleHome; breakdown['Cycling home'] = xpCycleHome;
      case 'bus': case 'microbus':
        total += xpBusHome; breakdown['Public transport home'] = xpBusHome;
    }

    // ── Food — lunch type ────────────────────────────────────────────────────
    switch (lunchType) {
      case 'home_cooked':
        total += xpHomeCook; breakdown['Home-cooked meal'] = xpHomeCook;
      case 'canteen':
        total += xpCanteen; breakdown['Canteen meal'] = xpCanteen;
    }

    // ── Food — includes ──────────────────────────────────────────────────────
    if (mealIncludes.contains('just_veg') && !mealIncludes.contains('chicken_meat')) {
      total += xpVeganIncludes; breakdown['Plant-based meal'] = xpVeganIncludes;
    } else if (!mealIncludes.contains('chicken_meat') && mealIncludes.isNotEmpty) {
      total += xpVegIncludes; breakdown['Vegetarian meal'] = xpVegIncludes;
    }

    // ── Food — waste ─────────────────────────────────────────────────────────
    switch (foodWaste) {
      case 'finished_all':
        total += xpNoFoodWaste; breakdown['No food waste'] = xpNoFoodWaste;
      case 'small_bit':
        total += xpLowFoodWaste; breakdown['Low food waste'] = xpLowFoodWaste;
    }

    // ── Food — reusable bottle ───────────────────────────────────────────────
    if (usedReusableBottle == true) {
      total += xpReusableBottle; breakdown['Reusable bottle'] = xpReusableBottle;
    }

    // ── Waste — plastic items ────────────────────────────────────────────────
    if (plasticItems.isEmpty) {
      total += xpNoPlastic; breakdown['No plastic used'] = xpNoPlastic;
    }

    // ── Waste — refilled water ───────────────────────────────────────────────
    if (refilledBottle == true) {
      total += xpRefilledBottle; breakdown['Refilled water'] = xpRefilledBottle;
    }

    // ── Waste — plastic waste level ──────────────────────────────────────────
    switch (plasticWasteLevel) {
      case 'none':
        total += xpNoWaste; breakdown['Zero waste'] = xpNoWaste;
      case 'a_little':
        total += xpLittleWaste; breakdown['Low waste'] = xpLittleWaste;
    }

    // ── Waste — disposal method ──────────────────────────────────────────────
    if (wasteDisposal == 'sorted_bin') {
      total += xpSortedBin; breakdown['Sorted recycling'] = xpSortedBin;
    }

    // ── Energy — school appliances ───────────────────────────────────────────
    // +3 XP if nothing was left on; +6 XP if student took action to turn it off
    void scoreAppliance(String label, String? left, String? turnedOff) {
      if (left == 'no') {
        total += xpNothingWasted;
        breakdown['$label not wasted'] = xpNothingWasted;
      } else if (left == 'yes' && turnedOff == 'yes_i_did') {
        total += xpTurnedOffAppliance;
        breakdown['Turned off $label'] = xpTurnedOffAppliance;
      }
    }
    scoreAppliance('lights',    lightsLeft,    lightsTurnedOff);
    scoreAppliance('fans',      fansLeft,      fansTurnedOff);
    scoreAppliance('projector', projectorLeft, projectorTurnedOff);
    scoreAppliance('tap',       tapLeft,       tapTurnedOff);

    return CheckInXpResult(total: total, breakdown: breakdown, newStreak: newStreak);
  }

  /// Backward-compat helper used by carbon_calculator only.
  static bool isGreenTransportXp(String transport) =>
      transport == 'walking' || transport == 'cycling';

  /// Badges unlocked after a check-in.
  static List<String> badgesEarned({
    required int newStreak,
    required String mealType,       // derived: 'vegan' | 'vegetarian' | 'meat'
    required String transportTo,
    required String wasteLevel,     // derived: 'low' | 'medium' | 'high'
    required Map<String, int> counts,
  }) {
    final badges = <String>[];

    // First log ever
    if ((counts['total_logs'] ?? 0) == 0) badges.add('first_log');

    // Streak milestones
    if (newStreak == 3)  badges.add('streak_3');
    if (newStreak == 7)  badges.add('streak_7');
    if (newStreak == 14) badges.add('streak_14');
    if (newStreak == 30) badges.add('streak_30');

    // Eco behaviour milestones (counts include current log)
    final veganAfter    = (counts['vegan_count']     ?? 0) + (mealType == 'vegan'    ? 1 : 0);
    final walkAfter     = (counts['walk_count']      ?? 0) + (transportTo == 'walking' ? 1 : 0);
    final cycleAfter    = (counts['cycle_count']     ?? 0) + (transportTo == 'cycling' ? 1 : 0);
    final lowWasteAfter = (counts['low_waste_count'] ?? 0) + (wasteLevel == 'low'    ? 1 : 0);

    if (veganAfter    == 3) badges.add('vegan_3');
    if (walkAfter     == 5) badges.add('walk_5');
    if (cycleAfter    == 5) badges.add('cycle_5');
    if (lowWasteAfter == 5) badges.add('low_waste_5');

    return badges;
  }
}

class CheckInXpResult {
  final int total;
  final Map<String, int> breakdown;
  final int newStreak;

  const CheckInXpResult({
    required this.total,
    required this.breakdown,
    required this.newStreak,
  });
}
