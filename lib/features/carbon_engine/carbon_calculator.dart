/// Pure Dart CO₂ calculator — no Flutter dependencies.
/// All emission factors sourced from hariya_vidyalaya_nepal_context_emission_factors.xlsx
/// and Emission_factors.xlsx.
class CarbonCalculator {
  CarbonCalculator._();

  // ─── Nepal grid emission factor ───────────────────────────────────────────
  // Source: Nepal Electricity Authority / IPCC hydropower lifecycle range
  static const double _nepalGridKgPerKwh = 0.0134;

  // ─── Transport emission factors ───────────────────────────────────────────
  // Source: IPCC/OWID, DEFRA
  static const double _factorSafaTempo = 0.002; // per passenger-km (Nepal Grid EF / DEFRA)
  static const double _factorSchoolBus = 0.068; // per passenger-km (DEFRA / IPCC)
  static const double _factorMotorbike = 0.080; // per km — ×2 applied (round-trip)
  static const double _factorCar       = 0.171; // per km — ×2 applied (round-trip)

  // ─── Food base emission factors ──────────────────────────────────────────
  // Source: OWID Food / Nepal Meal Proxy
  static const double _mealHomeCook = 0.700; // kg CO₂e/meal
  static const double _mealCanteen  = 0.900;
  static const double _mealPackaged = 1.200;
  static const double _mealSkipped  = 0.000;

  // ─── Animal product increments (kg CO₂e per serving) ────────────────────
  // Source: OWID Food
  static const double _animalMeat  = 1.500;
  static const double _animalEgg   = 0.300;
  static const double _animalDairy = 0.400;

  // ─── Plate waste factor ──────────────────────────────────────────────────
  // E_plate_waste = waste_fraction × 0.700
  // Source: WRAP / OWID Food
  static const double _plateWasteFactor = 0.700;

  // ─── Bottle emission ─────────────────────────────────────────────────────
  // 25g PET × 3.2 kg CO₂e/kg. Source: EPA WARM
  static const double _bottleNoReusable = 0.080;

  // ─── Waste plastic item weights and factors ──────────────────────────────
  // Source: EPA WARM
  static const double _plasticSnackPacketKg  = 0.010; // 10g flexible plastic
  static const double _plasticSnackFactor    = 3.000; // kg CO₂e/kg
  static const double _plasticBottleWeightKg = 0.025; // 25g PET bottle
  static const double _plasticBottleFactor   = 3.200; // kg CO₂e/kg

  // ─── Waste paper weights and factors ────────────────────────────────────
  // Source: EPA WARM
  static const double _paperTissuesWeightKg = 0.025; // 25g paper
  static const double _paperFactor          = 0.800; // kg CO₂e/kg

  // ─── Waste quantity weights (Q8) ────────────────────────────────────────
  // Source: hariya_vidyalaya Key Assumptions
  static const double _wasteWeightNone    = 0.000; // kg
  static const double _wasteWeightLittle  = 0.050;
  static const double _wasteWeightALot    = 0.200;

  // ─── Disposal modifier constants ────────────────────────────────────────
  // Source: Emission_factors.xlsx — IPCC 2006 Vol.5 Ch.2; EPA WARM
  static const double _landfillFactor      = 0.827; // kg CO₂e/kg waste
  static const double _sortingCredit       = 0.050; // kg CO₂e reduction (credit)
  static const double _litteringPenalty    = 0.100; // kg CO₂e penalty

  // ─── Energy device emission rates (kg CO₂e/hr) ──────────────────────────
  // 2 × 12W LED lights @ 0.0134 kg CO₂e/kWh  = 0.024 kWh/hr × 0.0134
  // 2 × 75W fans       @ 0.0134 kg CO₂e/kWh  = 0.150 kWh/hr × 0.0134
  // 1 × 250W projector @ 0.0134 kg CO₂e/kWh  = 0.250 kWh/hr × 0.0134
  // Source: hariya_vidyalaya Key Assumptions sheet
  static const double _lightsKgPerHr    = 0.024 * _nepalGridKgPerKwh; // 0.000322
  static const double _fansKgPerHr      = 0.150 * _nepalGridKgPerKwh; // 0.002010
  static const double _projectorKgPerHr = 0.250 * _nepalGridKgPerKwh; // 0.003350

  // ─── Period-to-hours conversion ──────────────────────────────────────────
  static const double _hoursPerPeriod = 0.75; // 45 min each
  // "Not sure" defaults: lights/fans use 4-period default; projector uses 1-period
  static const double _notSureLightsFansHours = 3.00; // 4 periods
  static const double _notSureProjectorHours  = 0.75; // 1 period

  // ─── Nepal urban per-student daily baseline ──────────────────────────────
  static const double baseline = 2.5; // kg CO₂e

  // ─────────────────────────────────────────────────────────────────────────
  // TRANSPORT
  // ─────────────────────────────────────────────────────────────────────────

  /// CO₂ for one commute leg.
  /// Motorbike and Car apply 2× because a parent makes a dedicated round trip.
  static double transportCo2({
    required String transportType,
    required double distanceKm,
  }) {
    switch (transportType) {
      case 'walking':  return 0.0;
      case 'cycling':  return 0.0;
      case 'microbus': return distanceKm * _factorSafaTempo;
      case 'bus':      return distanceKm * _factorSchoolBus;
      case 'motorbike':
        return distanceKm * 2 * _factorMotorbike;
      case 'private_vehicle':
        return distanceKm * 2 * _factorCar;
      default:
        return distanceKm * _factorSchoolBus; // safe fallback
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // FOOD
  // ─────────────────────────────────────────────────────────────────────────

  static double _mealBase(String lunchType) {
    switch (lunchType) {
      case 'home_cooked': return _mealHomeCook;
      case 'canteen':     return _mealCanteen;
      case 'packaged':    return _mealPackaged;
      case 'skipped':     return _mealSkipped;
      default:            return _mealHomeCook;
    }
  }

  static double _animalIncrement(Set<String> mealIncludes) {
    if (mealIncludes.isEmpty) return 0.0;
    double total = 0.0;
    if (mealIncludes.contains('chicken_meat')) total += _animalMeat;
    if (mealIncludes.contains('egg'))          total += _animalEgg;
    if (mealIncludes.contains('dairy'))        total += _animalDairy;
    return total;
  }

  static double _plateWaste(String? foodWaste) {
    switch (foodWaste) {
      case 'finished_all': return 0.00 * _plateWasteFactor;
      case 'small_bit':    return 0.10 * _plateWasteFactor;
      case 'quite_a_bit':  return 0.30 * _plateWasteFactor;
      case 'a_lot':        return 0.50 * _plateWasteFactor;
      default:             return 0.0;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // WASTE
  // ─────────────────────────────────────────────────────────────────────────

  static double _plasticCo2(Set<String> plasticItems) {
    double total = 0.0;
    if (plasticItems.contains('snack_packet')) {
      total += _plasticSnackPacketKg * _plasticSnackFactor;
    }
    if (plasticItems.contains('plastic_bottle')) {
      total += _plasticBottleWeightKg * _plasticBottleFactor;
    }
    return total;
  }

  static double _paperCo2(Set<String> paperItems) {
    if (paperItems.contains('tissues_paper_sheets')) {
      return _paperTissuesWeightKg * _paperFactor;
    }
    return 0.0;
  }

  static double _disposalCo2(String? wasteLevel, String? wasteDisposal) {
    double weight;
    switch (wasteLevel) {
      case 'none':     weight = _wasteWeightNone;
      case 'a_little': weight = _wasteWeightLittle;
      case 'a_lot':    weight = _wasteWeightALot;
      default:         weight = _wasteWeightLittle;
    }

    switch (wasteDisposal) {
      case 'sorted_bin':
        return (weight * _landfillFactor - _sortingCredit).clamp(0.0, double.infinity);
      case 'mixed_bin':
        return weight * _landfillFactor;
      case 'left_around':
        return weight * _landfillFactor + _litteringPenalty;
      default:
        return weight * _landfillFactor;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ENERGY
  // ─────────────────────────────────────────────────────────────────────────

  static double _periodsToHours(String? periodValue, {bool isProjector = false}) {
    if (periodValue == null || periodValue == 'not_left_on') return 0.0;
    if (periodValue == 'not_sure') {
      return isProjector ? _notSureProjectorHours : _notSureLightsFansHours;
    }
    final n = int.tryParse(periodValue);
    if (n == null) return 0.0;
    return n * _hoursPerPeriod;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // MAIN CALCULATION
  // ─────────────────────────────────────────────────────────────────────────

  static DailyCo2Result calculate({
    // Transport
    required String transportTo,
    required String transportHome,
    required double distanceKm,
    // Food
    String lunchType = 'home_cooked',
    Set<String> mealIncludes = const {},
    String? foodWaste,
    bool? usedReusableBottle,
    // Waste
    Set<String> plasticItems = const {},
    Set<String> paperItems = const {},
    String? plasticWasteLevel,
    String? wasteDisposal,
    // Energy — period values: '1'-'8' | 'not_sure' | 'not_left_on'
    String? lightsPeriods,
    String? fansPeriods,
    String? projectorPeriods,
    int classSize = 30,
  }) {
    // ── Transport ──────────────────────────────────────────────────────────
    final toKg   = transportCo2(transportType: transportTo,   distanceKm: distanceKm);
    final homeKg = transportCo2(transportType: transportHome, distanceKm: distanceKm);
    final transportKg = toKg + homeKg;

    // ── Food ───────────────────────────────────────────────────────────────
    final skipped = lunchType == 'skipped';
    final foodMealBaseKg  = _mealBase(lunchType);
    final foodAnimalKg    = skipped ? 0.0 : _animalIncrement(mealIncludes);
    final foodPlateWasteKg = skipped ? 0.0 : _plateWaste(foodWaste);
    final foodBottleKg    = (usedReusableBottle == true) ? 0.0 : _bottleNoReusable;
    final foodKg          = foodMealBaseKg + foodAnimalKg + foodPlateWasteKg + foodBottleKg;

    // ── Waste ──────────────────────────────────────────────────────────────
    final wastePlasticKg  = _plasticCo2(plasticItems);
    final wastePaperKg    = _paperCo2(paperItems);
    final wasteDisposalKg = _disposalCo2(plasticWasteLevel, wasteDisposal);
    final wasteKg         = wastePlasticKg + wastePaperKg + wasteDisposalKg;

    // ── Energy ─────────────────────────────────────────────────────────────
    final n = classSize > 0 ? classSize : 30;
    final hoursLights = _periodsToHours(lightsPeriods);
    final hoursFans   = _periodsToHours(fansPeriods);
    final hoursProj   = _periodsToHours(projectorPeriods, isProjector: true);

    final energyLightsKg = (_lightsKgPerHr    * hoursLights) / n;
    final energyFansKg   = (_fansKgPerHr      * hoursFans)   / n;
    final energyProjKg   = (_projectorKgPerHr * hoursProj)   / n;
    final energyKg       = energyLightsKg + energyFansKg + energyProjKg;

    // ── Total ──────────────────────────────────────────────────────────────
    final totalKg  = transportKg + foodKg + wasteKg + energyKg;
    final savedKg  = (baseline - totalKg).clamp(0.0, baseline);

    return DailyCo2Result(
      transportKg:      _round(transportKg),
      foodKg:           _round(foodKg),
      wasteKg:          _round(wasteKg),
      energyKg:         _round(energyKg),
      totalKg:          _round(totalKg),
      savedVsBaselineKg: _round(savedKg),
      // food breakdown
      foodMealBaseKg:   _round(foodMealBaseKg),
      foodAnimalKg:     _round(foodAnimalKg),
      foodPlateWasteKg: _round(foodPlateWasteKg),
      foodBottleKg:     _round(foodBottleKg),
      // waste breakdown
      wastePlasticKg:   _round(wastePlasticKg),
      wastePaperKg:     _round(wastePaperKg),
      wasteDisposalKg:  _round(wasteDisposalKg),
      // energy breakdown
      energyLightsKg:   _round(energyLightsKg),
      energyFansKg:     _round(energyFansKg),
      energyProjKg:     _round(energyProjKg),
    );
  }

  static double _round(double v) => double.parse(v.toStringAsFixed(6));

  static bool isGreenTransport(String type) =>
      type == 'walking' || type == 'cycling';
}

/// Conversion constants used by the AI Analysis screen.
abstract class ImpactConstants {
  static const double kgCo2PerPhoneCharge = 0.005;
  static const double kgCo2PerLedBulbHour = 0.008;
  static const double kgCo2PerTreeWeek    = 0.192;
  static const double kgCo2PerCarKm       = 0.171;
  static const double kwhSavedPerGreenKm  = 0.60;
}

class DailyCo2Result {
  final double transportKg;
  final double foodKg;
  final double wasteKg;
  final double energyKg;
  final double totalKg;
  final double savedVsBaselineKg;

  // Food breakdown
  final double foodMealBaseKg;
  final double foodAnimalKg;
  final double foodPlateWasteKg;
  final double foodBottleKg;

  // Waste breakdown
  final double wastePlasticKg;
  final double wastePaperKg;
  final double wasteDisposalKg;

  // Energy breakdown
  final double energyLightsKg;
  final double energyFansKg;
  final double energyProjKg;

  const DailyCo2Result({
    required this.transportKg,
    required this.foodKg,
    required this.wasteKg,
    required this.energyKg,
    required this.totalKg,
    required this.savedVsBaselineKg,
    this.foodMealBaseKg   = 0.0,
    this.foodAnimalKg     = 0.0,
    this.foodPlateWasteKg = 0.0,
    this.foodBottleKg     = 0.0,
    this.wastePlasticKg   = 0.0,
    this.wastePaperKg     = 0.0,
    this.wasteDisposalKg  = 0.0,
    this.energyLightsKg   = 0.0,
    this.energyFansKg     = 0.0,
    this.energyProjKg     = 0.0,
  });

  @override
  String toString() =>
      'DailyCo2Result(total: ${totalKg}kg, transport: ${transportKg}kg, '
      'food: ${foodKg}kg, waste: ${wasteKg}kg, energy: ${energyKg}kg, '
      'saved: ${savedVsBaselineKg}kg)';
}
