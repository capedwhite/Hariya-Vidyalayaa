import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_theme.dart';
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
          QuizCreationStep.idle       => _IdleView(),
          QuizCreationStep.generating => const _GeneratingView(),
          QuizCreationStep.reviewing  => _ReviewView(state: state),
          QuizCreationStep.publishing => const _GeneratingView(label: 'Publishing quiz…'),
          QuizCreationStep.done       => _DoneView(),
        },
      ),
      bottomNavigationBar: const TeacherBottomNav(currentIndex: 2),
    );
  }
}

// ── Idle: topic input ──────────────────────────────────────────────────────────
class _IdleView extends ConsumerStatefulWidget {
  @override
  ConsumerState<_IdleView> createState() => _IdleViewState();
}

class _IdleViewState extends ConsumerState<_IdleView> {
  final _topicCtrl = TextEditingController();

  @override
  void dispose() {
    _topicCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final error = ref.watch(quizCreationProvider).error;

    return CustomScrollView(
      slivers: [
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
                  'AI generates draft questions — you review and publish',
                  style: TextStyle(fontSize: 13, color: AppTheme.gray400),
                ),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppTheme.borderLight),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Quiz Topic',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.darkSlate,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'e.g. "Carbon Footprint", "Climate Change in Nepal", "Renewable Energy"',
                        style: TextStyle(fontSize: 12, color: AppTheme.gray400),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _topicCtrl,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: 'Enter a topic for the quiz…',
                          prefixIcon: const Icon(Icons.edit_rounded,
                              color: AppTheme.primary, size: 20),
                          filled: true,
                          fillColor: const Color(0xFFF9FAFB),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                const BorderSide(color: AppTheme.borderLight),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                const BorderSide(color: AppTheme.borderLight),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                                color: AppTheme.primary, width: 2),
                          ),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      if (error != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Error: $error',
                          style: const TextStyle(
                              color: Colors.red, fontSize: 12),
                        ),
                      ],
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: _topicCtrl.text.trim().isEmpty
                              ? null
                              : () => ref
                                  .read(quizCreationProvider.notifier)
                                  .generate(topic: _topicCtrl.text.trim()),
                          icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                          label: const Text(
                            'Generate with AI',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: AppTheme.gray200,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 80)),
      ],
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
          Text(label,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.darkSlate)),
          const SizedBox(height: 8),
          Text('This takes about 5–10 seconds',
              style: TextStyle(fontSize: 12, color: AppTheme.gray400)),
        ],
      ),
    );
  }
}

// ── Review questions ───────────────────────────────────────────────────────────
class _ReviewView extends ConsumerWidget {
  final QuizCreationState state;
  const _ReviewView({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CustomScrollView(
      slivers: [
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
                            'Topic: "${state.topic}"',
                            style: TextStyle(
                                fontSize: 13, color: AppTheme.gray400),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          ref.read(quizCreationProvider.notifier).reset(),
                      child: const Text('Start over'),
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
                      const Icon(Icons.info_outline_rounded,
                          color: AppTheme.primary, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${state.keptCount} of ${state.questions.length} questions selected. '
                          'Keep or discard, then publish.',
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
                  Text('Error: ${state.error}',
                      style: const TextStyle(color: Colors.red, fontSize: 12)),
                ],
              ],
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (_, i) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: _QuestionCard(index: i, state: state),
            ),
            childCount: state.questions.length,
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 80),
            child: SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                onPressed: state.canPublish
                    ? () =>
                        ref.read(quizCreationProvider.notifier).publish()
                    : null,
                icon: const Icon(Icons.publish_rounded, size: 18),
                label: Text(
                  'Publish ${state.keptCount} Question${state.keptCount == 1 ? '' : 's'}',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppTheme.gray200,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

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

  @override
  void initState() {
    super.initState();
    final q = widget.state.questions[widget.index];
    _qCtrl         = TextEditingController(text: q.editedQuestion);
    _aCtrl         = TextEditingController(text: q.editedOptionA);
    _bCtrl         = TextEditingController(text: q.editedOptionB);
    _cCtrl         = TextEditingController(text: q.editedOptionC);
    _dCtrl         = TextEditingController(text: q.editedOptionD);
    _correctOption = q.editedCorrectOption;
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
    ref.read(quizCreationProvider.notifier).editQuestion(
      widget.index,
      question:      _qCtrl.text.trim(),
      optionA:       _aCtrl.text.trim(),
      optionB:       _bCtrl.text.trim(),
      optionC:       _cCtrl.text.trim(),
      optionD:       _dCtrl.text.trim(),
      correctOption: _correctOption,
    );
    setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    final kept   = widget.state.keptIndexes.contains(widget.index);
    final q      = widget.state.questions[widget.index];
    final labels = ['a', 'b', 'c', 'd'];
    final ctrls  = [_aCtrl, _bCtrl, _cCtrl, _dCtrl];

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
            // Header row
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color:
                        kept ? AppTheme.bgMint : const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Q${widget.index + 1}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color:
                          kept ? AppTheme.primary : AppTheme.gray400,
                    ),
                  ),
                ),
                const Spacer(),
                if (!_editing)
                  TextButton(
                    onPressed: () => setState(() => _editing = true),
                    style: TextButton.styleFrom(
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6)),
                    child: const Text('Edit',
                        style: TextStyle(
                            fontSize: 12, color: AppTheme.infoBlue)),
                  ),
              ],
            ),
            const SizedBox(height: 10),

            // Question
            _editing
                ? TextField(
                    controller: _qCtrl,
                    maxLines: 3,
                    decoration: _fieldDecor('Question'),
                  )
                : Text(
                    q.editedQuestion,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.darkSlate,
                      height: 1.4,
                    ),
                  ),
            const SizedBox(height: 12),

            // Options
            ...List.generate(4, (i) {
              final label     = labels[i];
              final isCorrect = (_editing ? _correctOption : q.editedCorrectOption) == label;
              return _editing
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () =>
                                setState(() => _correctOption = label),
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
                              decoration: _fieldDecor('Option ${label.toUpperCase()}'),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 9),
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
                              [q.editedOptionA, q.editedOptionB,
                               q.editedOptionC, q.editedOptionD][i],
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
                            const Icon(Icons.check_circle_rounded,
                                color: AppTheme.primary, size: 16),
                        ],
                      ),
                    );
            }),

            // Explanation
            if (!_editing && q.explanation.isNotEmpty) ...[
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
                    const Icon(Icons.lightbulb_outline_rounded,
                        color: AppTheme.infoBlue, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        q.explanation,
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

            // Edit save/cancel OR Keep/Discard
            _editing
                ? Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() => _editing = false),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppTheme.gray200),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Cancel'),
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
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Save'),
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => ref
                              .read(quizCreationProvider.notifier)
                              .toggleKeep(widget.index),
                          icon: Icon(
                            kept
                                ? Icons.remove_circle_outline_rounded
                                : Icons.add_circle_outline_rounded,
                            size: 16,
                          ),
                          label: Text(kept ? 'Discard' : 'Keep'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: kept
                                ? const Color(0xFFE85008)
                                : AppTheme.primary,
                            side: BorderSide(
                              color: kept
                                  ? const Color(0xFFE85008)
                                  : AppTheme.primary,
                            ),
                            padding:
                                const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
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
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        labelStyle:
            const TextStyle(fontSize: 12, color: AppTheme.textMuted),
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
              child: const Icon(Icons.check_circle_rounded,
                  color: AppTheme.primary, size: 44),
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
            Text(
              'Students in your class can now take the quiz and earn XP.',
              style: TextStyle(
                  fontSize: 14, color: AppTheme.gray400, height: 1.5),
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
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Create Another Quiz',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
