import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ClassChallengeRepository {
  final _client = Supabase.instance.client;

  Future<void> createChallenge({
    required String classId,
    required String teacherId,
    required String type,
    required String title,
    String? description,
    int xpReward = 50,
    DateTime? weekStart,
    DateTime? weekEnd,
  }) async {
    final weekStartStr = weekStart != null ? _dateStr(weekStart) : null;
    final weekEndStr   = weekEnd   != null ? _dateStr(weekEnd)   : null;
    await _client.from('class_challenges').insert({
      'class_id':        classId,
      'teacher_id':      teacherId,
      'type':            type,
      'title':           title,
      'description':     ?description,
      'xp_reward':       xpReward,
      'week_start_date': ?weekStartStr,
      'week_end_date':   ?weekEndStr,
    });
  }

  Future<void> deactivateChallenge(String challengeId) async {
    await _client
        .from('class_challenges')
        .update({'is_active': false})
        .eq('id', challengeId);
  }

  Future<List<Map<String, dynamic>>> fetchChallengesForClass(
      String classId) async {
    final rows = await _client
        .from('class_challenges')
        .select()
        .eq('class_id', classId)
        .eq('is_active', true)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> fetchParticipants(
      String challengeId) async {
    try {
      final rows = await _client.rpc('get_challenge_participants',
          params: {'p_challenge_id': challengeId});
      return List<Map<String, dynamic>>.from(rows as List);
    } catch (_) {
      final rows = await _client
          .from('challenge_participants')
          .select('student_id, started_at, completed')
          .eq('challenge_id', challengeId);
      return List<Map<String, dynamic>>.from(rows as List);
    }
  }

  // Student: active challenges via SECURITY DEFINER RPC (bypasses RLS)
  Future<List<Map<String, dynamic>>> fetchChallengesForStudent(
      String classId) async {
    try {
      final rows = await _client
          .rpc('get_class_challenges', params: {'p_class_id': classId});
      return List<Map<String, dynamic>>.from(rows as List);
    } catch (_) {
      final rows = await _client
          .from('class_challenges')
          .select(
              'id, type, title, description, xp_reward, week_start_date, week_end_date, is_active, created_at')
          .eq('class_id', classId)
          .eq('is_active', true)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(rows as List);
    }
  }

  Future<Set<String>> myEnrolledChallengeIds(String studentId) async {
    final rows = await _client
        .from('challenge_participants')
        .select('challenge_id')
        .eq('student_id', studentId);
    return {for (final r in rows as List) r['challenge_id'] as String};
  }

  Future<void> enroll(String challengeId, String studentId) async {
    await _client.from('challenge_participants').upsert({
      'challenge_id': challengeId,
      'student_id':   studentId,
    });
  }

  static String _dateStr(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

final classChallengeRepositoryProvider =
    Provider<ClassChallengeRepository>((_) => ClassChallengeRepository());
