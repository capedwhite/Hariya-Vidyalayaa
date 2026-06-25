// Pure Dart weekly carbon footprint calculator.
// Implements the full calculation schema (Weekly_Carbon_Calculation_Schema.md).
// No Flutter dependencies — safe for unit testing.

// ─── Input model ─────────────────────────────────────────────────────────────

class WeeklyCheckInInput {
  // Section 1: Laundry
  final String q1LaundryTimes;  // '0' | '1' | '2-3' | '4+'
  final String q2LaundryMethod; // 'machine' | 'hand'

  // Section 2: Shopping & Consumption
  final String q3Clothing;    // 'no' | '1' | '2-3' | '4+'
  final String q4Stationery;  // 'no' | '<100' | '100-500' | '500-1000' | '>1000'
  final String q5Electronics; // 'no' | '<1000' | '1000-5000' | '5000-20000' | '>20000'
  final String q6Toiletries;  // 'no' | '<100' | '100-500' | '500-1000' | '>1000'

  // Section 3: Water Heating
  final String q7HotWater;    // '0' | '1-3' | '4-6' | '7+'
  final String q8WaterMethod; // 'electric' | 'lpg' | 'solar' | 'cold'

  // Section 4: Electronics & Devices
  final String q9ScreenTime;     // '<1' | '1-2' | '3-4' | '5+'
  final String q9bDevice;        // 'smartphone' | 'tablet' | 'laptop' | 'desktop' | 'tv'
  final String q10Charging;      // 'none' | '1' | '2-3' | '4+'
  final Set<String> q11Appliances; // subset of {'ac', 'heater', 'microwave', 'none'}
  final String? q11bHours;       // '<1' | '1-2' | '3-4' | '5+' — only when ac or heater

  const WeeklyCheckInInput({
    required this.q1LaundryTimes,
    required this.q2LaundryMethod,
    required this.q3Clothing,
    required this.q4Stationery,
    required this.q5Electronics,
    required this.q6Toiletries,
    required this.q7HotWater,
    required this.q8WaterMethod,
    required this.q9ScreenTime,
    required this.q9bDevice,
    required this.q10Charging,
    required this.q11Appliances,
    this.q11bHours,
  });
}

// ─── Result model ─────────────────────────────────────────────────────────────

class WeeklyCo2Result {
  final double laundryKg;
  final double clothingKg;
  final double stationeryKg;
  final double electronicsKg;
  final double toiletriesKg;
  final double waterKg;
  final double screenKg;
  final double chargingKg;
  final double acKg;
  final double heaterKg;
  final double microwaveKg;

  const WeeklyCo2Result({
    required this.laundryKg,
    required this.clothingKg,
    required this.stationeryKg,
    required this.electronicsKg,
    required this.toiletriesKg,
    required this.waterKg,
    required this.screenKg,
    required this.chargingKg,
    required this.acKg,
    required this.heaterKg,
    required this.microwaveKg,
  });

  double get totalKg =>
      laundryKg +
      clothingKg +
      stationeryKg +
      electronicsKg +
      toiletriesKg +
      waterKg +
      screenKg +
      chargingKg +
      acKg +
      heaterKg +
      microwaveKg;

  /// Consumption category subtotal (clothing + stationery + electronics + toiletries)
  double get consumptionKg =>
      clothingKg + stationeryKg + electronicsKg + toiletriesKg;

  /// Devices category subtotal (screen + charging + AC + heater + microwave)
  double get devicesKg =>
      screenKg + chargingKg + acKg + heaterKg + microwaveKg;
}

// ─── Calculator ───────────────────────────────────────────────────────────────

class WeeklyCarbonCalculator {
  WeeklyCarbonCalculator._();

  // Nepal grid emission factor — Asian Transport Observatory
  static const double _grid = 0.23; // kg CO₂/kWh

  // ── Midpoint tables ────────────────────────────────────────────────────────

  static const _laundryTimes = {
    '0': 0.0, '1': 1.0, '2-3': 2.5, '4+': 4.0,
  };

  static const _clothingItems = {
    'no': 0.0, '1': 1.0, '2-3': 2.5, '4+': 4.0,
  };

  static const _stationeryNpr = {
    'no': 0.0, '<100': 50.0, '100-500': 300.0, '500-1000': 750.0, '>1000': 1500.0,
  };

  static const _electronicsNpr = {
    'no': 0.0, '<1000': 500.0, '1000-5000': 3000.0,
    '5000-20000': 12500.0, '>20000': 25000.0,
  };

  static const _toiletriesNpr = {
    'no': 0.0, '<100': 50.0, '100-500': 300.0, '500-1000': 750.0, '>1000': 1500.0,
  };

  static const _hotWaterUses = {
    '0': 0.0, '1-3': 2.0, '4-6': 5.0, '7+': 7.0,
  };

  static const _screenHrsDay = {
    '<1': 0.5, '1-2': 1.5, '3-4': 3.5, '5+': 5.0,
  };

  /// Wattage per device type (W)
  static const _deviceWatts = {
    'smartphone': 5.0,
    'tablet':     15.0,
    'laptop':     50.0,
    'desktop':    150.0,
    'tv':         100.0,
  };

  static const _chargingDevices = {
    'none': 0.0, '1': 1.0, '2-3': 2.5, '4+': 4.0,
  };

  static const _applianceHrsDay = {
    '<1': 0.5, '1-2': 1.5, '3-4': 3.5, '5+': 5.0,
  };

  // ── Main entry point ───────────────────────────────────────────────────────

  static WeeklyCo2Result calculate(WeeklyCheckInInput i) {
    // 1. Laundry
    // cycles × 0.8 kWh/cycle × grid factor
    final lCycles = _laundryTimes[i.q1LaundryTimes] ?? 0.0;
    final laundryKg = i.q2LaundryMethod == 'machine'
        ? lCycles * 0.8 * _grid
        : 0.0;

    // 2. Clothing — 10 kg CO₂e per garment (WRAP UK)
    final clothingKg = (_clothingItems[i.q3Clothing] ?? 0.0) * 10.0;

    // 3. Stationery — 1.73 kg CO₂e per 1,000 NPR (Climatiq)
    final stationeryKg = (_stationeryNpr[i.q4Stationery] ?? 0.0) * (1.73 / 1000);

    // 4. Electronics spend — 1,725.6 kg CO₂e per 1,000,000 NPR (Climatiq)
    final electronicsKg =
        (_electronicsNpr[i.q5Electronics] ?? 0.0) * (1725.6 / 1000000);

    // 5. Toiletries — 2,439.5 kg CO₂e per 1,000,000 NPR (Climatiq)
    final toiletriesKg =
        (_toiletriesNpr[i.q6Toiletries] ?? 0.0) * (2439.5 / 1000000);

    // 6. Water heating
    final wUses = _hotWaterUses[i.q7HotWater] ?? 0.0;
    final waterKg = switch (i.q8WaterMethod) {
      // Electric geyser: 0.7 kWh/use × grid factor
      'electric' => wUses * 0.7 * _grid,
      // LPG: 0.1 kg LPG/use × 1.51 kg CO₂/kg LPG (IPCC)
      'lpg'      => wUses * 0.1 * 1.51,
      // Solar or cold water: zero emissions
      _          => 0.0,
    };

    // 7. Screen time: (wattage / 1000) × hrs/day × 7 days × grid factor
    final watt = _deviceWatts[i.q9bDevice] ?? 5.0;
    final hrsDay = _screenHrsDay[i.q9ScreenTime] ?? 0.0;
    final screenKg = (watt / 1000) * hrsDay * 7 * _grid;

    // 8. Overnight charging: devices × 0.015 kWh/night × 7 nights × grid factor
    final devices = _chargingDevices[i.q10Charging] ?? 0.0;
    final chargingKg = devices * 0.015 * 7 * _grid;

    // 9. Appliances
    final appHrs = i.q11bHours != null
        ? (_applianceHrsDay[i.q11bHours!] ?? 0.0)
        : 0.0;

    // AC: 1.2 kWh/hr × 7 days × grid factor
    final acKg = i.q11Appliances.contains('ac')
        ? appHrs * 1.2 * 7 * _grid
        : 0.0;

    // Electric heater: 1.5 kWh/hr × 7 days × grid factor
    final heaterKg = i.q11Appliances.contains('heater')
        ? appHrs * 1.5 * 7 * _grid
        : 0.0;

    // Microwave/electric oven: flat 7 uses × 0.2 kWh × grid factor
    final microwaveKg = i.q11Appliances.contains('microwave')
        ? 7 * 0.2 * _grid
        : 0.0;

    return WeeklyCo2Result(
      laundryKg:     laundryKg,
      clothingKg:    clothingKg,
      stationeryKg:  stationeryKg,
      electronicsKg: electronicsKg,
      toiletriesKg:  toiletriesKg,
      waterKg:       waterKg,
      screenKg:      screenKg,
      chargingKg:    chargingKg,
      acKg:          acKg,
      heaterKg:      heaterKg,
      microwaveKg:   microwaveKg,
    );
  }
}
