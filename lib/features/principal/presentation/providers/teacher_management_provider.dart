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

/// Updates a teacher's display name and/or class assignment.
/// Routes through the update-teacher edge function (service role) because
/// RLS on user_profiles only allows a user to update their own row.
Future<void> updateTeacherFields(
  String teacherId, {
  String? displayName,
  bool updateClass = false,
  String? newClassId,
}) async {
  final body = <String, dynamic>{'teacher_id': teacherId};
  if (displayName != null) body['display_name'] = displayName;
  // Explicitly include new_class_id (even as null = unassign) when updateClass is true
  if (updateClass) body['new_class_id'] = newClassId;

  final response = await Supabase.instance.client.functions.invoke(
    'update-teacher',
    body: body,
  );
  if (response.status != 200) {
    final data = (response.data as Map?)?.cast<String, dynamic>() ?? {};
    throw Exception(data['error'] ?? 'Failed to update teacher (${response.status})');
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
