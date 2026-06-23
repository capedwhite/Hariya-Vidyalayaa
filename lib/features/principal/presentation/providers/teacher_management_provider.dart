import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ── Models ────────────────────────────────────────────────────────────────────

class TeacherInfo {
  final String id;
  final String displayName;
  final String username;
  final String? classId;
  final String? className;
  final String? classCode;

  const TeacherInfo({
    required this.id,
    required this.displayName,
    required this.username,
    this.classId,
    this.className,
    this.classCode,
  });
}

class ClassInfo {
  final String id;
  final String name;
  final String classCode;
  final String? teacherId;

  const ClassInfo({
    required this.id,
    required this.name,
    required this.classCode,
    this.teacherId,
  });
}

// ── Providers ─────────────────────────────────────────────────────────────────

/// All teachers in a school, each joined with their assigned class.
final schoolTeachersProvider =
    FutureProvider.autoDispose.family<List<TeacherInfo>, String>(
  (ref, schoolId) async {
    final supabase = Supabase.instance.client;

    final rawTeachers = await supabase
        .from('user_profiles')
        .select('id, username, display_name, class_id')
        .eq('school_id', schoolId)
        .eq('role', 'teacher')
        .order('display_name');

    final teacherRows = (rawTeachers as List).cast<Map<String, dynamic>>();
    if (teacherRows.isEmpty) return [];

    final rawClasses = await supabase
        .from('classes')
        .select('id, name, class_code')
        .eq('school_id', schoolId);

    final classMap = <String, Map<String, dynamic>>{};
    for (final c in (rawClasses as List)) {
      final row = Map<String, dynamic>.from(c as Map);
      classMap[row['id'] as String] = row;
    }

    return teacherRows.map((t) {
      final classId = t['class_id'] as String?;
      final classData = classId != null ? classMap[classId] : null;
      return TeacherInfo(
        id: t['id'] as String,
        username: t['username'] as String,
        displayName: t['display_name'] as String? ?? t['username'] as String,
        classId: classId,
        className: classData?['name'] as String?,
        classCode: classData?['class_code'] as String?,
      );
    }).toList();
  },
);

/// All classes in a school (used for dropdowns).
final schoolClassesProvider =
    FutureProvider.autoDispose.family<List<ClassInfo>, String>(
  (ref, schoolId) async {
    final supabase = Supabase.instance.client;

    final rawClasses = await supabase
        .from('classes')
        .select('id, name, class_code, teacher_id')
        .eq('school_id', schoolId)
        .order('name');

    return (rawClasses as List).map((c) {
      final row = Map<String, dynamic>.from(c as Map);
      return ClassInfo(
        id: row['id'] as String,
        name: row['name'] as String,
        classCode: row['class_code'] as String,
        teacherId: row['teacher_id'] as String?,
      );
    }).toList();
  },
);

// ── Mutation helpers ──────────────────────────────────────────────────────────

Future<void> updateTeacherDisplayName(
  String teacherId,
  String displayName,
) async {
  await Supabase.instance.client
      .from('user_profiles')
      .update({'display_name': displayName}).eq('id', teacherId);
}

/// Reassigns [teacherId] from [oldClassId] to [newClassId] (or unassigns if null).
/// Keeps classes.teacher_id and user_profiles.class_id consistent.
Future<void> reassignTeacher(
  String teacherId,
  String? oldClassId,
  String? newClassId,
) async {
  final db = Supabase.instance.client;

  if (oldClassId != null) {
    await db
        .from('classes')
        .update({'teacher_id': null}).eq('id', oldClassId);
  }

  if (newClassId != null) {
    // If the target class already has a different teacher, unlink them first.
    final existing = await db
        .from('classes')
        .select('teacher_id')
        .eq('id', newClassId)
        .maybeSingle();
    final prevTeacherId = existing?['teacher_id'] as String?;
    if (prevTeacherId != null && prevTeacherId != teacherId) {
      await db
          .from('user_profiles')
          .update({'class_id': null}).eq('id', prevTeacherId);
    }

    await Future.wait([
      db
          .from('classes')
          .update({'teacher_id': teacherId}).eq('id', newClassId),
      db
          .from('user_profiles')
          .update({'class_id': newClassId}).eq('id', teacherId),
    ]);
  } else {
    await db
        .from('user_profiles')
        .update({'class_id': null}).eq('id', teacherId);
  }
}

/// Deletes a teacher via the delete-teacher edge function.
/// The DB cascade handles user_profiles and sets classes.teacher_id → NULL.
Future<void> deleteTeacher(String teacherId) async {
  final response = await Supabase.instance.client.functions.invoke(
    'delete-teacher',
    body: {'teacher_id': teacherId},
  );
  if (response.status != 200) {
    final data = (response.data as Map?)?.cast<String, dynamic>() ?? {};
    throw Exception(data['error'] ?? 'Failed to delete teacher (${response.status})');
  }
}
