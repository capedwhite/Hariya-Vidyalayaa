import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../shared/providers/demo_provider.dart';

class VideoRepository {
  final SupabaseClient _client;
  final bool _isDemo;

  VideoRepository({required this._client, required this._isDemo});

  Future<List<Map<String, dynamic>>> fetchVideosForTeacher(String teacherId) async {
    if (_isDemo) return _demoVideos;
    final rows = await _client
        .from('videos')
        .select('id, title_en, video_url, is_published, created_at')
        .eq('uploaded_by', teacherId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<bool> hasQuizForVideo(String videoId) async {
    if (_isDemo) return false;
    final rows = await _client
        .from('quizzes')
        .select('id')
        .eq('video_id', videoId)
        .eq('status', 'published')
        .limit(1);
    return (rows as List).isNotEmpty;
  }

  Future<String> addVideo({
    required String title,
    required String youtubeUrl,
    required String schoolId,
    required String teacherId,
  }) async {
    if (_isDemo) return 'demo-video-id';
    final row = await _client.from('videos').insert({
      'title_en':    title,
      'video_url':   youtubeUrl,
      'school_id':   schoolId,
      'uploaded_by': teacherId,
      'is_published': true,
      'xp_reward':   20,
    }).select('id').single();
    return row['id'] as String;
  }

  Future<void> deleteVideo(String videoId) async {
    if (_isDemo) return;
    await _client.from('videos').delete().eq('id', videoId);
  }

  static const _demoVideos = <Map<String, dynamic>>[
    {'id': 'demo-v1', 'title_en': 'Understanding Carbon Footprint', 'video_url': 'https://youtu.be/demo1', 'is_published': true, 'created_at': '2026-06-01'},
    {'id': 'demo-v2', 'title_en': 'Green Transport in Nepal',        'video_url': 'https://youtu.be/demo2', 'is_published': true, 'created_at': '2026-06-05'},
  ];
}

final videoRepositoryProvider = Provider<VideoRepository>((ref) {
  final isDemo = ref.watch(demoModeProvider);
  return VideoRepository(
    client: Supabase.instance.client,
    isDemo: isDemo,
  );
});
