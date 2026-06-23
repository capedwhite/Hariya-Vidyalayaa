import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/user_profile_provider.dart';
import '../../data/video_repository.dart';

// List of teacher's videos — refreshed after add/delete
final teacherVideosProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final profile = await ref.watch(currentUserProfileProvider.future);
  final teacherId = profile?['id'] as String?;
  if (teacherId == null) return [];
  return ref.read(videoRepositoryProvider).fetchVideosForTeacher(teacherId);
});

// Tracks whether a videoId has a published quiz
final videoHasQuizProvider =
    FutureProvider.autoDispose.family<bool, String>((ref, videoId) async {
  return ref.read(videoRepositoryProvider).hasQuizForVideo(videoId);
});

// Notifier that handles add / delete and invalidates the list after each op
class VideoActionsNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> addVideo({
    required String title,
    required String youtubeUrl,
    String? description,
    int? durationSeconds,
    String? category,
  }) async {
    state = const AsyncLoading();
    final profile = await ref.read(currentUserProfileProvider.future);
    final teacherId = profile?['id'] as String? ?? '';
    final schoolId  = profile?['school_id'] as String? ?? '';
    try {
      await ref.read(videoRepositoryProvider).addVideo(
            title:           title,
            youtubeUrl:      youtubeUrl,
            schoolId:        schoolId,
            teacherId:       teacherId,
            description:     description,
            durationSeconds: durationSeconds,
            category:        category,
          );
      ref.invalidate(teacherVideosProvider);
      state = const AsyncData(null);
    } catch (e, s) {
      state = AsyncError(e, s);
      rethrow;
    }
  }

  Future<void> deleteVideo(String videoId) async {
    state = const AsyncLoading();
    try {
      await ref.read(videoRepositoryProvider).deleteVideo(videoId);
      ref.invalidate(teacherVideosProvider);
      state = const AsyncData(null);
    } catch (e, s) {
      state = AsyncError(e, s);
      rethrow;
    }
  }

  Future<void> updateVideo({
    required String videoId,
    required String title,
    required String youtubeUrl,
    String? description,
    String? category,
  }) async {
    state = const AsyncLoading();
    try {
      await ref.read(videoRepositoryProvider).updateVideo(
            videoId:     videoId,
            title:       title,
            youtubeUrl:  youtubeUrl,
            description: description,
            category:    category,
          );
      ref.invalidate(teacherVideosProvider);
      state = const AsyncData(null);
    } catch (e, s) {
      state = AsyncError(e, s);
      rethrow;
    }
  }
}

final videoActionsProvider =
    AsyncNotifierProvider<VideoActionsNotifier, void>(VideoActionsNotifier.new);
