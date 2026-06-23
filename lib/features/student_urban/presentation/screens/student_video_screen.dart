import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../../../core/app_theme.dart';
import '../../../../shared/providers/user_profile_provider.dart';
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

  String get _videoId  => widget.video['id']              as String? ?? '';
  String get _title    => widget.video['title_en']         as String? ?? 'Video';
  String get _url      => widget.video['video_url']        as String? ?? '';
  int    get _xpReward => widget.video['xp_reward']        as int?    ?? 20;
  String get _desc     => widget.video['description_en']   as String? ?? '';
  int?   get _durSec   => widget.video['duration_seconds'] as int?;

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
          _markWatched();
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

  Future<void> _markWatched() async {
    if (_marking || _finished) return;
    setState(() => _marking = true);
    try {
      final awarded = await ref
          .read(markVideoWatchedProvider.notifier)
          .markWatched(videoId: _videoId, xpReward: _xpReward);
      if (!mounted) return;
      setState(() {
        _marking  = false;
        _finished = true;
      });
      await _showCompletionDialog(xpAwarded: awarded ? _xpReward : null);
    } catch (e) {
      if (!mounted) return;
      setState(() => _marking = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _showCompletionDialog({required int? xpAwarded}) async {
    final profile   = await ref.read(currentUserProfileProvider.future);
    final totalXp   = profile?['total_xp'] as int? ?? 0;
    final nextLevel = _nextLevelName(totalXp);
    final progress  = _progressToNext(totalXp);
    final xpForNext = _xpForNextLevel(totalXp);
    if (!mounted) return;
    await showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.75),
      transitionDuration: const Duration(milliseconds: 350),
      transitionBuilder: (_, anim, _, child) => FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween(begin: 0.92, end: 1.0)
              .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutBack)),
          child: child,
        ),
      ),
      pageBuilder: (ctx, _, _) => _CompletionDialog(
        xpAwarded:      xpAwarded,
        totalXp:        totalXp,
        nextLevel:      nextLevel,
        progress:       progress,
        xpForNext:      xpForNext,
        onKeepLearning: () {
          Navigator.of(ctx).pop();
          if (mounted) context.pop();
        },
        onKeepItUp: () => Navigator.of(ctx).pop(),
      ),
    );
  }

  static String _nextLevelName(int xp) {
    if (xp >= 700)  return 'Legend';
    if (xp >= 300)  return 'Climate Champion';
    if (xp >= 100)  return 'Green Guardian';
    return 'Eco Explorer';
  }

  static double _progressToNext(int xp) {
    if (xp >= 1500) return 1.0;
    if (xp >= 700)  return (xp - 700)  / (1500 - 700);
    if (xp >= 300)  return (xp - 300)  / (700  - 300);
    if (xp >= 100)  return (xp - 100)  / (300  - 100);
    return xp / 100.0;
  }

  static int _xpForNextLevel(int xp) {
    if (xp >= 1500) return 0;
    if (xp >= 700)  return 1500 - xp;
    if (xp >= 300)  return 700  - xp;
    if (xp >= 100)  return 300  - xp;
    return 100 - xp;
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
                    color: AppTheme.bgMint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded,
                          color: AppTheme.gold, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '+$_xpReward XP',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primary,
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
            // ── Already watched — XP blocked ──────────────────────────────────
            if (alreadyWatched && !_finished) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.bgMint,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.borderMint),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppTheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check_rounded,
                          color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'XP Already Earned',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primary,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'You already earned XP for this video. You can rewatch but no new XP is awarded.',
                            style: TextStyle(
                                fontSize: 11,
                                color: AppTheme.textMuted,
                                height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              // ── Normal CTA button ─────────────────────────────────────────────
              SizedBox(
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: (_marking || _finished) ? null : _markWatched,
                  icon: _marking
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : Icon(
                          _finished
                              ? Icons.check_circle_rounded
                              : Icons.done_all_rounded,
                          size: 20,
                        ),
                  label: Text(
                    _finished
                        ? 'XP Earned!'
                        : 'I Already Watched It  (+$_xpReward XP)',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _finished ? AppTheme.emerald : AppTheme.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        _finished ? AppTheme.emerald : AppTheme.gray200,
                    disabledForegroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ],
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

// ── Completion Dialog ─────────────────────────────────────────────────────────

class _CompletionDialog extends StatelessWidget {
  final int? xpAwarded;
  final int totalXp;
  final String nextLevel;
  final double progress;
  final int xpForNext;
  final VoidCallback onKeepLearning;
  final VoidCallback onKeepItUp;

  const _CompletionDialog({
    required this.xpAwarded,
    required this.totalXp,
    required this.nextLevel,
    required this.progress,
    required this.xpForNext,
    required this.onKeepLearning,
    required this.onKeepItUp,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          ..._confetti(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
              child: Column(
                children: [
                  const Text(
                    'Yay, you did it!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'You Completed the Video',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('⭐', style: TextStyle(fontSize: 36)),
                      const SizedBox(width: 8),
                      Text(
                        xpAwarded != null
                            ? '+$xpAwarded XP'
                            : '$totalXp XP total',
                        style: const TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppTheme.borderMint, width: 2),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: const BoxDecoration(
                            color: AppTheme.bgMint,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text('🌍', style: TextStyle(fontSize: 40)),
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Awesome work!',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.primary,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Every small step you take creates a big impact!',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.primary,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.bgMint,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: [
                        Text(
                          xpForNext > 0
                              ? "You're so close to your next level!"
                              : "You've reached the highest level!",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: AppTheme.borderMint, width: 2),
                              ),
                              child: const Center(
                                child:
                                    Text('🏆', style: TextStyle(fontSize: 26)),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        nextLevel,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: AppTheme.primary,
                                        ),
                                      ),
                                      if (xpForNext > 0)
                                        Text(
                                          '$xpForNext XP to go',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppTheme.primaryDark,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(99),
                                    child: LinearProgressIndicator(
                                      value: progress.clamp(0.0, 1.0),
                                      minHeight: 10,
                                      backgroundColor: Colors.white,
                                      valueColor:
                                          const AlwaysStoppedAnimation(
                                              AppTheme.primary),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: OutlinedButton(
                            onPressed: onKeepItUp,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.primary,
                              side: const BorderSide(
                                  color: AppTheme.primary, width: 1.5),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            child: const Text('Keep it up!',
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton(
                      onPressed: onKeepLearning,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18)),
                        elevation: 4,
                        shadowColor:
                            AppTheme.primary.withValues(alpha: 0.35),
                      ),
                      child: const Text(
                        'Keep Learning',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _confetti() {
    const dots = [
      (_ConfettiDot(color: Color(0xFFF87171), size: 10, shape: BoxShape.rectangle), 0.05, 0.08),
      (_ConfettiDot(color: Color(0xFF60A5FA), size: 9,  shape: BoxShape.circle),    0.15, 0.04),
      (_ConfettiDot(color: Color(0xFFFACC15), size: 11, shape: BoxShape.rectangle), 0.82, 0.06),
      (_ConfettiDot(color: Color(0xFFA78BFA), size: 8,  shape: BoxShape.circle),    0.90, 0.12),
      (_ConfettiDot(color: Color(0xFF34D399), size: 9,  shape: BoxShape.rectangle), 0.08, 0.25),
      (_ConfettiDot(color: Color(0xFFF97316), size: 8,  shape: BoxShape.circle),    0.88, 0.30),
      (_ConfettiDot(color: Color(0xFFF87171), size: 10, shape: BoxShape.circle),    0.70, 0.05),
      (_ConfettiDot(color: Color(0xFF60A5FA), size: 8,  shape: BoxShape.rectangle), 0.30, 0.03),
    ];
    return dots
        .map((d) => Positioned(
              left: MediaQueryData.fromView(WidgetsBinding
                          .instance.platformDispatcher.views.first)
                      .size
                      .width *
                  d.$2,
              top: MediaQueryData.fromView(WidgetsBinding
                          .instance.platformDispatcher.views.first)
                      .size
                      .height *
                  d.$3,
              child: Transform.rotate(angle: 0.6, child: d.$1),
            ))
        .toList();
  }
}

class _ConfettiDot extends StatelessWidget {
  final Color color;
  final double size;
  final BoxShape shape;
  const _ConfettiDot(
      {required this.color, required this.size, required this.shape});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: shape),
      );
}
