import 'package:isar/isar.dart';

part 'isar_daily_log.g.dart';

@collection
class IsarDailyLog {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true)
  String id = '';

  @Index()
  String userId = '';

  @Index()
  String classId = '';

  // ISO date string: '2025-06-18'
  @Index()
  String date = '';

  String transportMode = '';
  String transportHome = '';
  double distanceKm = 0;
  String mealType = '';
  String wasteAction = '';

  // CO₂ breakdown
  double co2Kg = 0;
  double transportCo2Kg = 0;
  double foodCo2Kg = 0;
  double wasteCo2Kg = 0;

  int xpEarned = 0;
  bool isSynced = false;
  DateTime createdAt = DateTime.now();
}
