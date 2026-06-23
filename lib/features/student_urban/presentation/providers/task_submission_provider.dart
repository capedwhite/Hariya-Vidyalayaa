import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/user_profile_provider.dart';
import '../../data/task_submission_repository.dart';

// Submissions for a challenge (position 0 = first submitter = top 3)
final challengeSubmissionsProvider = FutureProvider.autoDispose
    .family<List<Map<String, dynamic>>, String>((ref, challengeId) async {
  return ref.read(taskSubmissionRepositoryProvider).fetchSubmissions(challengeId);
});

// Whether the current user already submitted for a challenge
final hasSubmittedProvider = FutureProvider.autoDispose
    .family<bool, String>((ref, challengeId) async {
  final profile = await ref.watch(currentUserProfileProvider.future);
  final userId  = profile?['id'] as String? ?? '';
  if (userId.isEmpty) return false;
  return ref.read(taskSubmissionRepositoryProvider).hasSubmitted(userId, challengeId);
});

// Notifier that runs the upload + insert + XP award
class SubmitProofNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  // Returns true if the student landed in the top 3 (bonus XP applied)
  Future<bool> submit({
    required String challengeId,
    required String classId,
    required String description,
    File? imageFile,
    required int xpReward,
  }) async {
    state = const AsyncLoading();
    try {
      final profile   = await ref.read(currentUserProfileProvider.future);
      final userId    = profile?['id'] as String? ?? '';
      final isTopThree = await ref
          .read(taskSubmissionRepositoryProvider)
          .submitProof(
            userId:      userId,
            classId:     classId,
            challengeId: challengeId,
            description: description,
            imageFile:   imageFile,
            xpReward:    xpReward,
          );
      state = const AsyncData(null);
      // Refresh submission data for this challenge
      ref.invalidate(challengeSubmissionsProvider(challengeId));
      ref.invalidate(hasSubmittedProvider(challengeId));
      return isTopThree;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}

final submitProofProvider =
    AsyncNotifierProvider<SubmitProofNotifier, void>(SubmitProofNotifier.new);
