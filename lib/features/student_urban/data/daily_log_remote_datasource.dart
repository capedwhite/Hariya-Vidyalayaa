import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../shared/isar_collections/isar_daily_log.dart';

class DailyLogRemoteDatasource {
  final SupabaseClient _client;
  DailyLogRemoteDatasource(this._client);

  Future<void> upsertLog(IsarDailyLog log) async {
    // Do NOT send 'id' — the daily_logs primary key is UUID with DEFAULT
    // gen_random_uuid(). Sending a non-UUID string from local Isar causes a
    // PostgreSQL cast error that was previously silently swallowed.
    // The UNIQUE(user_id, log_date) constraint handles idempotent re-submits.
    await _client.from('daily_logs').upsert({
      'user_id':             log.userId,
      'class_id':            log.classId,
      'log_date':            log.date,
      'flow_type':           'urban',
      'transport_type':      log.transportMode,
      'commute_distance_km': log.distanceKm,
      'meal_type':           log.mealType,
      'waste_level':         log.wasteAction,
      'total_co2_kg':        log.co2Kg,
      'transport_co2_kg':    log.transportCo2Kg,
      'food_co2_kg':         log.foodCo2Kg,
      'waste_co2_kg':        log.wasteCo2Kg,
      'synced_at':           DateTime.now().toIso8601String(),
    }, onConflict: 'user_id,log_date');
  }

  Future<void> upsertXpEvent({
    required String id,
    required String userId,
    required String source,
    required int xp,
    String? referenceId,
  }) async {
    await _client.from('xp_events').upsert({
      'id':          id,
      'user_id':     userId,
      'source':      source,
      'xp_awarded':  xp,
      'reference_id': referenceId,
    }, onConflict: 'id');
  }

  Future<void> incrementXp({
    required String userId,
    required int amount,
  }) async {
    await _client.rpc('increment_user_xp', params: {
      'p_user_id': userId,
      'p_amount':  amount,
    });
  }

  Future<void> updateStreakAndLevel({
    required String userId,
    required int currentStreak,
    required int longestStreak,
    required String climateLevel,
  }) async {
    await _client.from('user_profiles').update({
      'current_streak': currentStreak,
      'longest_streak': longestStreak,
      'climate_level':  climateLevel,
      'updated_at':     DateTime.now().toIso8601String(),
    }).eq('id', userId);
  }

  /// Looks up badge UUID by code, then inserts into user_badges.
  /// No-op if the badge code doesn't exist or was already awarded.
  Future<void> awardBadge({
    required String userId,
    required String badgeCode,
  }) async {
    final badge = await _client
        .from('badges')
        .select('id, name_en, icon_asset')
        .eq('code', badgeCode)
        .maybeSingle();
    if (badge == null) return;

    await _client.from('user_badges').upsert({
      'user_id':  userId,
      'badge_id': badge['id'],
    }, onConflict: 'user_id,badge_id');
  }

  Future<Map<String, dynamic>?> fetchProfile(String userId) async {
    final data = await _client
        .from('user_profiles')
        .select()
        .eq('id', userId)
        .single();
    return data;
  }

  /// Recomputes and upserts class_progress for today after a daily_log insert.
  /// Called after upsertLog so the teacher dashboard and realtime subscriptions
  /// reflect the latest participation count immediately.
  Future<void> refreshClassProgress({
    required String classId,
    required String progressDate,
  }) async {
    // Total students in this class
    final studentRows = await _client
        .from('user_profiles')
        .select('id')
        .eq('class_id', classId)
        .eq('role', 'student');
    final totalStudents = (studentRows as List).length;

    // Today's logs for this class
    final logRows = await _client
        .from('daily_logs')
        .select('total_co2_kg')
        .eq('class_id', classId)
        .eq('log_date', progressDate);
    final checkedInCount = (logRows as List).length;
    final totalCo2 = logRows.fold<double>(
      0.0,
      (sum, r) => sum + ((r['total_co2_kg'] as num?)?.toDouble() ?? 0.0),
    );
    final avgCo2 = checkedInCount > 0 ? totalCo2 / checkedInCount : 0.0;

    // Milestone: 0 = 0%, 1 = 1-25%, 2 = 26-50%, 3 = 51-75%, 4 = 76-99%, 5 = 100%
    int milestone = 0;
    if (totalStudents > 0) {
      final pct = checkedInCount / totalStudents;
      if (pct >= 1.0) {
        milestone = 5;
      } else if (pct >= 0.76) {
        milestone = 4;
      } else if (pct >= 0.51) {
        milestone = 3;
      } else if (pct >= 0.26) {
        milestone = 2;
      } else if (pct >= 0.01) {
        milestone = 1;
      }
    }

    await _client.from('class_progress').upsert({
      'class_id':                 classId,
      'progress_date':            progressDate,
      'total_students':           totalStudents,
      'checked_in_count':         checkedInCount,
      'total_co2_kg':             totalCo2,
      'avg_co2_per_student_kg':   avgCo2,
      'milestone_level':          milestone,
      'updated_at':               DateTime.now().toIso8601String(),
    }, onConflict: 'class_id,progress_date');
  }
}
