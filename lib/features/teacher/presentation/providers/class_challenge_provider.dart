import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../shared/providers/user_profile_provider.dart';
import '../../data/class_challenge_repository.dart';

// Active challenges for teacher's class
final teacherChallengesProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final profile = await ref.watch(currentUserProfileProvider.future);
  final classId = profile?['class_id'] as String? ?? '';
  if (classId.isEmpty) return [];
  return ref
      .read(classChallengeRepositoryProvider)
      .fetchChallengesForClass(classId);
});

// Submissions for a challenge — used by teacher to view who submitted + photos.
// Uses the get_challenge_submissions SECURITY DEFINER RPC so RLS doesn't block.
final challengeSubmissionsForTeacherProvider =
    FutureProvider.autoDispose.family<List<Map<String, dynamic>>, String>(
        (ref, challengeId) async {
  final client = Supabase.instance.client;
  try {
    final rows = await client.rpc('get_challenge_submissions',
        params: {'p_challenge_id': challengeId});
    return List<Map<String, dynamic>>.from(rows as List);
  } catch (_) {
    final rows = await client
        .from('task_submissions')
        .select('id, user_id, task_description, proof_url, submitted_at')
        .eq('challenge_id', challengeId)
        .order('submitted_at', ascending: true);
    return List<Map<String, dynamic>>.from(rows as List);
  }
});

// Notifier: create / deactivate challenges
class ChallengeActionsNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> createChallenge({
    required String type,
    required String title,
    String? description,
    int xpReward = 50,
    DateTime? weekStart,
    DateTime? weekEnd,
  }) async {
    state = const AsyncLoading();
    try {
      final profile  = await ref.read(currentUserProfileProvider.future);
      final classId  = profile?['class_id']  as String? ?? '';
      final teacherId = profile?['id']        as String? ?? '';
      await ref.read(classChallengeRepositoryProvider).createChallenge(
            classId:     classId,
            teacherId:   teacherId,
            type:        type,
            title:       title,
            description: description,
            xpReward:    xpReward,
            weekStart:   weekStart,
            weekEnd:     weekEnd,
          );
      ref.invalidate(teacherChallengesProvider);
      state = const AsyncData(null);
    } catch (e, s) {
      state = AsyncError(e, s);
      rethrow;
    }
  }

  Future<void> deactivate(String challengeId) async {
    state = const AsyncLoading();
    try {
      await ref
          .read(classChallengeRepositoryProvider)
          .deactivateChallenge(challengeId);
      ref.invalidate(teacherChallengesProvider);
      state = const AsyncData(null);
    } catch (e, s) {
      state = AsyncError(e, s);
      rethrow;
    }
  }
}

final challengeActionsProvider =
    AsyncNotifierProvider<ChallengeActionsNotifier, void>(
  ChallengeActionsNotifier.new,
);
