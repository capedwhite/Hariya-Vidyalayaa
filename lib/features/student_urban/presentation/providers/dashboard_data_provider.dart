import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/isar_client.dart';
import '../../../../shared/isar_collections/isar_badge.dart';
import '../../../../shared/isar_collections/isar_daily_log.dart';
import '../../../../shared/providers/user_profile_provider.dart';
import '../../../carbon_engine/carbon_calculator.dart';
import '../../data/student_gemini_service.dart';

// ── Last 7 days of logs for the current student ───────────────────────────────
final weekLogsProvider = FutureProvider<List<IsarDailyLog>>((ref) async {
  final profile = await ref.watch(currentUserProfileProvider.future);
  final userId = profile?['id'] as String? ?? '';
  if (userId.isEmpty) return [];

  final isar = IsarClient.instance;
  final cutoff = DateTime.now().subtract(const Duration(days: 7));
  final cutoffStr = _dateStr(cutoff);

  return isar.isarDailyLogs
      .filter()
      .userIdEqualTo(userId)
      .dateGreaterThan(cutoffStr)
      .sortByDateDesc()
      .findAll();
});

// ── Today's log for the current student ──────────────────────────────────────
final todayLogProvider = FutureProvider.autoDispose<IsarDailyLog?>((ref) async {
  final profile = await ref.watch(currentUserProfileProvider.future);
  final userId = profile?['id'] as String? ?? '';
  if (userId.isEmpty) return null;

  final today = _dateStr(DateTime.now());
  return IsarClient.instance.isarDailyLogs
      .filter()
      .userIdEqualTo(userId)
      .dateEqualTo(today)
      .findFirst();
});

// ── Has the current student checked in today? ─────────────────────────────────
// Checks Isar first (offline-capable), falls back to Supabase (handles reinstall).
final hasCheckedInTodayProvider = FutureProvider.autoDispose<bool>((ref) async {
  final profile = await ref.watch(currentUserProfileProvider.future);
  final userId  = profile?['id'] as String? ?? '';
  if (userId.isEmpty) return false;

  final today = _dateStr(DateTime.now());

  final isarLog = await IsarClient.instance.isarDailyLogs
      .filter()
      .userIdEqualTo(userId)
      .dateEqualTo(today)
      .findFirst();
  if (isarLog != null) return true;

  // Fallback: check Supabase (e.g. after reinstall when Isar is empty)
  try {
    final rows = await Supabase.instance.client
        .from('daily_logs')
        .select('user_id')
        .eq('user_id', userId)
        .eq('log_date', today)
        .limit(1);
    return (rows as List).isNotEmpty;
  } catch (_) {
    return false;
  }
});

// ── Earned badges for the current student (from Isar) ────────────────────────
final studentBadgesProvider = FutureProvider.autoDispose<List<IsarBadge>>((ref) async {
  final profile = await ref.watch(currentUserProfileProvider.future);
  final userId = profile?['id'] as String? ?? '';
  if (userId.isEmpty) return [];

  return IsarClient.instance.isarBadges
      .filter()
      .userIdEqualTo(userId)
      .sortByEarnedAtDesc()
      .findAll();
});

// ── Class leaderboard: students in same class ordered by XP ──────────────────
// RLS prevents students from reading other students' rows, so this calls a
// SECURITY DEFINER RPC that bypasses RLS.  Run this SQL in Supabase first:
//
//   CREATE OR REPLACE FUNCTION get_class_leaderboard(p_class_id UUID)
//   RETURNS TABLE(id UUID, username TEXT, display_name TEXT, total_xp INTEGER,
//                 climate_level TEXT, current_streak INTEGER)
//   LANGUAGE sql STABLE SECURITY DEFINER AS $$
//     SELECT id, username, display_name, total_xp, climate_level, current_streak
//     FROM user_profiles
//     WHERE class_id = p_class_id AND role = 'student'
//     ORDER BY total_xp DESC LIMIT 50;
//   $$;
final classLeaderboardProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final profile = await ref.watch(currentUserProfileProvider.future);
  final classId = profile?['class_id'] as String? ?? '';
  if (classId.isEmpty) return [];

  try {
    final rows = await Supabase.instance.client
        .rpc('get_class_leaderboard', params: {'p_class_id': classId});
    return List<Map<String, dynamic>>.from(rows as List);
  } catch (_) {
    // Fallback: direct query (only returns own row if RLS is strict)
    try {
      final rows = await Supabase.instance.client
          .from('user_profiles')
          .select('id, username, display_name, total_xp, climate_level, current_streak')
          .eq('class_id', classId)
          .eq('role', 'student')
          .order('total_xp', ascending: false)
          .limit(50);
      return List<Map<String, dynamic>>.from(rows as List);
    } catch (_) {
      return [];
    }
  }
});

// ── School leaderboard: all students in same school ordered by XP ─────────────
// SQL:
//   CREATE OR REPLACE FUNCTION get_school_leaderboard(p_school_id UUID)
//   RETURNS TABLE(id UUID, username TEXT, display_name TEXT, total_xp INTEGER,
//                 climate_level TEXT, current_streak INTEGER)
//   LANGUAGE sql STABLE SECURITY DEFINER AS $$
//     SELECT id, username, display_name, total_xp, climate_level, current_streak
//     FROM user_profiles
//     WHERE school_id = p_school_id AND role = 'student'
//     ORDER BY total_xp DESC LIMIT 100;
//   $$;
final schoolLeaderboardProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final profile = await ref.watch(currentUserProfileProvider.future);
  final schoolId = profile?['school_id'] as String? ?? '';
  if (schoolId.isEmpty) return [];

  try {
    final rows = await Supabase.instance.client
        .rpc('get_school_leaderboard', params: {'p_school_id': schoolId});
    return List<Map<String, dynamic>>.from(rows as List);
  } catch (_) {
    try {
      final rows = await Supabase.instance.client
          .from('user_profiles')
          .select('id, username, display_name, total_xp, climate_level, current_streak')
          .eq('school_id', schoolId)
          .eq('role', 'student')
          .order('total_xp', ascending: false)
          .limit(100);
      return List<Map<String, dynamic>>.from(rows as List);
    } catch (_) {
      return [];
    }
  }
});

String _dateStr(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

// ── AI Analysis models ────────────────────────────────────────────────────────

class AiSuggestion {
  final String emoji;
  final String text;
  const AiSuggestion({required this.emoji, required this.text});
}

class WeeklyAnalysisData {
  final double co2SavedKg;
  final double co2ChangePercent;    // positive = improved vs prev week
  final double energySavedKwh;      // from green-transport days
  final double wasteAvoidedKgCo2;   // vs medium-waste baseline
  final int    daysCheckedIn;
  final int    weekXp;
  final int    classRank;
  final int    classTotalStudents;
  final int    classPercentileBetter;
  final double potentialCo2SaveKg;
  final double potentialEnergySaveKwh;
  final List<AiSuggestion> suggestions;

  // CO₂ breakdown from actual check-in values
  final double weekTotalCo2Kg;
  final double weekTransportCo2Kg;
  final double weekFoodCo2Kg;
  final double weekWasteCo2Kg;

  const WeeklyAnalysisData({
    required this.co2SavedKg,
    required this.co2ChangePercent,
    required this.energySavedKwh,
    required this.wasteAvoidedKgCo2,
    required this.daysCheckedIn,
    required this.weekXp,
    required this.classRank,
    required this.classTotalStudents,
    required this.classPercentileBetter,
    required this.potentialCo2SaveKg,
    required this.potentialEnergySaveKwh,
    required this.suggestions,
    required this.weekTotalCo2Kg,
    required this.weekTransportCo2Kg,
    required this.weekFoodCo2Kg,
    required this.weekWasteCo2Kg,
  });
}

// ── Previous-week logs (days 8–14 ago) for % change ──────────────────────────
final prevWeekLogsProvider = FutureProvider<List<IsarDailyLog>>((ref) async {
  final profile = await ref.watch(currentUserProfileProvider.future);
  final userId  = profile?['id'] as String? ?? '';
  if (userId.isEmpty) return [];

  final now      = DateTime.now();
  final cutoffOld    = _dateStr(now.subtract(const Duration(days: 14)));
  final cutoffRecent = _dateStr(now.subtract(const Duration(days: 7)));

  return IsarClient.instance.isarDailyLogs
      .filter()
      .userIdEqualTo(userId)
      .dateGreaterThan(cutoffOld)
      .dateLessThan(cutoffRecent)
      .findAll();
});

// ── Weekly analysis (all computed stats for the AI Analysis screen) ───────────
final weeklyAnalysisProvider =
    FutureProvider<WeeklyAnalysisData>((ref) async {
  final profile    = await ref.watch(currentUserProfileProvider.future);
  final logs       = await ref.watch(weekLogsProvider.future);
  final prevLogs   = await ref.watch(prevWeekLogsProvider.future);
  final classboard = await ref.watch(classLeaderboardProvider.future);

  // Totals from actual check-in values
  final n                = logs.length;
  final totalCo2         = logs.fold(0.0, (s, l) => s + l.co2Kg);
  final totalTransportCo2 = logs.fold(0.0, (s, l) => s + l.transportCo2Kg);
  final totalFoodCo2     = logs.fold(0.0, (s, l) => s + l.foodCo2Kg);
  final totalWaste       = logs.fold(0.0, (s, l) => s + l.wasteCo2Kg);
  final weekXp           = logs.fold(0, (s, l) => s + l.xpEarned);

  // Carbon saved vs Nepal urban baseline
  final co2SavedKg = (CarbonCalculator.baseline * n - totalCo2)
      .clamp(0.0, double.infinity);

  // Energy saved from green transport
  double energySavedKwh = 0;
  int    greenDays = 0;
  for (final log in logs) {
    if (log.transportMode == 'walking' || log.transportMode == 'cycling') {
      energySavedKwh += log.distanceKm * 2 * ImpactConstants.kwhSavedPerGreenKm;
      greenDays++;
    }
  }

  // Waste avoided vs baseline (0.40 kg CO₂e/day for medium waste)
  const wasteBaseline = 0.40;
  final wasteAvoidedKgCo2 =
      (wasteBaseline * n - totalWaste).clamp(0.0, double.infinity);

  // Week-over-week change
  final prevN       = prevLogs.length;
  final prevCo2     = prevLogs.fold(0.0, (s, l) => s + l.co2Kg);
  final prevSaved   = (CarbonCalculator.baseline * prevN - prevCo2)
      .clamp(0.0, double.infinity);
  final co2ChangePercent = prevSaved > 0
      ? (co2SavedKg - prevSaved) / prevSaved * 100
      : 0.0;

  // Class rank
  final myXp = profile?['total_xp'] as int? ?? 0;
  int classRank = 1;
  for (final s in classboard) {
    if ((s['total_xp'] as int? ?? 0) > myXp) classRank++;
  }
  final total = classboard.isEmpty ? 1 : classboard.length;
  final percentileBetter = total > 1
      ? ((total - classRank) / (total - 1) * 100).round()
      : 0;

  // Potential savings if student follows suggestions
  final meatDays = logs.where((l) => l.mealType == 'meat').length;
  final avgDist  = n > 0
      ? logs.fold(0.0, (s, l) => s + l.distanceKm) / n
      : 3.0;
  final potentialCo2 =
      (meatDays > 0 ? 1.5 : 0.0) +
      (greenDays == 0 ? avgDist * 2 * ImpactConstants.kgCo2PerCarKm : 0.0);
  final potentialEnergy =
      greenDays < n ? avgDist * 2 * ImpactConstants.kwhSavedPerGreenKm : 0.0;

  return WeeklyAnalysisData(
    co2SavedKg:            _r(co2SavedKg),
    co2ChangePercent:      _r(co2ChangePercent),
    energySavedKwh:        _r(energySavedKwh),
    wasteAvoidedKgCo2:     _r(wasteAvoidedKgCo2),
    daysCheckedIn:         n,
    weekXp:                weekXp,
    classRank:             classRank,
    classTotalStudents:    total,
    classPercentileBetter: percentileBetter,
    potentialCo2SaveKg:    _r(potentialCo2),
    potentialEnergySaveKwh: _r(potentialEnergy),
    suggestions:           _deriveSuggestions(logs, greenDays, meatDays),
    weekTotalCo2Kg:        _r(totalCo2),
    weekTransportCo2Kg:    _r(totalTransportCo2),
    weekFoodCo2Kg:         _r(totalFoodCo2),
    weekWasteCo2Kg:        _r(totalWaste),
  );
});

double _r(double v) => double.parse(v.toStringAsFixed(2));

// ── Class stats for the class screen stats row + carbon card ─────────────────

class ClassStatsData {
  final int classRank;
  final int totalClasses;
  final double weekCo2;
  final double participationRate;
  final int checkedInToday;
  final int totalStudents;

  const ClassStatsData({
    required this.classRank,
    required this.totalClasses,
    required this.weekCo2,
    required this.participationRate,
    required this.checkedInToday,
    required this.totalStudents,
  });

  static const empty = ClassStatsData(
    classRank: 0,
    totalClasses: 1,
    weekCo2: 0,
    participationRate: 0,
    checkedInToday: 0,
    totalStudents: 0,
  );
}

final classStatsProvider =
    FutureProvider.autoDispose<ClassStatsData>((ref) async {
  final profile = await ref.watch(currentUserProfileProvider.future);
  final classId  = profile?['class_id'] as String? ?? '';
  final schoolId = profile?['school_id'] as String? ?? '';
  if (classId.isEmpty) return ClassStatsData.empty;

  final client  = Supabase.instance.client;
  final today   = _dateStrLocal(DateTime.now());
  final weekAgo = _dateStrLocal(DateTime.now().subtract(const Duration(days: 7)));

  // 1. Today's class_progress for participation
  final todayProgress = await client
      .from('class_progress')
      .select('checked_in_count, total_students')
      .eq('class_id', classId)
      .eq('progress_date', today)
      .maybeSingle();
  final checkedIn    = (todayProgress?['checked_in_count'] as int?) ?? 0;
  final totalStudents = (todayProgress?['total_students'] as int?) ?? 0;
  final participationRate =
      totalStudents > 0 ? checkedIn / totalStudents : 0.0;

  // 2. Class CO2 this week from daily_logs
  final weekLogs = await client
      .from('daily_logs')
      .select('total_co2_kg')
      .eq('class_id', classId)
      .gte('log_date', weekAgo);
  final weekCo2 = (weekLogs as List).fold<double>(
    0.0,
    (s, r) => s + ((r['total_co2_kg'] as num?)?.toDouble() ?? 0.0),
  );

  // 3. Class rank within school — rank by descending week CO2 saved (lowest CO2 = best rank)
  //    Use class_progress total_co2_kg for today as the ranking metric per spec.
  int classRank = 1;
  int totalClasses = 1;
  if (schoolId.isNotEmpty) {
    final allClassRows = await client
        .from('classes')
        .select('id')
        .eq('school_id', schoolId);
    final allClassIds = (allClassRows as List)
        .map((c) => c['id'] as String)
        .toList();
    totalClasses = allClassIds.length;

    if (totalClasses > 1) {
      final progressRows = await client
          .from('class_progress')
          .select('class_id, total_co2_kg')
          .inFilter('class_id', allClassIds)
          .eq('progress_date', today);

      final co2ByClass = <String, double>{};
      for (final r in progressRows as List) {
        co2ByClass[r['class_id'] as String] =
            (r['total_co2_kg'] as num?)?.toDouble() ?? 0.0;
      }
      final myClassCo2 = co2ByClass[classId] ?? 0.0;
      // Rank: lower CO2 = better rank
      classRank = 1;
      for (final entry in co2ByClass.entries) {
        if (entry.key != classId && entry.value < myClassCo2) classRank++;
      }
    }
  }

  return ClassStatsData(
    classRank: classRank,
    totalClasses: totalClasses,
    weekCo2: weekCo2,
    participationRate: participationRate,
    checkedInToday: checkedIn,
    totalStudents: totalStudents,
  );
});

String _dateStrLocal(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

// ── Cumulative class participation ────────────────────────────────────────────
// Run once in Supabase SQL editor:
//
//   CREATE OR REPLACE FUNCTION get_class_cumulative_participation(p_class_id UUID)
//   RETURNS TABLE(checked_in_students BIGINT, total_students BIGINT)
//   LANGUAGE sql STABLE SECURITY DEFINER AS $$
//     SELECT
//       (SELECT COUNT(DISTINCT user_id) FROM daily_logs  WHERE class_id = p_class_id) AS checked_in_students,
//       (SELECT COUNT(*)                FROM user_profiles WHERE class_id = p_class_id AND role = 'student') AS total_students;
//   $$;
class ClassParticipation {
  final int checkedInStudents;
  final int totalStudents;
  const ClassParticipation(
      {required this.checkedInStudents, required this.totalStudents});
  double get rate =>
      totalStudents > 0 ? checkedInStudents / totalStudents : 0.0;
  static const empty =
      ClassParticipation(checkedInStudents: 0, totalStudents: 0);
}

final classParticipationProvider =
    FutureProvider.autoDispose<ClassParticipation>((ref) async {
  final profile = await ref.watch(currentUserProfileProvider.future);
  final classId = profile?['class_id'] as String? ?? '';
  if (classId.isEmpty) return ClassParticipation.empty;
  try {
    final rows = await Supabase.instance.client
        .rpc('get_class_cumulative_participation', params: {'p_class_id': classId});
    final row = (rows as List).first as Map<String, dynamic>;
    return ClassParticipation(
      checkedInStudents: (row['checked_in_students'] as int?) ?? 0,
      totalStudents: (row['total_students'] as int?) ?? 0,
    );
  } catch (_) {
    return ClassParticipation.empty;
  }
});

// ── Class weekly metrics (CO2 saved, green trips, quizzes passed) ─────────────
// Run once in Supabase SQL editor:
//
//   ALTER TABLE classes ADD COLUMN IF NOT EXISTS weekly_co2_goal NUMERIC DEFAULT 100;
//
//   CREATE OR REPLACE FUNCTION get_class_weekly_metrics(p_class_id UUID, p_week_start DATE)
//   RETURNS TABLE(co2_saved_kg NUMERIC, green_trips BIGINT,
//                 quizzes_passed BIGINT, total_co2_kg NUMERIC, weekly_goal_kg NUMERIC)
//   LANGUAGE plpgsql STABLE SECURITY DEFINER AS $$
//   BEGIN
//     RETURN QUERY
//     SELECT
//       GREATEST(COALESCE(SUM(CASE WHEN dl.total_co2_kg < 3.0 THEN 3.0 - dl.total_co2_kg ELSE 0 END), 0), 0) AS co2_saved_kg,
//       COUNT(*) FILTER (WHERE dl.transport_type IN ('walking','cycling'))                                    AS green_trips,
//       (SELECT COUNT(*) FROM quiz_attempts qa
//        JOIN user_profiles up ON qa.user_id = up.id
//        WHERE up.class_id = p_class_id AND qa.is_correct = true)::BIGINT                                    AS quizzes_passed,
//       COALESCE(SUM(dl.total_co2_kg), 0)                                                                    AS total_co2_kg,
//       COALESCE((SELECT weekly_co2_goal FROM classes WHERE id = p_class_id), 100.0)                         AS weekly_goal_kg
//     FROM daily_logs dl
//     WHERE dl.class_id = p_class_id AND dl.log_date >= p_week_start;
//   END;
//   $$;
class ClassWeeklyMetrics {
  final double co2SavedKg;
  final int greenTrips;
  final int quizzesPassed;
  final double totalCo2Kg;
  final double weeklyGoalKg;
  double get treesEquivalent => co2SavedKg / 21;
  const ClassWeeklyMetrics({
    required this.co2SavedKg,
    required this.greenTrips,
    required this.quizzesPassed,
    required this.totalCo2Kg,
    required this.weeklyGoalKg,
  });
  static const empty = ClassWeeklyMetrics(
    co2SavedKg: 0,
    greenTrips: 0,
    quizzesPassed: 0,
    totalCo2Kg: 0,
    weeklyGoalKg: 100,
  );
}

final classWeeklyMetricsProvider =
    FutureProvider.autoDispose<ClassWeeklyMetrics>((ref) async {
  final profile = await ref.watch(currentUserProfileProvider.future);
  final classId = profile?['class_id'] as String? ?? '';
  if (classId.isEmpty) return ClassWeeklyMetrics.empty;

  final now = DateTime.now();
  final monday = now.subtract(Duration(days: now.weekday - 1));
  final weekStart =
      _dateStrLocal(DateTime(monday.year, monday.month, monday.day));

  try {
    final rows = await Supabase.instance.client.rpc(
        'get_class_weekly_metrics',
        params: {'p_class_id': classId, 'p_week_start': weekStart});
    final row = (rows as List).first as Map<String, dynamic>;
    return ClassWeeklyMetrics(
      co2SavedKg:    (row['co2_saved_kg']    as num?)?.toDouble() ?? 0,
      greenTrips:    (row['green_trips']     as int?)             ?? 0,
      quizzesPassed: (row['quizzes_passed']  as int?)             ?? 0,
      totalCo2Kg:    (row['total_co2_kg']    as num?)?.toDouble() ?? 0,
      weeklyGoalKg:  (row['weekly_goal_kg']  as num?)?.toDouble() ?? 100,
    );
  } catch (_) {
    return ClassWeeklyMetrics.empty;
  }
});

// ── Class transport-mode breakdown (all time, for pie chart) ──────────────────
// Run once in Supabase SQL editor:
//
//   CREATE OR REPLACE FUNCTION get_class_transport_breakdown(p_class_id UUID)
//   RETURNS TABLE(transport_type TEXT, trip_count BIGINT)
//   LANGUAGE sql STABLE SECURITY DEFINER AS $$
//     SELECT COALESCE(transport_type,'unknown') AS transport_type, COUNT(*) AS trip_count
//     FROM daily_logs
//     WHERE class_id = p_class_id AND transport_type IS NOT NULL
//     GROUP BY transport_type ORDER BY trip_count DESC;
//   $$;

final classTransportBreakdownProvider =
    FutureProvider.autoDispose<Map<String, int>>((ref) async {
  final profile = await ref.watch(currentUserProfileProvider.future);
  final classId = profile?['class_id'] as String? ?? '';
  if (classId.isEmpty) return {};
  try {
    final rows = await Supabase.instance.client
        .rpc('get_class_transport_breakdown', params: {'p_class_id': classId});
    final result = <String, int>{};
    for (final row in rows as List) {
      result[row['transport_type'] as String] =
          (row['trip_count'] as int?) ?? 0;
    }
    return result;
  } catch (_) {
    return {};
  }
});

// ── Gemini AI analysis provider ───────────────────────────────────────────────
final geminiAnalysisProvider =
    FutureProvider<GeminiStudentAnalysis>((ref) async {
  final profile  = await ref.watch(currentUserProfileProvider.future);
  final logs     = await ref.watch(weekLogsProvider.future);
  final analysis = await ref.watch(weeklyAnalysisProvider.future);

  final username = profile?['display_name'] as String? ??
      profile?['username'] as String? ?? 'Student';

  // Build transport counts from raw logs
  final transportCounts = <String, int>{};
  for (final log in logs) {
    final mode = log.transportMode;
    if (mode.isNotEmpty) {
      transportCounts[mode] = (transportCounts[mode] ?? 0) + 1;
    }
  }

  final totalCo2Kg    = logs.fold(0.0, (s, l) => s + l.co2Kg);
  final meatDays      = logs.where((l) => l.mealType == 'meat').length;
  final veganDays     = logs.where((l) =>
      l.mealType == 'vegan' || l.mealType == 'vegetarian').length;
  final highWasteDays = logs.where((l) => l.wasteCo2Kg > 0.35).length;
  final greenDays     = logs.where((l) =>
      l.transportMode == 'walking' || l.transportMode == 'cycling').length;

  final input = StudentWeekInput(
    username:          username,
    daysCheckedIn:     analysis.daysCheckedIn,
    totalCo2Kg:        totalCo2Kg,
    co2SavedKg:        analysis.co2SavedKg,
    co2ChangePercent:  analysis.co2ChangePercent,
    energySavedKwh:    analysis.energySavedKwh,
    wasteAvoidedKgCo2: analysis.wasteAvoidedKgCo2,
    greenDays:         greenDays,
    meatDays:          meatDays,
    veganDays:         veganDays,
    highWasteDays:     highWasteDays,
    weekXp:            analysis.weekXp,
    classRank:         analysis.classRank,
    classTotalStudents: analysis.classTotalStudents,
    transportCounts:   transportCounts,
  );

  return StudentGeminiService.analyze(input);
});

List<AiSuggestion> _deriveSuggestions(
    List<IsarDailyLog> logs, int greenDays, int meatDays) {
  if (logs.isEmpty) {
    return const [
      AiSuggestion(emoji: '🚶', text: 'Walk or cycle to school to save CO₂ and earn bonus XP.'),
      AiSuggestion(emoji: '🥗', text: 'Choose a plant-based meal to cut your food footprint in half.'),
      AiSuggestion(emoji: '♻️', text: 'Sort your waste and avoid single-use plastics for more XP.'),
    ];
  }

  final highWasteDays =
      logs.where((l) => l.wasteCo2Kg > 0.35).length;

  return [
    greenDays == 0
        ? const AiSuggestion(
            emoji: '🚶',
            text: 'Try walking or cycling once this week — it saves CO₂ and earns +12 XP!')
        : AiSuggestion(
            emoji: '🚲',
            text: 'Green transport $greenDays day(s) this week! Keep it up for streak bonuses.'),
    meatDays >= 3
        ? const AiSuggestion(
            emoji: '🥗',
            text: 'Swap one meat meal for plant-based this week — saves up to 1.5 kg CO₂.')
        : const AiSuggestion(
            emoji: '🌱',
            text: 'Great food choices! Plant-based meals earn +12 XP and shrink your footprint.'),
    highWasteDays >= 2
        ? const AiSuggestion(
            emoji: '♻️',
            text: 'Reduce single-use plastics and sort your bins to raise your waste score.')
        : const AiSuggestion(
            emoji: '♻️',
            text: 'Solid waste habits! Sorting bins and skipping plastics keeps your score green.'),
  ];
}
