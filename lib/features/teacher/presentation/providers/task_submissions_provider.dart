import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../shared/providers/user_profile_provider.dart';

// ── Pending submissions list ──────────────────────────────────────────────────

/// All pending task_submissions for the current teacher's class.
final pendingTasksProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final profile = await ref.watch(currentUserProfileProvider.future);
  final classId = profile?['class_id'] as String? ?? '';
  if (classId.isEmpty) return [];

  final rows = await Supabase.instance.client
      .from('task_submissions')
      .select('id, user_id, task_description, submitted_at')
      .eq('class_id', classId)
      .eq('status', 'pending')
      .order('submitted_at', ascending: true);

  final submissions = List<Map<String, dynamic>>.from(rows as List);

  // Enrich with student usernames
  if (submissions.isEmpty) return submissions;

  final userIds = submissions
      .map((s) => s['user_id'] as String)
      .toSet()
      .toList();

  final profiles = await Supabase.instance.client
      .from('user_profiles')
      .select('id, username, display_name')
      .inFilter('id', userIds);

  final profileMap = {
    for (final p in profiles as List)
      p['id'] as String: p as Map<String, dynamic>,
  };

  return submissions.map((s) {
    final p = profileMap[s['user_id'] as String];
    return {
      ...s,
      'username':     p?['username']     ?? 'Unknown',
      'display_name': p?['display_name'] ?? p?['username'] ?? 'Unknown',
    };
  }).toList();
});

// ── Approve / Reject notifier ─────────────────────────────────────────────────

class TaskVerificationNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> approve({
    required String submissionId,
    required String studentUserId,
    required int xpReward,
  }) async {
    final profile  = await ref.read(currentUserProfileProvider.future);
    final verifier = profile?['id'] as String? ?? '';

    await Supabase.instance.client.from('task_submissions').update({
      'status':      'approved',
      'verified_by': verifier,
      'verified_at': DateTime.now().toIso8601String(),
      'xp_awarded':  xpReward,
    }).eq('id', submissionId);

    // Atomic XP increment for the student
    await Supabase.instance.client.rpc('increment_user_xp', params: {
      'p_user_id': studentUserId,
      'p_amount':  xpReward,
    });

    // Log XP event
    await Supabase.instance.client.from('xp_events').insert({
      'user_id':      studentUserId,
      'source':       'task_verified',
      'xp_awarded':   xpReward,
      'reference_id': submissionId,
    });

    ref.invalidate(pendingTasksProvider);
  }

  Future<void> reject({required String submissionId}) async {
    final profile  = await ref.read(currentUserProfileProvider.future);
    final verifier = profile?['id'] as String? ?? '';

    await Supabase.instance.client.from('task_submissions').update({
      'status':      'rejected',
      'verified_by': verifier,
      'verified_at': DateTime.now().toIso8601String(),
      'xp_awarded':  0,
    }).eq('id', submissionId);

    ref.invalidate(pendingTasksProvider);
  }
}

final taskVerificationProvider =
    AsyncNotifierProvider<TaskVerificationNotifier, void>(
  TaskVerificationNotifier.new,
);

// ── Pending count (for badge on nav) ─────────────────────────────────────────

final pendingTaskCountProvider = Provider.autoDispose<int>((ref) {
  final asyncList = ref.watch(pendingTasksProvider);
  return asyncList.when(data: (l) => l.length, loading: () => 0, error: (_, _) => 0);
});
