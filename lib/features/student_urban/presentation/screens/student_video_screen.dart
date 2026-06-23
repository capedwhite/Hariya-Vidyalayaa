import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/router/app_router.dart';
import '../providers/content_provider.dart';

class StudentVideoScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> video;
  const StudentVideoScreen({super.key, required this.video});

  @override
  ConsumerState<StudentVideoScreen> createState() => _StudentVideoScreenState();
}

class _StudentVideoScreenState extends ConsumerState<StudentVideoScreen> {
  bool _marking    = false;
  bool _finished   = false;
  bool _embedError = false;   // YouTube returned error 150/152 (embedding disabled)
  YoutubePlayerController? _ytController;
  StreamSubscription<YoutubePlayerValue>? _playerSub;

  String get _videoId => widget.video['id']            as String? ?? '';
  String get _title   => widget.video['title_en']       as String? ?? 'Video';
  String get _url     => widget.video['video_url']      as String? ?? '';
  String get _desc    => widget.video['description_en'] as String? ?? '';
  int?   get _durSec  => widget.video['duration_seconds'] as int?;

  static String? _extractYoutubeId(String url) {
    final short = RegExp(r'youtu\.be/([a-zA-Z0-9_-]+)').firstMatch(url);
    if (short != null) return short.group(1);
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    final v = uri.queryParameters['v'];
    if (v != null && v.isNotEmpty) return v;
    final segs = uri.pathSegments;
    if (segs.length >= 2 && (segs[0] == 'embed' || segs[0] == 'v')) {
      return segs[1];
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    final ytId = _extractYoutubeId(_url);
    if (ytId != null && ytId.isNotEmpty) {
      _ytController = YoutubePlayerController.fromVideoId(
        videoId: ytId,
        autoPlay: false,
        params: const YoutubePlayerParams(
          showFullscreenButton: true,
          enableCaption: false,
          playsInline: true,
          mute: false,
        ),
      );
      _playerSub = _ytController!.stream.listen((value) {
        // Detect YouTube embed errors (101/150/152 = notEmbeddable)
        if (!_embedError && value.error != YoutubeError.none && mounted) {
          setState(() => _embedError = true);
          return;
        }
        if (value.playerState == PlayerState.ended &&
            !_finished && !_marking && mounted) {
          _markWatchedAndGoToQuiz();
        }
      });
    }
  }

  @override
  void dispose() {
    _playerSub?.cancel();
    _ytController?.close();
    super.dispose();
  }

  String _fmt(int? seconds) {
    if (seconds == null) return '';
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return s == 0 ? '$m min' : '$m:${s.toString().padLeft(2, '0')}';
  }

  Future<void> _openYoutube() async {
    final uri = Uri.parse(_url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open YouTube.')),
      );
    }
  }

  Future<void> _markWatchedAndGoToQuiz() async {
    if (_marking) return;
    setState(() => _marking = true);
    try {
      await ref
          .read(markVideoWatchedProvider.notifier)
          .markWatched(videoId: _videoId);
      if (!mounted) return;
      setState(() { _marking = false; _finished = true; });
    } catch (_) {
      if (mounted) setState(() => _marking = false);
    }
    if (!mounted) return;
    context.push(AppRoutes.studentQuiz, extra: {
      'video_id': _videoId,
      'title':    _title,
    });
  }

  // ── Sub-widgets ───────────────────────────────────────────────────────────────

  Widget _buildHeader() => Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 20, 0),
        child: Row(
          children: [
            IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: AppTheme.darkSlate, size: 20),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                _title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.darkSlate,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );

  Widget _buildInfoCard() {
    final duration = _fmt(_durSec);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    _title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.darkSlate,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.bgBlue,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.quiz_rounded,
                          color: AppTheme.infoBlue, size: 16),
                      SizedBox(width: 4),
                      Text(
                        'Quiz',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.infoBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_desc.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                _desc,
                style: const TextStyle(
                    fontSize: 13, color: AppTheme.gray400, height: 1.5),
              ),
            ],
            if (duration.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.access_time_rounded,
                      size: 14, color: AppTheme.gray400),
                  const SizedBox(width: 4),
                  Text(duration,
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.gray400,
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmbedErrorBanner() => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7ED),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFED7AA)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.info_outline_rounded,
                      color: Color(0xFFD97706), size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Video not available in-app',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF92400E),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'This video\'s owner has disabled in-app embedding on YouTube. You can still watch it in the YouTube app and claim XP using the button below.',
                style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF92400E),
                    height: 1.4),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 42,
                child: ElevatedButton.icon(
                  onPressed: _openYoutube,
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: const Text('Open in YouTube app'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD97706),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildCta({required bool alreadyWatched}) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _marking
                    ? null
                    : () {
                        if (alreadyWatched || _finished) {
                          context.push(AppRoutes.studentQuiz, extra: {
                            'video_id': _videoId,
                            'title':    _title,
                          });
                        } else {
                          _markWatchedAndGoToQuiz();
                        }
                      },
                icon: _marking
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.quiz_rounded, size: 20),
                label: Text(
                  _marking ? 'Saving...' : 'Take the Quiz to earn XP',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                onPressed: _openYoutube,
                icon: const Icon(Icons.open_in_new_rounded, size: 14),
                label: const Text('Open in YouTube app'),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.textMuted,
                  textStyle: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ],
        ),
      );

  // ── Build ─────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final ctrl = _ytController;
    final completedIds = ref.watch(completedVideoIdsProvider).valueOrNull ?? {};
    final alreadyWatched = completedIds.contains(_videoId);

    // No parseable YouTube URL — simple fallback
    if (ctrl == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF4FBF8),
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: GestureDetector(
                    onTap: _openYoutube,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        height: 210,
                        color: AppTheme.darkSlate,
                        child: const Center(
                          child: Icon(Icons.play_circle_rounded,
                              color: Colors.white54, size: 64),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: _buildInfoCard()),
              SliverToBoxAdapter(
                  child: _buildCta(alreadyWatched: alreadyWatched)),
            ],
          ),
        ),
      );
    }

    // In-app YouTube player
    return YoutubePlayerScaffold(
      controller: ctrl,
      builder: (ctx, player) => Scaffold(
        backgroundColor: const Color(0xFFF4FBF8),
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              // Show player OR embed-error banner
              if (_embedError)
                SliverToBoxAdapter(child: _buildEmbedErrorBanner())
              else
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: player,
                    ),
                  ),
                ),
              SliverToBoxAdapter(child: _buildInfoCard()),
              SliverToBoxAdapter(
                  child: _buildCta(alreadyWatched: alreadyWatched)),
            ],
          ),
        ),
      ),
    );
  }
}
