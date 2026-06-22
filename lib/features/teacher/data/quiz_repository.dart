import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../shared/providers/demo_provider.dart';
import 'gemini_service.dart';

class QuizRepository {
  final SupabaseClient _client;
  final bool _isDemo;

  QuizRepository({required this._client, required this._isDemo});

  /// Saves AI-generated questions with status = 'pending_review'.
  Future<void> saveDraftQuestions({
    required List<QuizQuestion> questions,
    required String topic,
    required String schoolId,
    required String teacherId,
    String? videoId,
  }) async {
    if (_isDemo) return;
    final rows = questions.map((q) => {
      'school_id':      schoolId,
      'created_by':     teacherId,
      'topic':          topic,
      'video_id':       videoId,
      'question_en':    q.editedQuestion,
      'option_a_en':    q.editedOptionA,
      'option_b_en':    q.editedOptionB,
      'option_c_en':    q.editedOptionC,
      'option_d_en':    q.editedOptionD,
      'correct_option': q.editedCorrectOption,
      'explanation':    q.explanation,
      'status':         'pending_review',
      'xp_reward':      5,
    }).toList();
    await _client.from('quizzes').insert(rows);
  }

  /// Updates a single question's status (approved / rejected).
  Future<void> updateQuestionStatus(String quizId, String status) async {
    if (_isDemo) return;
    await _client.from('quizzes').update({'status': status}).eq('id', quizId);
  }

  /// Publishes all pending_review questions for a topic+teacher.
  /// saveDraftQuestions writes 'pending_review'; teacher reviews locally
  /// then hits Publish — this flips them directly to 'published'.
  Future<void> publishQuestions({
    required String topic,
    required String teacherId,
  }) async {
    if (_isDemo) return;
    await _client
        .from('quizzes')
        .update({'status': 'published'})
        .eq('topic', topic)
        .eq('created_by', teacherId)
        .eq('status', 'pending_review');
  }

  /// Fetches pending-review questions for the teacher (grouped by topic).
  Future<List<Map<String, dynamic>>> fetchPendingQuestions(String teacherId) async {
    if (_isDemo) return [];
    final rows = await _client
        .from('quizzes')
        .select()
        .eq('created_by', teacherId)
        .eq('status', 'pending_review')
        .order('created_at', ascending: true);
    return List<Map<String, dynamic>>.from(rows);
  }

  /// Distinct quiz groups (topic + video) with published questions for a school.
  Future<List<Map<String, dynamic>>> fetchPublishedQuizGroups(String schoolId) async {
    if (_isDemo) return _demoGroups;
    // Fetch all published questions, then group client-side
    final rows = await _client
        .from('quizzes')
        .select('topic, video_id, id')
        .eq('school_id', schoolId)
        .eq('status', 'published');

    final groups = <String, Map<String, dynamic>>{};
    for (final r in rows as List) {
      final key = '${r['topic']}||${r['video_id'] ?? ''}';
      if (!groups.containsKey(key)) {
        groups[key] = {
          'topic':    r['topic'],
          'video_id': r['video_id'],
          'count':    0,
        };
      }
      groups[key]!['count'] = (groups[key]!['count'] as int) + 1;
    }
    return groups.values.toList();
  }

  /// All published questions for a specific topic (and optional video).
  Future<List<Map<String, dynamic>>> fetchQuestionsForQuiz({
    required String schoolId,
    required String topic,
    String? videoId,
  }) async {
    if (_isDemo) return _demoQuestions;
    var query = _client
        .from('quizzes')
        .select()
        .eq('school_id', schoolId)
        .eq('topic', topic)
        .eq('status', 'published');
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
