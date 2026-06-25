import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_theme.dart';
import '../../../../generated/l10n/app_localizations.dart';
import '../../data/gemini_service.dart';
import '../providers/teacher_content_provider.dart';
import '../providers/teacher_quiz_provider.dart';
import '_teacher_bottom_nav.dart';

class TeacherQuizzesScreen extends ConsumerWidget {
  const TeacherQuizzesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(quizCreationProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF8),
      body: SafeArea(
        child: switch (state.step) {
          QuizCreationStep.idle => _IdleView(),
          QuizCreationStep.generating => const _GeneratingView(),
          QuizCreationStep.reviewing => _ReviewView(state: state),
          QuizCreationStep.publishing => _GeneratingView(
            label: AppLocalizations.of(context).publishingQuizLabel,
          ),
          QuizCreationStep.done => _DoneView(),
        },
      ),
      bottomNavigationBar: const TeacherBottomNav(currentIndex: 2),
    );
  }
}

// ── Idle: video picker ────────────────────────────────────────────────────────

class _IdleView extends ConsumerStatefulWidget {
  @override
  ConsumerState<_IdleView> createState() => _IdleViewState();
}

class _IdleViewState extends ConsumerState<_IdleView> {
  Map<String, dynamic>? _selected;

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(quizCreationProvider.notifier);
    final error = ref.watch(quizCreationProvider).error;
    final videosAsync = ref.watch(teacherVideosProvider);

    return CustomScrollView(
      slivers: [
        // ── Header ───────────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Create Quiz',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.darkSlate,
                  ),
                ),
                Text(
                  'Pick a video — AI generates questions from the video itself',
                  style: const TextStyle(fontSize: 13, color: AppTheme.gray400),
                ),
                const SizedBox(height: 20),

                // Error banner
                if (error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1F0),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFCCC7)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: Color(0xFFE85008),
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            error,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFB22A00),
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Selected video chip
                if (_selected != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.bgMint,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.borderMint,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          color: AppTheme.primary,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _selected!['title_en'] as String,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.darkTeal,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setState(() => _selected = null),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppTheme.gray400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.borderLight),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.touch_app_rounded,
                          color: AppTheme.gray300,
                          size: 18,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Tap a video below to select it',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.gray400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Generate button
                SizedBox(
                  height: 52,
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _selected == null
                        ? null
                        : () => notifier.generateFromVideo(
                            videoId: _selected!['id'] as String,
                            videoTitle: _selected!['title_en'] as String,
                            videoUrl: _selected!['video_url'] as String,
                          ),
                    icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                    label: const Text(
                      'Generate Quiz from Video',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppTheme.gray200,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
                const Text(
                  'YOUR VIDEOS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.gray400,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),

        // ── Video list ───────────────────────────────────────────────────────
        videosAsync.when(
          loading: () => const SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(color: AppTheme.primary),
              ),
            ),
          ),
          error: (e, _) => SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Error loading videos: $e',
                style: const TextStyle(color: AppTheme.gray400),
              ),
            ),
          ),
          data: (videos) => videos.isEmpty
              ? SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.borderLight),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.video_library_outlined,
                            color: AppTheme.gray300,
                            size: 40,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No videos yet',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.darkSlate,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Go to Content Library and add a YouTube video first.',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.gray400,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => Padding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        0,
                        20,
                        i == videos.length - 1 ? 0 : 10,
                      ),
                      child: _VideoPickerCard(
                        video: videos[i],
                        selected: _selected?['id'] == videos[i]['id'],
                        onTap: () => setState(() => _selected = videos[i]),
                      ),
                    ),
                    childCount: videos.length,
                  ),
                ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 80)),
      ],
    );
  }
}

class _VideoPickerCard extends StatelessWidget {
  final Map<String, dynamic> video;
  final bool selected;
  final VoidCallback onTap;

  const _VideoPickerCard({
    required this.video,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final title = video['title_en'] as String? ?? 'Untitled';
    final thumbUrl = video['thumbnail_url'] as String?;
    final hasQuizAsync = _HasQuizBadge(videoId: video['id'] as String);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: selected ? AppTheme.bgMint : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppTheme.primary : AppTheme.borderLight,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppTheme.primary.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                bottomLeft: Radius.circular(15),
              ),
              child: thumbUrl != null
                  ? Image.network(
                      thumbUrl,
                      width: 80,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _thumbPlaceholder(),
                    )
                  : _thumbPlaceholder(),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? AppTheme.darkTeal
                            : AppTheme.darkSlate,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    hasQuizAsync,
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? AppTheme.primary : AppTheme.gray300,
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _thumbPlaceholder() => Container(
    width: 80,
    height: 64,
    color: AppTheme.bgTint1,
    child: const Icon(
      Icons.play_circle_outline_rounded,
      color: AppTheme.gray300,
      size: 28,
    ),
  );
}

class _HasQuizBadge extends ConsumerWidget {
  final String videoId;
  const _HasQuizBadge({required this.videoId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasQuiz = ref.watch(videoHasQuizProvider(videoId));
    return hasQuiz.when(
      data: (has) => has
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.quiz_rounded, color: AppTheme.primary, size: 12),
                SizedBox(width: 4),
                Text(
                  'Quiz already published',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            )
          : const Text(
              'No quiz yet',
              style: TextStyle(fontSize: 10, color: AppTheme.gray400),
            ),
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

// ── Generating spinner ─────────────────────────────────────────────────────────

class _GeneratingView extends StatelessWidget {
  final String label;
  const _GeneratingView({this.label = 'Generating questions…'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppTheme.primary),
          const SizedBox(height: 20),
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppTheme.darkSlate,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label.startsWith('Publishing')
                ? ''
                : 'Watching the video + generating — ~10 seconds',
            style: const TextStyle(fontSize: 12, color: AppTheme.gray400),
          ),
        ],
      ),
    );
  }
}

// ── Review questions (reorderable) ────────────────────────────────────────────

class _ReviewView extends ConsumerWidget {
  final QuizCreationState state;
  const _ReviewView({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(quizCreationProvider.notifier);

    return CustomScrollView(
      slivers: [
        // ── Header ───────────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Review Questions',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.darkSlate,
                            ),
                          ),
                          Text(
                            'Video: "${state.topic}"',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.gray400,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => notifier.reset(),
                      child: Text(AppLocalizations.of(context).startOverButton),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.bgMint,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.borderMint),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: AppTheme.primary,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${state.keptCount} of ${state.questions.length} selected. '
                          'Edit, reorder, or add questions, then publish.',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.darkTeal,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (state.error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Error: ${state.error}',
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ],
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),

        // ── Reorderable question list ─────────────────────────────────────────
        SliverReorderableList(
          itemCount: state.questions.length,
          onReorderItem: (old, newIdx) =>
              notifier.reorderQuestions(old, newIdx),
          itemBuilder: (_, i) => Padding(
            key: ObjectKey(state.questions[i]),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: _QuestionCard(index: i, state: state),
          ),
        ),

        // ── Add question + Publish ────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 80),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  onPressed: () => notifier.addCustomQuestion(),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: Text(AppLocalizations.of(context).addCustomQuestionButton),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primary,
                    side: const BorderSide(color: AppTheme.primary),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: state.canPublish
                        ? () => notifier.publish()
                        : null,
                    icon: const Icon(Icons.publish_rounded, size: 18),
                    label: Text(
                      'Publish ${state.keptCount} Question${state.keptCount == 1 ? '' : 's'}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppTheme.gray200,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── Question card (with drag handle, delete, edit, keep/discard) ───────────────

class _QuestionCard extends ConsumerStatefulWidget {
  final int index;
  final QuizCreationState state;
  const _QuestionCard({required this.index, required this.state});

  @override
  ConsumerState<_QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends ConsumerState<_QuestionCard> {
  bool _editing = false;
  late TextEditingController _qCtrl;
  late TextEditingController _aCtrl;
  late TextEditingController _bCtrl;
  late TextEditingController _cCtrl;
  late TextEditingController _dCtrl;
  late String _correctOption;

  QuizQuestion get _q => widget.state.questions[widget.index];

  @override
  void initState() {
    super.initState();
    _qCtrl = TextEditingController(text: _q.editedQuestion);
    _aCtrl = TextEditingController(text: _q.editedOptionA);
    _bCtrl = TextEditingController(text: _q.editedOptionB);
    _cCtrl = TextEditingController(text: _q.editedOptionC);
    _dCtrl = TextEditingController(text: _q.editedOptionD);
    _correctOption = _q.editedCorrectOption;
    // Auto-open edit mode for blank (custom) questions
    if (_q.editedQuestion.isEmpty) _editing = true;
  }

  @override
  void didUpdateWidget(_QuestionCard old) {
    super.didUpdateWidget(old);
    // After a reorder, widget.index may change — sync controllers if not editing
    if (!_editing && old.index != widget.index) {
      _qCtrl.text = _q.editedQuestion;
      _aCtrl.text = _q.editedOptionA;
      _bCtrl.text = _q.editedOptionB;
      _cCtrl.text = _q.editedOptionC;
      _dCtrl.text = _q.editedOptionD;
      _correctOption = _q.editedCorrectOption;
    }
  }

  @override
  void dispose() {
    _qCtrl.dispose();
    _aCtrl.dispose();
    _bCtrl.dispose();
    _cCtrl.dispose();
    _dCtrl.dispose();
    super.dispose();
  }

  void _saveEdits() {
    ref
        .read(quizCreationProvider.notifier)
        .editQuestion(
          widget.index,
          question: _qCtrl.text.trim(),
          optionA: _aCtrl.text.trim(),
          optionB: _bCtrl.text.trim(),
          optionC: _cCtrl.text.trim(),
          optionD: _dCtrl.text.trim(),
          correctOption: _correctOption,
        );
    setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    final kept = widget.state.keptIndexes.contains(widget.index);
    final labels = ['a', 'b', 'c', 'd'];
    final ctrls = [_aCtrl, _bCtrl, _cCtrl, _dCtrl];

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: kept ? 1.0 : 0.45,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: kept ? AppTheme.borderMint : AppTheme.borderLight,
            width: kept ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header row ──────────────────────────────────────────────────
            Row(
              children: [
                // Drag handle
                ReorderableDragStartListener(
                  index: widget.index,
                  child: const Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: Icon(
                      Icons.drag_indicator_rounded,
                      color: AppTheme.gray300,
                      size: 20,
                    ),
                  ),
                ),
                // Q number badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: kept ? AppTheme.bgMint : const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Q${widget.index + 1}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: kept ? AppTheme.primary : AppTheme.gray400,
                    ),
                  ),
                ),
                const Spacer(),
                if (!_editing) ...[
                  // Edit button
                  TextButton(
                    onPressed: () => setState(() => _editing = true),
                    style: TextButton.styleFrom(
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                    ),
                    child: const Text(
                      'Edit',
                      style: TextStyle(fontSize: 12, color: AppTheme.infoBlue),
                    ),
                  ),
                  // Delete button
                  GestureDetector(
                    onTap: () => ref
                        .read(quizCreationProvider.notifier)
                        .deleteQuestion(widget.index),
                    child: const Padding(
                      padding: EdgeInsets.only(left: 2),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFE85008),
                        size: 19,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),

            // ── Question text ─────────────────────────────────────────────────
            _editing
                ? TextField(
                    controller: _qCtrl,
                    maxLines: 3,
                    decoration: _fieldDecor('Question'),
                  )
                : Text(
                    _q.editedQuestion.isEmpty
                        ? 'Enter question…'
                        : _q.editedQuestion,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _q.editedQuestion.isEmpty
                          ? AppTheme.gray300
                          : AppTheme.darkSlate,
                      height: 1.4,
                    ),
                  ),
            const SizedBox(height: 12),

            // ── Options ───────────────────────────────────────────────────────
            ...List.generate(4, (i) {
              final label = labels[i];
              final isCorrect =
                  (_editing ? _correctOption : _q.editedCorrectOption) == label;
              final optText = [
                _q.editedOptionA,
                _q.editedOptionB,
                _q.editedOptionC,
                _q.editedOptionD,
              ][i];

              return _editing
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => setState(() => _correctOption = label),
                            child: Container(
                              width: 28,
                              height: 28,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: isCorrect
                                    ? AppTheme.primary
                                    : const Color(0xFFF3F4F6),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  label.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: isCorrect
                                        ? Colors.white
                                        : AppTheme.gray400,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              controller: ctrls[i],
                              decoration: _fieldDecor(
                                'Option ${label.toUpperCase()}',
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: isCorrect
                            ? AppTheme.bgMint
                            : const Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isCorrect
                              ? AppTheme.primary
                              : AppTheme.gray200,
                          width: isCorrect ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            label.toUpperCase(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isCorrect
                                  ? AppTheme.primary
                                  : AppTheme.gray400,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              optText,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isCorrect
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isCorrect
                                    ? AppTheme.darkSlate
                                    : AppTheme.gray400,
                              ),
                            ),
                          ),
                          if (isCorrect)
                            const Icon(
                              Icons.check_circle_rounded,
                              color: AppTheme.primary,
                              size: 16,
                            ),
                        ],
                      ),
                    );
            }),

            // ── Explanation ───────────────────────────────────────────────────
            if (!_editing && _q.explanation.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F9FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.lightbulb_outline_rounded,
                      color: AppTheme.infoBlue,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _q.explanation,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.darkSlate,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 14),

            // ── Save/Cancel OR Keep/Discard ───────────────────────────────────
            _editing
                ? Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() => _editing = false),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppTheme.gray200),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(AppLocalizations.of(context).commonCancel),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _saveEdits,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.infoBlue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(AppLocalizations.of(context).commonSave),
                        ),
                      ),
                    ],
                  )
                : OutlinedButton.icon(
                    onPressed: () => ref
                        .read(quizCreationProvider.notifier)
                        .toggleKeep(widget.index),
                    icon: Icon(
                      kept
                          ? Icons.remove_circle_outline_rounded
                          : Icons.add_circle_outline_rounded,
                      size: 16,
                    ),
                    label: Text(kept ? AppLocalizations.of(context).excludeButton : AppLocalizations.of(context).includeButton),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: kept
                          ? const Color(0xFFE85008)
                          : AppTheme.primary,
                      side: BorderSide(
                        color: kept
                            ? const Color(0xFFE85008)
                            : AppTheme.primary,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  InputDecoration _fieldDecor(String label) => InputDecoration(
    labelText: label,
    filled: true,
    fillColor: const Color(0xFFF9FAFB),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppTheme.borderLight),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppTheme.borderLight),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppTheme.primary, width: 2),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    labelStyle: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
  );
}

// ── Done ──────────────────────────────────────────────────────────────────────

class _DoneView extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: AppTheme.bgMint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: AppTheme.primary,
                size: 44,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Quiz Published!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppTheme.darkSlate,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Students in your class can now take the quiz and earn XP.',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.gray400,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () =>
                    ref.read(quizCreationProvider.notifier).reset(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Create Another Quiz',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
