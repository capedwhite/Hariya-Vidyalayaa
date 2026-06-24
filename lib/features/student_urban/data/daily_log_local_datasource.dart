import 'dart:math';

import 'package:isar/isar.dart';

import '../../../core/isar_client.dart';
import '../../../shared/isar_collections/isar_daily_log.dart';
import '../../../shared/isar_collections/isar_pending_action.dart';

class DailyLogLocalDatasource {
  Isar get _db => IsarClient.instance;

  Future<IsarDailyLog> saveLog({
    required String userId,
    required String classId,
    required String transportMode,
    required String transportHome,
    required double distanceKm,
    required String mealType,
    required String wasteLevel,
    required double co2Kg,
    required double transportCo2Kg,
    required double foodCo2Kg,
    required double wasteCo2Kg,
    required int xpEarned,
  }) async {
    final today = _todayStr();

    final existing = await _db.isarDailyLogs
        .filter()
        .userIdEqualTo(userId)
        .dateEqualTo(today)
        .findFirst();

    final log = existing ?? IsarDailyLog();
    log.id             = existing?.id ?? _uuid();
    log.userId         = userId;
    log.classId        = classId;
    log.date           = today;
    log.transportMode  = transportMode;
    log.transportHome  = transportHome;
    log.distanceKm     = distanceKm;
    log.mealType       = mealType;
    log.wasteAction    = wasteLevel;
    log.co2Kg          = co2Kg;
    log.transportCo2Kg = transportCo2Kg;
    log.foodCo2Kg      = foodCo2Kg;
    log.wasteCo2Kg     = wasteCo2Kg;
    log.xpEarned       = xpEarned;
    log.isSynced       = false;
    log.createdAt      = DateTime.now();

    await _db.writeTxn(() => _db.isarDailyLogs.put(log));
    await _queueSync(log);
    return log;
  }

  Future<IsarDailyLog?> getTodayLog(String userId) async {
    return _db.isarDailyLogs
        .filter()
        .userIdEqualTo(userId)
        .dateEqualTo(_todayStr())
        .findFirst();
  }

  Future<IsarDailyLog?> getYesterdayLog(String userId) async {
    final yesterday = _dateStr(DateTime.now().subtract(const Duration(days: 1)));
    return _db.isarDailyLogs
        .filter()
        .userIdEqualTo(userId)
        .dateEqualTo(yesterday)
        .findFirst();
  }

  Future<List<IsarDailyLog>> getLogsForDays(String userId, int days) async {
    final cutoff    = DateTime.now().subtract(Duration(days: days));
    final cutoffStr = _dateStr(cutoff);
    return _db.isarDailyLogs
        .filter()
        .userIdEqualTo(userId)
        .dateGreaterThan(cutoffStr)
        .sortByDateDesc()
        .findAll();
  }

  Future<List<IsarDailyLog>> getUnsynced() async {
    return _db.isarDailyLogs
        .filter()
        .isSyncedEqualTo(false)
        .findAll();
  }

  Future<void> markSynced(int isarId) async {
    await _db.writeTxn(() async {
      final log = await _db.isarDailyLogs.get(isarId);
      if (log != null) {
        log.isSynced = true;
        await _db.isarDailyLogs.put(log);
      }
    });
  }

  /// Returns lifetime counts used by badge-award logic.
  Future<Map<String, int>> getCountsForUser(String userId) async {
    final logs = await _db.isarDailyLogs
        .filter()
        .userIdEqualTo(userId)
        .findAll();
    return {
      'total_logs':      logs.length,
      'vegan_count':     logs.where((l) => l.mealType == 'vegan').length,
      'walk_count':      logs.where((l) => l.transportMode == 'walking').length,
      'cycle_count':     logs.where((l) => l.transportMode == 'cycling').length,
      'low_waste_count': logs.where((l) => l.wasteAction == 'low').length,
    };
  }

  Future<void> _queueSync(IsarDailyLog log) async {
    final action = IsarPendingAction()
      ..tableName = 'daily_logs'
      ..action    = 'upsert'
      ..payload   = '{'
          '"id":"${log.id}",'
          '"user_id":"${log.userId}",'
          '"class_id":"${log.classId}",'
          '"log_date":"${log.date}",'
          '"flow_type":"urban",'
          '"transport_type":"${log.transportMode}",'
          '"transport_home":"${log.transportHome}",'
          '"commute_distance_km":${log.distanceKm},'
          '"meal_type":"${log.mealType}",'
          '"waste_level":"${log.wasteAction}",'
          '"total_co2_kg":${log.co2Kg},'
          '"transport_co2_kg":${log.transportCo2Kg},'
          '"food_co2_kg":${log.foodCo2Kg},'
          '"waste_co2_kg":${log.wasteCo2Kg}'
          '}'
      ..createdAt = DateTime.now();

    await _db.writeTxn(() => _db.isarPendingActions.put(action));
  }

  String _todayStr() => _dateStr(DateTime.now());
  String _dateStr(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static String _uuid() {
    final r   = Random.secure();
    final ms  = DateTime.now().millisecondsSinceEpoch.toRadixString(16);
    final rnd = r.nextInt(0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return '$ms-$rnd';
  }
}
