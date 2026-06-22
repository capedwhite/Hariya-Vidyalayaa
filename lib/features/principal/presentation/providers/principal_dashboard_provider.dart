import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../shared/providers/user_profile_provider.dart';

class PrincipalClassRow {
  final String classId;
  final String className;
  final String teacherName;
  final int totalStudents;
  final int checkedInToday;
  final double co2Today;

  const PrincipalClassRow({
    required this.classId,
    required this.className,
    required this.teacherName,
    required this.totalStudents,
    required this.checkedInToday,
    required this.co2Today,
  });

  double get participationRate =>
      totalStudents == 0 ? 0 : checkedInToday / totalStudents;
}

class PrincipalDashboardData {
  final int totalClasses;
  final int totalStudents;
  final int checkedInToday;
  final double co2Today;
  final double co2ThisMonth;
  final List<PrincipalClassRow> classes;
  final String topClassName;

  const PrincipalDashboardData({
    required this.totalClasses,
    required this.totalStudents,
    required this.checkedInToday,
    required this.co2Today,
    required this.co2ThisMonth,
    required this.classes,
    required this.topClassName,
  });

  double get participationRate =>
      totalStudents == 0 ? 0 : checkedInToday / totalStudents;

  static const empty = PrincipalDashboardData(
    totalClasses: 0,
    totalStudents: 0,
    checkedInToday: 0,
    co2Today: 0,
    co2ThisMonth: 0,
    classes: [],
    topClassName: '—',
  );
}

final principalDashboardProvider =
    FutureProvider.autoDispose<PrincipalDashboardData>((ref) async {
  final profile = await ref.watch(currentUserProfileProvider.future);
  final schoolId = profile?['school_id'] as String?;
  if (schoolId == null || schoolId.isEmpty) {
    return PrincipalDashboardData.empty;
  }

  final client = Supabase.instance.client;
  final today = _dateStr(DateTime.now());
  final monthStart = _dateStr(DateTime(DateTime.now().year, DateTime.now().month, 1));

  // All classes in school with teacher name
  final classRows = await client
      .from('classes')
      .select('id, name, teacher_id')
      .eq('school_id', schoolId);
  final classesList = List<Map<String, dynamic>>.from(classRows as List);

  // Collect teacher ids to fetch names
  final teacherIds = classesList
      .map((c) => c['teacher_id'] as String?)
      .whereType<String>()
      .toSet()
      .toList();

  Map<String, String> teacherNames = {};
  if (teacherIds.isNotEmpty) {
    final teacherRows = await client
        .from('user_profiles')
        .select('id, display_name, username')
        .inFilter('id', teacherIds);
    for (final t in teacherRows as List) {
      teacherNames[t['id'] as String] =
          t['display_name'] as String? ?? t['username'] as String? ?? '—';
    }
  }

  // All students in school grouped by class
  final studentRows = await client
      .from('user_profiles')
      .select('id, class_id')
      .eq('school_id', schoolId)
      .eq('role', 'student');
  final studentsByClass = <String, int>{};
  for (final s in studentRows as List) {
    final cid = s['class_id'] as String?;
    if (cid != null) studentsByClass[cid] = (studentsByClass[cid] ?? 0) + 1;
  }
  final totalStudents = studentsByClass.values.fold(0, (a, b) => a + b);

  // Today's class_progress for all classes in school
  final classIds = classesList.map((c) => c['id'] as String).toList();
  Map<String, Map<String, dynamic>> progressByClass = {};
  if (classIds.isNotEmpty) {
    final progressRows = await client
        .from('class_progress')
        .select('class_id, checked_in_count, total_co2_kg')
        .inFilter('class_id', classIds)
        .eq('progress_date', today);
    for (final p in progressRows as List) {
      progressByClass[p['class_id'] as String] = Map<String, dynamic>.from(p);
    }
  }

  // This month's CO2 for the whole school
  double co2ThisMonth = 0;
  if (classIds.isNotEmpty) {
    final monthLogs = await client
        .from('daily_logs')
        .select('total_co2_kg')
        .inFilter('class_id', classIds)
        .gte('log_date', monthStart);
    co2ThisMonth = (monthLogs as List).fold(
      0.0,
      (s, r) => s + ((r['total_co2_kg'] as num?)?.toDouble() ?? 0.0),
    );
  }

  // Per-class XP this week to find top class
  Map<String, int> weekXpByClass = {};
  if (classIds.isNotEmpty) {
    final weekAgo = DateTime.now().subtract(const Duration(days: 7)).toIso8601String();
    final xpRows = await client
        .from('xp_events')
        .select('user_id, xp_awarded')
        .gte('created_at', weekAgo);
    // Map user_id → class_id
    final userClassMap = <String, String>{};
    for (final s in studentRows) {
      final uid = s['id'] as String?;
      final cid = s['class_id'] as String?;
      if (uid != null && cid != null) userClassMap[uid] = cid;
    }
    for (final x in xpRows as List) {
      final uid = x['user_id'] as String?;
      final cid = uid != null ? userClassMap[uid] : null;
      if (cid != null && classIds.contains(cid)) {
        weekXpByClass[cid] = (weekXpByClass[cid] ?? 0) + ((x['xp_awarded'] as int?) ?? 0);
      }
    }
  }

  // Build per-class rows sorted by participation rate desc
  final classDataRows = classesList.map((c) {
    final cid = c['id'] as String;
    final progress = progressByClass[cid];
    final checkedIn = (progress?['checked_in_count'] as int?) ?? 0;
    final co2 = (progress?['total_co2_kg'] as num?)?.toDouble() ?? 0.0;
    final teacherId = c['teacher_id'] as String?;
    return PrincipalClassRow(
      classId: cid,
      className: c['name'] as String? ?? '—',
      teacherName: teacherId != null ? (teacherNames[teacherId] ?? '—') : '—',
      totalStudents: studentsByClass[cid] ?? 0,
      checkedInToday: checkedIn,
      co2Today: co2,
    );
  }).toList()
    ..sort((a, b) => b.participationRate.compareTo(a.participationRate));

  final totalCheckedIn =
      classDataRows.fold(0, (s, c) => s + c.checkedInToday);
  final co2Today = classDataRows.fold(0.0, (s, c) => s + c.co2Today);

  // Top class this week by XP
  String topClassName = '—';
  if (weekXpByClass.isNotEmpty) {
    final topEntry = weekXpByClass.entries
        .reduce((a, b) => a.value >= b.value ? a : b);
    topClassName = classesList
        .firstWhere(
          (c) => c['id'] == topEntry.key,
          orElse: () => {'name': '—'},
        )['name'] as String? ?? '—';
  }

  return PrincipalDashboardData(
    totalClasses: classesList.length,
    totalStudents: totalStudents,
    checkedInToday: totalCheckedIn,
    co2Today: co2Today,
    co2ThisMonth: co2ThisMonth,
    classes: classDataRows,
    topClassName: topClassName,
  );
});

String _dateStr(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
