import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_theme.dart';
import '../providers/teacher_content_provider.dart';
import '_teacher_bottom_nav.dart';

class TeacherContentScreen extends ConsumerWidget {
  const TeacherContentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videos = ref.watch(teacherVideosProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF8),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Content Library',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.darkSlate,
                      ),
                    ),
                    Text(
                      'Add YouTube videos for your class',
                      style: TextStyle(fontSize: 13, color: AppTheme.gray400),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: _AddVideoCard(),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: videos.when(
                  data: (list) => Row(
                    children: [
                      const Text(
                        'Uploaded Videos',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.darkSlate,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${list.length} video${list.length == 1 ? '' : 's'}',
                        style: TextStyle(fontSize: 12, color: AppTheme.gray400),
                      ),
                    ],
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                ),
              ),
            ),
            videos.when(
              data: (list) => list.isEmpty
                  ? SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                        child: Center(
                          child: Text(
                            'No videos yet. Add your first one above.',
                            style: TextStyle(
                                fontSize: 13, color: AppTheme.gray400),
                          ),
                        ),
                      ),
                    )
                  : SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (_, i) => Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                          child: _VideoCard(video: list[i]),
                        ),
                        childCount: list.length,
                      ),
                    ),
              loading: () => const SliverToBoxAdapter(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => SliverToBoxAdapter(
                child: Center(
                  child: Text('Error loading videos: $e',
                      style: TextStyle(color: AppTheme.gray400)),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        ),
      ),
      bottomNavigationBar: const TeacherBottomNav(currentIndex: 1),
    );
  }
}

// ── Add Video Card ─────────────────────────────────────────────────────────────
class _AddVideoCard extends ConsumerStatefulWidget {
  @override
  ConsumerState<_AddVideoCard> createState() => _AddVideoCardState();
}

class _AddVideoCardState extends ConsumerState<_AddVideoCard> {
  bool _expanded = false;
  final _titleCtrl = TextEditingController();
  final _urlCtrl   = TextEditingController();
  final _formKey   = GlobalKey<FormState>();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  bool _isYoutubeUrl(String url) {
    return url.contains('youtube.com') || url.contains('youtu.be');
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      await ref.read(videoActionsProvider.notifier).addVideo(
            title:      _titleCtrl.text.trim(),
            youtubeUrl: _urlCtrl.text.trim(),
          );
      if (!mounted) return;
      _titleCtrl.clear();
      _urlCtrl.clear();
      setState(() => _expanded = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Video added. Students can now watch it.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(videoActionsProvider).isLoading;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.bgMint,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderMint, width: 2),
      ),
      child: _expanded
          ? Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.video_library_rounded,
                          color: AppTheme.primary, size: 22),
                      const SizedBox(width: 10),
                      const Text(
                        'Add YouTube Video',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.darkTeal,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => setState(() => _expanded = false),
                        child: const Icon(Icons.close_rounded,
                            color: AppTheme.gray400, size: 22),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _titleCtrl,
                    decoration: _inputDecoration('Video Title', Icons.title_rounded),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _urlCtrl,
                    keyboardType: TextInputType.url,
                    decoration: _inputDecoration(
                        'YouTube URL (youtube.com or youtu.be)',
                        Icons.link_rounded),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Required';
                      if (!_isYoutubeUrl(v.trim())) {
                        return 'Must be a YouTube URL';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('Add Video',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            )
          : GestureDetector(
              onTap: () => setState(() => _expanded = true),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.add_rounded,
                        color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Add YouTube Video',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.darkTeal,
                          ),
                        ),
                        Text(
                          'Paste a YouTube link for your class',
                          style: TextStyle(
                              fontSize: 12, color: AppTheme.gray400),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: AppTheme.primary, size: 24),
                ],
              ),
            ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppTheme.primary, size: 20),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.borderLight),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.borderLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.primary, width: 2),
      ),
      labelStyle: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }
}

// ── Video List Card ────────────────────────────────────────────────────────────
class _VideoCard extends ConsumerWidget {
  final Map<String, dynamic> video;
  const _VideoCard({required this.video});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title   = video['title_en'] as String? ?? 'Untitled';
    final videoId = video['id'] as String;
    final url     = video['video_url'] as String? ?? '';
    final hasQuiz = ref.watch(videoHasQuizProvider(videoId));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 64,
              height: 64,
              color: AppTheme.bgTint2,
              child: const Icon(Icons.play_circle_rounded,
                  color: AppTheme.primary, size: 32),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.darkSlate,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    hasQuiz.when(
                      data: (has) => _QuizBadge(hasQuiz: has),
                      loading: () => const SizedBox.shrink(),
                      error: (_, _) => const SizedBox.shrink(),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: url));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('URL copied to clipboard')),
                        );
                      },
                      child: Text(
                        'Copy URL',
                        style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded,
                color: AppTheme.gray400, size: 20),
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Delete Video'),
                  content: Text('Delete "$title"? This also removes linked quizzes.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel')),
                    TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Delete',
                            style: TextStyle(color: Colors.red))),
                  ],
                ),
              );
              if (confirmed == true && context.mounted) {
                await ref.read(videoActionsProvider.notifier).deleteVideo(videoId);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _QuizBadge extends StatelessWidget {
  final bool hasQuiz;
  const _QuizBadge({required this.hasQuiz});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: hasQuiz ? AppTheme.bgMint : AppTheme.bgOrange,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        hasQuiz ? 'Quiz Live' : 'No Quiz',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: hasQuiz ? AppTheme.primary : const Color(0xFFD97706),
        ),
      ),
    );
  }
}
