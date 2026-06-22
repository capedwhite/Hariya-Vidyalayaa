/// Pure Dart CO₂ calculator — no Flutter dependencies.
/// All emission factors are kg CO₂e per unit.
class CarbonCalculator {
  CarbonCalculator._();

  // ─── Transport emission factors (kg CO₂e per km per person) ───────────────
  static const Map<String, double> _transportFactor = {
    'walking':   0.000,
    'cycling':   0.000,
    'microbus':  0.040,  // electric Safa Tempo
    'bus':       0.060,  // school bus / public bus
    'motorbike': 0.110,
    'private_vehicle': 0.210,
  };

  // ─── Meal emission factors (kg CO₂e per meal) ────────────────────────────
  static const Map<String, double> _mealFactor = {
    'vegan':        0.50,
    'vegetarian':   1.00,
    'meat':         2.50,
  };

  // ─── Waste emission factors (kg CO₂e per day) ────────────────────────────
  static const Map<String, double> _wasteFactor = {
    'low':    0.10,
    'medium': 0.40,
    'high':   0.80,
  };

  // ─── Nepal urban baseline (kg CO₂e per student per day) ─────────────────
  static const double baseline = 2.5;

  /// Calculate transport CO₂ for one leg of commute.
  static double transportCo2({
    required String transportType,
    required double distanceKm,
  }) {
    final factor = _transportFactor[transportType] ?? _transportFactor['bus']!;
    return factor * distanceKm;
  }

  /// Calculate daily food CO₂.
  static double mealCo2(String mealType) =>
      _mealFactor[mealType] ?? _mealFactor['vegetarian']!;

  /// Calculate daily waste CO₂.
  static double wasteCo2(String wasteLevel) =>
      _wasteFactor[wasteLevel] ?? _wasteFactor['medium']!;

  /// Full daily CO₂ calculation.
  /// [transportTo] / [transportHome] are transport type strings.
  /// [distanceKm] is one-way commute distance.
  static DailyCo2Result calculate({
    required String transportTo,
    required String transportHome,
    required double distanceKm,
    required String mealType,
    required String wasteLevel,
  }) {
    final toKg   = transportCo2(transportType: transportTo,   distanceKm: distanceKm);
    final homeKg = transportCo2(transportType: transportHome, distanceKm: distanceKm);
    final transportKg = toKg + homeKg;
    final foodKg  = mealCo2(mealType);
    final wasteKg = wasteCo2(wasteLevel);
    final totalKg = transportKg + foodKg + wasteKg;
    final savedKg = (baseline - totalKg).clamp(0.0, baseline);

    return DailyCo2Result(
      transportKg: double.parse(transportKg.toStringAsFixed(3)),
      foodKg:      double.parse(foodKg.toStringAsFixed(3)),
      wasteKg:     double.parse(wasteKg.toStringAsFixed(3)),
      totalKg:     double.parse(totalKg.toStringAsFixed(3)),
      savedVsBaselineKg: double.parse(savedKg.toStringAsFixed(3)),
    );
  }

  /// Whether this transport type earns a green XP bonus.
  static bool isGreenTransport(String type) =>
      type == 'walking' || type == 'cycling';
}

/// Conversion constants used by the AI Analysis screen.
abstract class ImpactConstants {
  static const double kgCo2PerPhoneCharge = 0.005;  // 1 full phone charge ≈ 5 g CO₂e
  static const double kgCo2PerLedBulbHour = 0.008;  // 10W LED for 1 h (grid average)
  static const double kgCo2PerTreeWeek    = 0.192;  // tree absorbs ~10 kg CO₂/yr = 0.19/wk
  static const double kgCo2PerCarKm       = 0.210;  // petrol car per km
  static const double kwhSavedPerGreenKm  = 0.60;   // kWh saved per km of green transport vs car
}

class DailyCo2Result {
  final double transportKg;
  final double foodKg;
  final double wasteKg;
  final double totalKg;
  final double savedVsBaselineKg;

  const DailyCo2Result({
    required this.transportKg,
    required this.foodKg,
    required this.wasteKg,
    required this.totalKg,
    required this.savedVsBaselineKg,
  });

  @override
  String toString() =>
      'DailyCo2Result(total: ${totalKg}kg, saved: ${savedVsBaselineKg}kg)';
}
