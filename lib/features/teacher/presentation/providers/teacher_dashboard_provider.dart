import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../shared/providers/user_profile_provider.dart';

// ── Data models ───────────────────────────────────────────────────────────────

class TeacherDashboardData {
  final int totalStudents;
  final int checkedInToday;
  final double totalCo2Today;
  final double totalCo2Week;
  final String classCode;
  final String className;
  final List<Map<String, dynamic>> notCheckedIn;
  final List<Map<String, dynamic>> topStudentsThisWeek;
  // All students with check-in status + today's CO2
  final List<Map<String, dynamic>> allStudents;

  const TeacherDashboardData({
    required this.totalStudents,
    required this.checkedInToday,
    required this.totalCo2Today,
    required this.totalCo2Week,
    required this.classCode,
    required this.className,
    required this.notCheckedIn,
    required this.topStudentsThisWeek,
    required this.allStudents,
  });

  double get participationRate =>
      totalStudents == 0 ? 0 : checkedInToday / totalStudents;

  int get notCheckedInCount => totalStudents - checkedInToday;
}

// ── Stable class-code provider (never invalidated by realtime events) ────────
//
// Kept separate from teacherDashboardProvider so that realtime participation
// updates don't cause the class-code card to flash back to a loading state.
// Queries classes.teacher_id directly — does not depend on user_profiles.class_id.
final teacherClassCodeProvider = FutureProvider.autoDispose<String>((ref) async {
  final profile = await ref.watch(currentUserProfileProvider.future);
  final teacherId = profile?['id'] as String?;
  if (teacherId == null) return '—';

  final row = await Supabase.instance.client
      .from('classes')
      .select('class_code')
      .eq('teacher_id', teacherId)
      .maybeSingle();
  return row?['class_code'] as String? ?? '—';
});

// ── Provider ──────────────────────────────────────────────────────────────────

final teacherDashboardProvider =
    FutureProvider.autoDispose<TeacherDashboardData>((ref) async {
  final profile = await ref.watch(currentUserProfileProvider.future);
  final classId = profile?['class_id'] as String? ?? '';

  if (classId.isEmpty) {
    return const TeacherDashboardData(
      totalStudents: 0,
      checkedInToday: 0,
      totalCo2Today: 0,
      totalCo2Week: 0,
      classCode: '—',
      className: '',
      notCheckedIn: [],
      topStudentsThisWeek: [],
      allStudents: [],
    );
  }

  final client = Supabase.instance.client;
  final today  = _dateStr(DateTime.now());
  final weekAgo = _dateStr(DateTime.now().subtract(const Duration(days: 7)));

  // Class code is fetched separately via teacherClassCodeProvider.
  // Keep a copy in data for legacy callers.
  final classRow = await client
      .from('classes')
      .select('class_code, name')
      .eq('id', classId)
      .maybeSingle();
  final classCode = classRow?['class_code'] as String? ?? '—';
  final className = classRow?['name']       as String? ?? '';

  // All students in this class
  final studentRows = await client
      .from('user_profiles')
      .select('id, username, display_name, total_xp')
      .eq('class_id', classId)
      .eq('role', 'student');
  final students = List<Map<String, dynamic>>.from(studentRows as List);
  final totalStudents = students.length;

  // Today's logs for this class.
  // RLS on daily_logs only exposes a teacher's own rows by default; the RPC
  // below uses SECURITY DEFINER to read all logs in the class.
  // SQL to run in Supabase:
  //   CREATE OR REPLACE FUNCTION get_class_checkins_today(p_class_id UUID, p_date DATE)
  //   RETURNS TABLE(user_id UUID, total_co2_kg NUMERIC)
  //   LANGUAGE sql STABLE SECURITY DEFINER AS $$
  //     SELECT user_id, total_co2_kg FROM daily_logs
  //     WHERE class_id = p_class_id AND log_date = p_date;
  //   $$;
  List<Map<String, dynamic>> todayLogList;
  try {
    final rpcRows = await client.rpc('get_class_checkins_today', params: {
      'p_class_id': classId,
      'p_date': today,
    });
    todayLogList = List<Map<String, dynamic>>.from(rpcRows as List);
  } catch (_) {
    // Fallback: direct query (blocked by RLS if teacher policy not deployed)
    final fallback = await client
        .from('daily_logs')
        .select('user_id, total_co2_kg')
        .eq('class_id', classId)
        .eq('log_date', today);
    todayLogList = List<Map<String, dynamic>>.from(fallback as List);
  }
  final checkedInIds = {for (final r in todayLogList) r['user_id'] as String};
  final totalCo2Today = todayLogList.fold<double>(
    0.0,
    (s, r) => s + ((r['total_co2_kg'] as num?)?.toDouble() ?? 0.0),
  );

  // Map of user_id → today's CO2 for the student list display
  final co2ByUser = {
    for (final r in todayLogList)
      r['user_id'] as String: (r['total_co2_kg'] as num?)?.toDouble() ?? 0.0,
  };

  // All students with check-in status — checked-in first, then by XP
  final allStudents = students.map((s) {
    final uid = s['id'] as String;
    final isIn = checkedInIds.contains(uid);
    return <String, dynamic>{
      ...s,
      'is_checked_in': isIn,
      'co2_today': isIn ? co2ByUser[uid] : null,
    };
  }).toList()
    ..sort((a, b) {
      final aIn = a['is_checked_in'] as bool;
      final bIn = b['is_checked_in'] as bool;
      if (aIn != bIn) return bIn ? 1 : -1;
      return ((b['total_xp'] as int?) ?? 0)
          .compareTo((a['total_xp'] as int?) ?? 0);
    });

  // Students NOT checked in today
  final notCheckedIn = students
      .where((s) => !checkedInIds.contains(s['id'] as String))
      .toList();

  // This week's logs for CO2 total
  final weekLogs = await client
      .from('daily_logs')
      .select('total_co2_kg')
      .eq('class_id', classId)
      .gte('log_date', weekAgo);
  final totalCo2Week = (weekLogs as List).fold<double>(
    0.0,
    (s, r) => s + ((r['total_co2_kg'] as num?)?.toDouble() ?? 0.0),
  );

  // XP earned this week per student — use xp_events summed per user
  final weekXpRows = await client
      .from('xp_events')
      .select('user_id, xp_awarded')
      .gte('created_at', DateTime.now().subtract(const Duration(days: 7)).toIso8601String());
  final xpByUser = <String, int>{};
  for (final r in weekXpRows as List) {
    final uid = r['user_id'] as String;
    xpByUser[uid] = (xpByUser[uid] ?? 0) + ((r['xp_awarded'] as int?) ?? 0);
  }

  // Top 5 students by XP this week (only students in this class)
  final classStudentIds = {for (final s in students) s['id'] as String};
  final weekXpForClass = xpByUser.entries
      .where((e) => classStudentIds.contains(e.key))
      .toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  final topStudents = weekXpForClass.take(5).map((e) {
    final student = students.firstWhere(
      (s) => s['id'] == e.key,
      orElse: () => {'username': 'Unknown', 'display_name': null},
    );
    return {
      'username':     student['username'],
      'display_name': student['display_name'],
      'week_xp':      e.value,
    };
  }).toList();

  return TeacherDashboardData(
    totalStudents:       totalStudents,
    checkedInToday:      checkedInIds.length,
    totalCo2Today:       totalCo2Today,
    totalCo2Week:        totalCo2Week,
    classCode:           classCode,
    className:           className,
    notCheckedIn:        notCheckedIn,
    topStudentsThisWeek: topStudents,
    allStudents:         allStudents,
  );
});

// ── Realtime class_progress subscription ─────────────────────────────────────

/// Subscribes to class_progress realtime updates for the teacher's class.
/// When a student submits a daily log, class_progress is upserted on the
/// server side and this stream fires, invalidating teacherDashboardProvider.
final teacherClassProgressRealtimeProvider =
    StreamProvider.autoDispose<void>((ref) async* {
  final profile = await ref.read(currentUserProfileProvider.future);
  final classId = profile?['class_id'] as String?;
  if (classId == null) return;

  final stream = Supabase.instance.client
      .from('class_progress')
      .stream(primaryKey: ['id'])
      .eq('class_id', classId);

  await for (final _ in stream) {
    ref.invalidate(teacherDashboardProvider);
    yield null;
  }
});

String _dateStr(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
