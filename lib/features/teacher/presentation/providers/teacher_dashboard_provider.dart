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
    required this.notCheckedIn,
    required this.topStudentsThisWeek,
    required this.allStudents,
  });

  double get participationRate =>
      totalStudents == 0 ? 0 : checkedInToday / totalStudents;

  int get notCheckedInCount => totalStudents - checkedInToday;
}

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
      notCheckedIn: [],
      topStudentsThisWeek: [],
      allStudents: [],
    );
  }

  final client = Supabase.instance.client;
  final today  = _dateStr(DateTime.now());
  final weekAgo = _dateStr(DateTime.now().subtract(const Duration(days: 7)));

  // Fetch class info (code)
  final classRow = await client
      .from('classes')
      .select('class_code')
      .eq('id', classId)
      .maybeSingle();
  final classCode = classRow?['class_code'] as String? ?? '—';

  // All students in this class
  final studentRows = await client
      .from('user_profiles')
      .select('id, username, display_name, total_xp')
      .eq('class_id', classId)
      .eq('role', 'student');
  final students = List<Map<String, dynamic>>.from(studentRows as List);
  final totalStudents = students.length;

  // Today's logs for this class
  final todayLogs = await client
      .from('daily_logs')
      .select('user_id, total_co2_kg')
      .eq('class_id', classId)
      .eq('log_date', today);
  final todayLogList = List<Map<String, dynamic>>.from(todayLogs as List);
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
