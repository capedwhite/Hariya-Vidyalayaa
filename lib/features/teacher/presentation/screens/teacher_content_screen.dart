import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_theme.dart';
import '../../../../generated/l10n/app_localizations.dart';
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
                  child: Text('${AppLocalizations.of(context).learnVideoLoadError}: $e',
                      style: const TextStyle(color: AppTheme.gray400)),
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

const _videoCategories = ['transport', 'energy', 'water', 'waste', 'carbon'];

String _categoryLabel(String cat, AppLocalizations l) => switch (cat) {
  'transport' => l.categoryTransport,
  'energy'    => l.categoryEnergy,
  'water'     => l.categoryWater,
  'waste'     => l.categoryWaste,
  'carbon'    => l.categoryCarbon,
  _ => cat,
};

class _AddVideoCardState extends ConsumerState<_AddVideoCard> {
  bool    _expanded = false;
  String? _selectedCategory;
  final _titleCtrl = TextEditingController();
  final _urlCtrl   = TextEditingController();
  final _descCtrl  = TextEditingController();
  final _durCtrl   = TextEditingController();
  final _formKey   = GlobalKey<FormState>();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _urlCtrl.dispose();
    _descCtrl.dispose();
    _durCtrl.dispose();
    super.dispose();
  }

  bool _isYoutubeUrl(String url) {
    return url.contains('youtube.com') || url.contains('youtu.be');
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final durText = _durCtrl.text.trim();
    final durMinutes = durText.isNotEmpty ? int.tryParse(durText) : null;
    try {
      await ref.read(videoActionsProvider.notifier).addVideo(
            title:           _titleCtrl.text.trim(),
            youtubeUrl:      _urlCtrl.text.trim(),
            description:     _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
            durationSeconds: durMinutes != null ? durMinutes * 60 : null,
            category:        _selectedCategory,
          );
      if (!mounted) return;
      _titleCtrl.clear();
      _urlCtrl.clear();
      _descCtrl.clear();
      _durCtrl.clear();
      setState(() { _expanded = false; _selectedCategory = null; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).videoAddedSnackbar)),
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
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descCtrl,
                    maxLines: 2,
                    maxLength: 120,
                    decoration: _inputDecoration(
                        'Short description (optional)', Icons.notes_rounded),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    decoration: _inputDecoration('Video Category', Icons.label_rounded),
                    hint: Text(AppLocalizations.of(context).selectCategoryHint),
                    items: _videoCategories
                        .map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(_categoryLabel(c, AppLocalizations.of(context))),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedCategory = v),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _durCtrl,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration(
                        'Duration in minutes (optional)', Icons.timer_outlined),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      if (int.tryParse(v.trim()) == null) return 'Enter a whole number';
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
                          : Text(AppLocalizations.of(context).addVideoButton,
                              style: const TextStyle(fontWeight: FontWeight.w700)),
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
    final title    = video['title_en']    as String? ?? 'Untitled';
    final videoId  = video['id']          as String;
    final url      = video['video_url']   as String? ?? '';
    final thumbUrl = video['thumbnail_url'] as String?;
    final hasQuiz  = ref.watch(videoHasQuizProvider(videoId));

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
            child: SizedBox(
              width: 64,
              height: 64,
              child: (thumbUrl != null && thumbUrl.isNotEmpty)
                  ? Image.network(
                      thumbUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: AppTheme.bgTint2,
                        child: const Icon(Icons.play_circle_rounded,
                            color: AppTheme.primary, size: 32),
                      ),
                    )
                  : Container(
                      color: AppTheme.bgTint2,
                      child: const Icon(Icons.play_circle_rounded,
                          color: AppTheme.primary, size: 32),
                    ),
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
                          SnackBar(
                              content: Text(AppLocalizations.of(context).urlCopiedSnackbar)),
                        );
                      },
                      child: Text(
                        AppLocalizations.of(context).copyUrlLabel,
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
          // Edit button
          IconButton(
            icon: const Icon(Icons.edit_outlined,
                color: AppTheme.infoBlue, size: 20),
            tooltip: 'Edit',
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => _EditVideoSheet(
                  videoId:            videoId,
                  currentTitle:       title,
                  currentUrl:         url,
                  currentDescription: video['description_en'] as String? ?? '',
                  currentCategory:    video['category'] as String?,
                ),
              );
            },
          ),
          // Delete button
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded,
                color: AppTheme.gray400, size: 20),
            tooltip: 'Delete',
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text(AppLocalizations.of(context).deleteVideoDialogTitle),
                  content: Text(AppLocalizations.of(context).deleteVideoDialogBody(title)),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(AppLocalizations.of(context).commonCancel)),
                    TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(AppLocalizations.of(context).commonDelete,
                            style: const TextStyle(color: Colors.red))),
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

// ── Edit Video Bottom Sheet ────────────────────────────────────────────────────
class _EditVideoSheet extends ConsumerStatefulWidget {
  final String videoId;
  final String currentTitle;
  final String currentUrl;
  final String currentDescription;
  final String? currentCategory;

  const _EditVideoSheet({
    required this.videoId,
    required this.currentTitle,
    required this.currentUrl,
    required this.currentDescription,
    this.currentCategory,
  });

  @override
  ConsumerState<_EditVideoSheet> createState() => _EditVideoSheetState();
}

class _EditVideoSheetState extends ConsumerState<_EditVideoSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _urlCtrl;
  late final TextEditingController _descCtrl;
  String? _selectedCategory;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _titleCtrl         = TextEditingController(text: widget.currentTitle);
    _urlCtrl           = TextEditingController(text: widget.currentUrl);
    _descCtrl          = TextEditingController(text: widget.currentDescription);
    _selectedCategory  = widget.currentCategory;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _urlCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  bool _isYoutubeUrl(String url) =>
      url.contains('youtube.com') || url.contains('youtu.be');

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      await ref.read(videoActionsProvider.notifier).updateVideo(
            videoId:     widget.videoId,
            title:       _titleCtrl.text.trim(),
            youtubeUrl:  _urlCtrl.text.trim(),
            description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
            category:    _selectedCategory,
          );
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).videoUpdatedSnackbar)),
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
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(24, 20, 24, 24 + bottomPadding),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.gray200,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Edit Video',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppTheme.darkSlate,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _titleCtrl,
              decoration: _inputDecoration('Video Title', Icons.title_rounded),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _urlCtrl,
              keyboardType: TextInputType.url,
              decoration: _inputDecoration('YouTube URL', Icons.link_rounded),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Required';
                if (!_isYoutubeUrl(v.trim())) return 'Must be a YouTube URL';
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descCtrl,
              maxLines: 2,
              maxLength: 120,
              decoration: _inputDecoration(
                  'Short description (optional)', Icons.notes_rounded),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: _inputDecoration('Video Category', Icons.label_rounded),
              hint: const Text('Select category (optional)'),
              items: _videoCategories
                  .map((c) => DropdownMenuItem(
                        value: c,
                        child: Text(_categoryLabel(c, AppLocalizations.of(context))),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _selectedCategory = v),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: isLoading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : Text(AppLocalizations.of(context).saveChangesButton,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ),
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
      fillColor: const Color(0xFFF9FAFB),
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
