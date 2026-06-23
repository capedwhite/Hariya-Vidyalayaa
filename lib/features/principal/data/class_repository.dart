import 'dart:math';

import 'package:supabase_flutter/supabase_flutter.dart';

String generateClassCode() {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  final random = Random();
  return List.generate(6, (_) => chars[random.nextInt(chars.length)]).join();
}

/// Looks up a class by [name] + [schoolId]. Creates it with an auto-generated
/// 6-character class code if it doesn't exist yet.
///
/// Returns a record with the class [id] and [created] = true if we just made it.
Future<({String id, bool created, String classCode})> ensureClass(
  SupabaseClient supabase,
  String className,
  String schoolId,
) async {
  // Try to find an existing class first.
  final existing = await supabase
      .from('classes')
      .select('id, class_code')
      .eq('name', className)
      .eq('school_id', schoolId)
      .maybeSingle();

  if (existing != null) {
    return (
      id: existing['id'] as String,
      created: false,
      classCode: existing['class_code'] as String,
    );
  }

  // Generate a unique class code by retrying on collision (extremely rare).
  String code;
  for (;;) {
    code = generateClassCode();
    final taken = await supabase
        .from('classes')
        .select('id')
        .eq('class_code', code)
        .maybeSingle();
    if (taken == null) break;
  }

  final row = await supabase
      .from('classes')
      .insert({
        'name': className,
        'school_id': schoolId,
        'class_code': code,
        'teacher_id': null,
      })
      .select('id')
      .single();

  return (id: row['id'] as String, created: true, classCode: code);
}
