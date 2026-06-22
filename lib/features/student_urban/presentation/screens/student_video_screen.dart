import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_theme.dart';
import '../providers/content_provider.dart';

class StudentVideoScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> video;
  const StudentVideoScreen({super.key, required this.video});

  @override
  ConsumerState<StudentVideoScreen> createState() => _StudentVideoScreenState();
}

class _StudentVideoScreenState extends ConsumerState<StudentVideoScreen> {
  bool _marking = false;
  bool _xpShown = false;
  int? _xpAwarded;

  String get _videoId => widget.video['id'] as String? ?? '';
  String get _title   => widget.video['title_en'] as String? ?? 'Video';
  String get _url     => widget.video['video_url'] as String? ?? '';
  int    get _xpReward => widget.video['xp_reward'] as int? ?? 20;

  Future<void> _markWatched() async {
    if (_marking) return;
    setState(() => _marking = true);
    try {
      final awarded = await ref
          .read(markVideoWatchedProvider.notifier)
          .markWatched(videoId: _videoId, xpReward: _xpReward);
      if (!mounted) return;
      setState(() {
        _marking   = false;
        _xpShown   = true;
        _xpAwarded = awarded ? _xpReward : null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _marking = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF8),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Back + title bar
            SliverToBoxAdapter(
              child: Padding(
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
              ),
            ),

            // Thumbnail / video area
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    height: 200,
                    color: AppTheme.bgTint2,
                    child: const Center(
                      child: Icon(Icons.play_circle_rounded,
                          color: AppTheme.primary, size: 64),
                    ),
                  ),
                ),
              ),
            ),

            // XP toast (inline when earned)
            if (_xpShown)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: AnimatedOpacity(
                    opacity: _xpShown ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 400),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppTheme.bgMint,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.borderMint, width: 2),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              color: AppTheme.gold, size: 28),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _xpAwarded != null
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '+$_xpAwarded XP Earned!',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: AppTheme.darkSlate,
                                        ),
                                      ),
                                      Text(
                                        'Great job watching this video',
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.gray400),
                                      ),
                                    ],
                                  )
                                : const Text(
                                    'You already earned XP for this video',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.darkSlate,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            // URL display + copy
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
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
                      const Text(
                        'Watch on YouTube',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.darkSlate,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Copy the link below and open it in your browser or YouTube app.',
                        style: TextStyle(fontSize: 12, color: AppTheme.gray400),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.borderLight),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.link_rounded,
                                color: AppTheme.primary, size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _url,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.infoBlue,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: _url));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content:
                                      Text('Link copied — paste it in YouTube or your browser')),
                            );
                          },
                          icon: const Icon(Icons.copy_rounded, size: 16),
                          label: const Text('Copy YouTube Link'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.primary,
                            side: const BorderSide(color: AppTheme.primary),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Mark as watched CTA
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.bgBlue,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline_rounded,
                              color: AppTheme.infoBlue, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'After watching the video on YouTube, come back here and tap "I Watched It" to earn your XP.',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.darkSlate,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 54,
                      child: ElevatedButton.icon(
                        onPressed: (_marking || _xpShown) ? null : _markWatched,
                        icon: _marking
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : Icon(
                                _xpShown
                                    ? Icons.check_circle_rounded
                                    : Icons.visibility_rounded,
                                size: 20,
                              ),
                        label: Text(
                          _xpShown
                              ? 'XP Earned!'
                              : 'I Watched It  (+$_xpReward XP)',
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _xpShown ? AppTheme.emerald : AppTheme.primary,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              _xpShown ? AppTheme.emerald : AppTheme.gray200,
                          disabledForegroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
