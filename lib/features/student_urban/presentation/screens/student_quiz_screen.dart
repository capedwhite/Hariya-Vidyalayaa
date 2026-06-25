import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/app_theme.dart';
import '../../../../features/gamification/gamification_service.dart';
import '../../../../generated/l10n/app_localizations.dart';
import '../../../../shared/providers/user_profile_provider.dart';

class StudentQuizScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> quizGroup;
  const StudentQuizScreen({super.key, required this.quizGroup});

  @override
  ConsumerState<StudentQuizScreen> createState() => _StudentQuizScreenState();
}

class _StudentQuizScreenState extends ConsumerState<StudentQuizScreen> {
  List<Map<String, dynamic>> _questions = [];
  bool _loading   = true;
  String? _error;

  int _currentIndex      = 0;
  String? _selectedOption;
  bool _answered         = false;
  int _correctCount      = 0;
  int _totalXpEarned     = 0;
  bool _quizDone         = false;
  bool _submitting       = false;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final videoId = widget.quizGroup['video_id'] as String?;

    final profile  = await ref.read(currentUserProfileProvider.future);
    final schoolId = profile?['school_id'] as String? ?? '';

    try {
      // No topic or status columns in the quizzes table — filter by video_id only
      var query = Supabase.instance.client
          .from('quizzes')
          .select()
          .eq('school_id', schoolId);
      if (videoId != null) {
        query = query.eq('video_id', videoId);
      }
      final rows = await query.order('created_at', ascending: true);
      if (!mounted) return;
      setState(() {
        _questions = List<Map<String, dynamic>>.from(rows);
        _loading   = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error   = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _submitAnswer() async {
    if (_selectedOption == null || _submitting) return;
    setState(() => _submitting = true);

    final q         = _questions[_currentIndex];
    final quizId    = q['id'] as String;
    final correct   = q['correct_option'] as String;
    final isCorrect = _selectedOption == correct;
    final xpGained  = isCorrect ? GamificationService.xpQuizCorrect : 0;

    final profile = await ref.read(currentUserProfileProvider.future);
    final userId  = profile?['id'] as String? ?? '';

    try {
      // Save attempt
      await Supabase.instance.client.from('quiz_attempts').upsert({
        'user_id':         userId,
        'quiz_id':         quizId,
        'selected_option': _selectedOption,
        'is_correct':      isCorrect,
        'xp_awarded':      xpGained,
      }, onConflict: 'user_id,quiz_id');

      if (isCorrect && xpGained > 0) {
        // Atomic increment — avoids read-then-add race
        await Supabase.instance.client.rpc('increment_user_xp', params: {
          'p_user_id': userId,
          'p_amount':  xpGained,
        });
        await Supabase.instance.client.from('xp_events').insert({
          'user_id':      userId,
          'source':       'quiz_correct',
          'xp_awarded':   xpGained,
          'reference_id': quizId,
        });
      }

      if (!mounted) return;
      setState(() {
        _answered     = true;
        _submitting   = false;
        if (isCorrect) {
          _correctCount++;
          _totalXpEarned += xpGained;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
    }
  }

  void _nextQuestion() {
    if (_currentIndex + 1 >= _questions.length) {
      _finishQuiz();
      return;
    }
    setState(() {
      _currentIndex++;
      _selectedOption = null;
      _answered       = false;
    });
  }

  Future<void> _finishQuiz() async {
    // Bonus XP if all correct
    if (_correctCount == _questions.length && _questions.isNotEmpty) {
      final bonus = GamificationService.xpQuizAllCorrect;
      final profile = await ref.read(currentUserProfileProvider.future);
      final userId  = profile?['id'] as String? ?? '';
      // Atomic increment — avoids race with per-question XP already awarded
      await Supabase.instance.client.rpc('increment_user_xp', params: {
        'p_user_id': userId,
        'p_amount':  bonus,
      });
      await Supabase.instance.client.from('xp_events').insert({
        'user_id':    userId,
        'source':     'quiz_correct',
        'xp_awarded': bonus,
      });
      _totalXpEarned += bonus;
    }

    ref.invalidate(currentUserProfileProvider);

    if (!mounted) return;
    setState(() => _quizDone = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF4FBF8),
        body: Center(child: CircularProgressIndicator(color: AppTheme.primary)),
      );
    }
    final l = AppLocalizations.of(context);
    if (_error != null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF4FBF8),
        body: Center(child: Text('Error: $_error')),
      );
    }
    if (_questions.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFFF4FBF8),
        body: Center(
          child: Text(l.noQuestionsAvailable,
              style: const TextStyle(color: AppTheme.gray400)),
        ),
      );
    }
    if (_quizDone) return _buildResultScreen();
    return _buildQuestionScreen();
  }

  Widget _buildQuestionScreen() {
    final q       = _questions[_currentIndex];
    final correct = q['correct_option'] as String;
    final optLabels = ['a', 'b', 'c', 'd'];
    final optKeys   = ['option_a_en', 'option_b_en', 'option_c_en', 'option_d_en'];
    final explanation = q['explanation'] as String? ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF8),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.close_rounded,
                        color: AppTheme.darkSlate, size: 22),
                  ),
                  Expanded(
                    child: Text(
                      widget.quizGroup['topic'] as String? ?? 'Quiz',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.darkSlate,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '${_currentIndex + 1} / ${_questions.length}',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.gray400),
                  ),
                ],
              ),
            ),
            // Progress bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (_currentIndex + 1) / _questions.length,
                  backgroundColor: AppTheme.gray200,
                  color: AppTheme.primary,
                  minHeight: 5,
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Question
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.borderLight),
                      ),
                      child: Text(
                        q['question_en'] as String? ?? '',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.darkSlate,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Options
                    ...List.generate(4, (i) {
                      final label     = optLabels[i];
                      final text      = q[optKeys[i]] as String? ?? '';
                      final selected  = _selectedOption == label;
                      final isCorrect = label == correct;

                      Color bg     = Colors.white;
                      Color border = AppTheme.borderLight;
                      Color txtCol = AppTheme.darkSlate;

                      if (_answered) {
                        if (isCorrect) {
                          bg     = AppTheme.bgMint;
                          border = AppTheme.primary;
                          txtCol = AppTheme.darkSlate;
                        } else if (selected && !isCorrect) {
                          bg     = const Color(0xFFFEE2E2);
                          border = const Color(0xFFEF4444);
                          txtCol = const Color(0xFF991B1B);
                        }
                      } else if (selected) {
                        bg     = AppTheme.bgMint;
                        border = AppTheme.primary;
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GestureDetector(
                          onTap: _answered
                              ? null
                              : () => setState(() => _selectedOption = label),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: border, width: 2),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: selected || (_answered && isCorrect)
                                        ? (_answered && isCorrect
                                            ? AppTheme.primary
                                            : AppTheme.primary)
                                        : const Color(0xFFF3F4F6),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      label.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: selected ||
                                                (_answered && isCorrect)
                                            ? Colors.white
                                            : AppTheme.gray400,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    text,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: txtCol,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                                if (_answered && isCorrect)
                                  const Icon(Icons.check_circle_rounded,
                                      color: AppTheme.primary, size: 20),
                                if (_answered && selected && !isCorrect)
                                  const Icon(Icons.cancel_rounded,
                                      color: Color(0xFFEF4444), size: 20),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),

                    // Explanation
                    if (_answered && explanation.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0F9FF),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.borderBlue),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.lightbulb_rounded,
                                color: AppTheme.infoBlue, size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                explanation,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.darkSlate,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Bottom action
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: _answered
                    ? ElevatedButton(
                        onPressed: _nextQuestion,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Text(
                          _currentIndex + 1 >= _questions.length
                              ? AppLocalizations.of(context).seeResultsButton
                              : AppLocalizations.of(context).nextQuestionButton,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      )
                    : ElevatedButton(
                        onPressed: _selectedOption == null || _submitting
                            ? null
                            : _submitAnswer,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: AppTheme.gray200,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                        child: _submitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : Text(
                                AppLocalizations.of(context).submitAnswerButton,
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w700),
                              ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultScreen() {
    final allCorrect =
        _correctCount == _questions.length && _questions.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: allCorrect ? AppTheme.bgMint : AppTheme.bgBlue,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  allCorrect
                      ? Icons.emoji_events_rounded
                      : Icons.quiz_rounded,
                  color:
                      allCorrect ? AppTheme.primary : AppTheme.infoBlue,
                  size: 48,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                allCorrect
                    ? AppLocalizations.of(context).perfectScoreTitle
                    : AppLocalizations.of(context).quizCompleteTitle,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.darkSlate,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context).quizCorrectOf(_correctCount, _questions.length),
                style: const TextStyle(
                    fontSize: 16,
                    color: AppTheme.gray400,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.borderLight),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.star_rounded,
                        color: AppTheme.gold, size: 32),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '+$_totalXpEarned XP',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.darkSlate,
                          ),
                        ),
                        Text(
                          allCorrect
                              ? AppLocalizations.of(context).quizPerfectBonus(GamificationService.xpQuizAllCorrect)
                              : AppLocalizations.of(context).keepPractisingLabel,
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.gray400),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () => context.pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    AppLocalizations.of(context).backToLearnButton,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
