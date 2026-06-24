import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/connectivity_service.dart';
import '../../../core/isar_client.dart';
import '../../../shared/data/user_profile_local_datasource.dart';
import '../../../shared/isar_collections/isar_badge.dart';
import '../../../shared/isar_collections/isar_daily_log.dart';
import '../../../shared/isar_collections/isar_xp_event.dart';
import '../../../shared/providers/demo_provider.dart';
import 'daily_log_local_datasource.dart';
import 'daily_log_remote_datasource.dart';

class DailyLogRepository {
  final DailyLogLocalDatasource _local;
  final DailyLogRemoteDatasource _remote;
  final bool _isDemo;

  DailyLogRepository({
    required this._local,
    required this._remote,
    required this._isDemo,
  });

  Future<IsarDailyLog> saveCheckIn({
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
    final log = await _local.saveLog(
      userId:         userId,
      classId:        classId,
      transportMode:  transportMode,
      transportHome:  transportHome,
      distanceKm:     distanceKm,
      mealType:       mealType,
      wasteLevel:     wasteLevel,
      co2Kg:          co2Kg,
      transportCo2Kg: transportCo2Kg,
      foodCo2Kg:      foodCo2Kg,
      wasteCo2Kg:     wasteCo2Kg,
      xpEarned:       xpEarned,
    );

    if (!_isDemo && await ConnectivityService.isOnline()) {
      try {
        await _remote.upsertLog(log);
        await _local.markSynced(log.isarId);
        // Refresh class participation counts so teacher dashboard + realtime fires
        if (classId.isNotEmpty) {
          await _remote.refreshClassProgress(
            classId:      classId,
            progressDate: log.date,
          );
        }
      } catch (_) {
        // Pending action already queued — will sync later
      }
    }

    return log;
  }

  Future<void> saveXpEvent({
    required String id,
    required String userId,
    required String source,
    required int xp,
    String? referenceId,
  }) async {
    final db    = IsarClient.instance;
    final event = IsarXpEvent()
      ..id         = id
      ..userId     = userId
      ..source     = source
      ..xpAmount   = xp
      ..occurredAt = DateTime.now()
      ..isSynced   = false;

    await db.writeTxn(() => db.isarXpEvents.put(event));

    if (!_isDemo && await ConnectivityService.isOnline()) {
      try {
        await _remote.upsertXpEvent(
          id: id, userId: userId, source: source, xp: xp, referenceId: referenceId,
        );
        await db.writeTxn(() async {
          event.isSynced = true;
          await db.isarXpEvents.put(event);
        });
      } catch (_) {}
    }
  }

  /// Updates XP in Isar (for local display) and updates streak + level in Supabase.
  /// XP in Supabase is handled atomically by the caller via increment_user_xp RPC.
  Future<void> updateXpAndStreak({
    required String userId,
    required int totalXp,
    required int currentStreak,
    required int longestStreak,
    required String climateLevel,
  }) async {
    // Isar — update full local cache for offline display
    final profileLocal = UserProfileLocalDatasource();
    await profileLocal.updateXpAndStreak(
      userId:        userId,
      totalXp:       totalXp,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
    );

    // Supabase — only streak + level (XP is written atomically by RPC in provider)
    if (!_isDemo && await ConnectivityService.isOnline()) {
      try {
        await _remote.updateStreakAndLevel(
          userId:        userId,
          currentStreak: currentStreak,
          longestStreak: longestStreak,
          climateLevel:  climateLevel,
        );
      } catch (_) {}
    }
  }

  /// Awards badges: saves to Isar and syncs to Supabase if online.
  Future<void> awardBadges({
    required String userId,
    required List<String> badgeCodes,
  }) async {
    if (badgeCodes.isEmpty) return;

    final db = IsarClient.instance;

    for (final code in badgeCodes) {
      final badgeIsarId = '${userId}_$code';

      // Skip if already awarded
      final existing = await db.isarBadges
          .filter()
          .idEqualTo(badgeIsarId)
          .findFirst();
      if (existing != null) continue;

      final badge = IsarBadge()
        ..id        = badgeIsarId
        ..userId    = userId
        ..badgeCode = code
        ..earnedAt  = DateTime.now()
        ..isSynced  = false;

      await db.writeTxn(() => db.isarBadges.put(badge));

      if (!_isDemo && await ConnectivityService.isOnline()) {
        try {
          await _remote.awardBadge(userId: userId, badgeCode: code);
          await db.writeTxn(() async {
            badge.isSynced = true;
            await db.isarBadges.put(badge);
          });
        } catch (_) {
          // Will be retried by sync service
        }
      }
    }
  }

  Future<Map<String, int>> getCountsForUser(String userId) =>
      _local.getCountsForUser(userId);

  Future<IsarDailyLog?> getTodayLog(String userId) =>
      _local.getTodayLog(userId);

  Future<IsarDailyLog?> getYesterdayLog(String userId) =>
      _local.getYesterdayLog(userId);

  Future<List<IsarDailyLog>> getLogsForWeek(String userId) =>
      _local.getLogsForDays(userId, 7);
}

final dailyLogRepositoryProvider = Provider<DailyLogRepository>((ref) {
  final isDemo = ref.watch(demoModeProvider);
  return DailyLogRepository(
    local:  DailyLogLocalDatasource(),
    remote: DailyLogRemoteDatasource(Supabase.instance.client),
    isDemo: isDemo,
  );
});
