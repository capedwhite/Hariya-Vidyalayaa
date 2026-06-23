import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../shared/providers/user_profile_provider.dart';

// ── Videos ────────────────────────────────────────────────────────────────────

final studentVideosProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final profile  = await ref.watch(currentUserProfileProvider.future);
  final schoolId = profile?['school_id'] as String?;
  if (schoolId == null) return [];

  final rows = await Supabase.instance.client
      .from('videos')
      .select('id, title_en, description_en, thumbnail_url, video_url, xp_reward, duration_seconds, category, created_at')
      .eq('school_id', schoolId)
      .eq('is_published', true)
      .order('created_at', ascending: false);

  return List<Map<String, dynamic>>.from(rows);
});

/// Returns the set of video IDs the current student has already completed.
final completedVideoIdsProvider =
    FutureProvider.autoDispose<Set<String>>((ref) async {
  final profile = await ref.watch(currentUserProfileProvider.future);
  final userId  = profile?['id'] as String?;
  if (userId == null) return {};

  final rows = await Supabase.instance.client
      .from('content_completions')
      .select('video_id')
      .eq('user_id', userId);

  return {
    for (final r in rows as List) r['video_id'] as String,
  };
});

// ── Quizzes ───────────────────────────────────────────────────────────────────

/// Quiz groups (distinct by video_id) for the student's school.
/// Each group includes the video title so the UI has a label to display.
final studentQuizGroupsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final profile  = await ref.watch(currentUserProfileProvider.future);
  final schoolId = profile?['school_id'] as String?;
  if (schoolId == null) return [];

  final rows = await Supabase.instance.client
      .from('quizzes')
      .select('video_id, id')
      .eq('school_id', schoolId);

  // Group by video_id
  final groups = <String, Map<String, dynamic>>{};
  for (final r in rows as List) {
    final videoId = r['video_id'] as String?;
    final key = videoId ?? '__general__';
    if (!groups.containsKey(key)) {
      groups[key] = {
        'video_id': videoId,
        'title':    'General Quiz',
        'count':    0,
      };
    }
    groups[key]!['count'] = (groups[key]!['count'] as int) + 1;
  }

  // Fetch video titles for groups that have a video_id
  final videoIds = groups.values
      .map((g) => g['video_id'] as String?)
      .where((id) => id != null)
      .cast<String>()
      .toList();

  if (videoIds.isNotEmpty) {
    final videoRows = await Supabase.instance.client
        .from('videos')
        .select('id, title_en')
        .inFilter('id', videoIds);

    final titleMap = <String, String>{
      for (final v in videoRows as List)
        v['id'] as String: v['title_en'] as String? ?? 'Video Quiz',
    };

    for (final g in groups.values) {
      final vid = g['video_id'] as String?;
      if (vid != null) g['title'] = titleMap[vid] ?? 'Video Quiz';
    }
  }

  return groups.values.toList();
});

/// All attempts for the current student as a set of quiz_ids already answered.
final myQuizAttemptsProvider =
    FutureProvider.autoDispose<Map<String, bool>>((ref) async {
  final profile = await ref.watch(currentUserProfileProvider.future);
  final userId  = profile?['id'] as String?;
  if (userId == null) return {};

  final rows = await Supabase.instance.client
      .from('quiz_attempts')
      .select('quiz_id, is_correct')
      .eq('user_id', userId);

  return {
    for (final r in rows as List)
      r['quiz_id'] as String: r['is_correct'] as bool,
  };
});

// ── Mark video watched ────────────────────────────────────────────────────────

class MarkVideoWatchedNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> markWatched({required String videoId}) async {
    final profile = await ref.read(currentUserProfileProvider.future);
    final userId  = profile?['id'] as String? ?? '';

    // Check if already completed — idempotent
    final existing = await Supabase.instance.client
        .from('content_completions')
        .select('id')
        .eq('user_id', userId)
        .eq('video_id', videoId)
        .limit(1);
    if ((existing as List).isNotEmpty) return false; // already marked

    await Supabase.instance.client.from('content_completions').insert({
      'user_id':  userId,
      'video_id': videoId,
    });

    // XP is awarded through quiz completion, not video watching
    ref.invalidate(completedVideoIdsProvider);
    return true;
  }
}

final markVideoWatchedProvider =
    AsyncNotifierProvider<MarkVideoWatchedNotifier, void>(
  MarkVideoWatchedNotifier.new,
);
