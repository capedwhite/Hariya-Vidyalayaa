import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../shared/providers/demo_provider.dart';
import 'gemini_service.dart';

class QuizRepository {
  final SupabaseClient _client;
  final bool _isDemo;

  QuizRepository({required this._client, required this._isDemo});

  /// Inserts teacher-approved questions directly into the quizzes table.
  /// Review is fully client-side; questions are live as soon as they're inserted.
  /// Columns match the actual DB schema — no topic/status/explanation columns exist.
  Future<void> saveDraftQuestions({
    required List<QuizQuestion> questions,
    required String topic,   // kept in signature so caller doesn't break
    required String schoolId,
    required String teacherId,
    String? videoId,
  }) async {
    if (_isDemo) return;
    final rows = questions.map((q) => {
      'school_id':      schoolId,
      'created_by':     teacherId,
      'video_id':       videoId,
      'question_en':    q.editedQuestion,
      'option_a_en':    q.editedOptionA,
      'option_b_en':    q.editedOptionB,
      'option_c_en':    q.editedOptionC,
      'option_d_en':    q.editedOptionD,
      'correct_option': q.editedCorrectOption,
      'xp_reward':      5,
    }).toList();
    await _client.from('quizzes').insert(rows);
  }

  /// No-op — questions are live on insert; there is no status column in the schema.
  Future<void> publishQuestions({
    required String topic,
    required String teacherId,
  }) async {}

  /// No-op — teacher review is fully client-side in QuizCreationState.
  Future<List<Map<String, dynamic>>> fetchPendingQuestions(String teacherId) async {
    return [];
  }

  /// Distinct quiz groups (by video_id) for a school.
  Future<List<Map<String, dynamic>>> fetchPublishedQuizGroups(String schoolId) async {
    if (_isDemo) return _demoGroups;
    final rows = await _client
        .from('quizzes')
        .select('video_id, id')
        .eq('school_id', schoolId);

    final groups = <String, Map<String, dynamic>>{};
    for (final r in rows as List) {
      final videoId = r['video_id'] as String?;
      final key = videoId ?? '__no_video__';
      if (!groups.containsKey(key)) {
        groups[key] = {
          'video_id': videoId,
          'count':    0,
        };
      }
      groups[key]!['count'] = (groups[key]!['count'] as int) + 1;
    }
    return groups.values.toList();
  }

  /// All questions for a school, optionally filtered by video_id.
  Future<List<Map<String, dynamic>>> fetchQuestionsForQuiz({
    required String schoolId,
    String? topic,    // ignored — no topic column in schema
    String? videoId,
  }) async {
    if (_isDemo) return _demoQuestions;
    var query = _client
        .from('quizzes')
        .select()
        .eq('school_id', schoolId);
    if (videoId != null) {
      query = query.eq('video_id', videoId);
    }
    final rows = await query.order('created_at', ascending: true);
    return List<Map<String, dynamic>>.from(rows);
  }

  /// Student's existing attempts for a set of quiz question IDs.
  Future<Map<String, Map<String, dynamic>>> fetchAttempts({
    required String userId,
    required List<String> quizIds,
  }) async {
    if (_isDemo) return {};
    if (quizIds.isEmpty) return {};
    final rows = await _client
        .from('quiz_attempts')
        .select()
        .eq('user_id', userId)
        .inFilter('quiz_id', quizIds);
    return {
      for (final r in rows as List)
        r['quiz_id'] as String: Map<String, dynamic>.from(r)
    };
  }

  /// Saves a quiz attempt and awards XP.
  Future<void> submitAttempt({
    required String userId,
    required String quizId,
    required String selected,
    required bool isCorrect,
    required int xpAwarded,
  }) async {
    if (_isDemo) return;
    await _client.from('quiz_attempts').upsert({
      'user_id':         userId,
      'quiz_id':         quizId,
      'selected_option': selected,
      'is_correct':      isCorrect,
      'xp_awarded':      xpAwarded,
    }, onConflict: 'user_id,quiz_id');
  }

  static const _demoGroups = [
    {'topic': 'Carbon Footprint Basics', 'video_id': null, 'count': 5},
    {'topic': 'Green Transport',         'video_id': null, 'count': 4},
  ];

  static const _demoQuestions = [
    {
      'id': 'dq1', 'topic': 'Carbon Footprint Basics',
      'question_en': 'What is the main greenhouse gas produced by burning fossil fuels?',
      'option_a_en': 'Oxygen', 'option_b_en': 'Carbon Dioxide',
      'option_c_en': 'Nitrogen', 'option_d_en': 'Hydrogen',
      'correct_option': 'b', 'explanation': 'Burning fossil fuels releases CO₂.',
      'xp_reward': 5,
    },
  ];
}

final quizRepositoryProvider = Provider<QuizRepository>((ref) {
  final isDemo = ref.watch(demoModeProvider);
  return QuizRepository(
    client: Supabase.instance.client,
    isDemo: isDemo,
  );
});
