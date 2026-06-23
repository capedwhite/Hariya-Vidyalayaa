import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/user_profile_provider.dart';
import '../../data/gemini_service.dart';
import '../../data/quiz_repository.dart';

// ── Blank question used when teacher adds a custom question ──────────────────
QuizQuestion _blankQuestion() => QuizQuestion(
  question: '',
  optionA: 'Option A',
  optionB: 'Option B',
  optionC: 'Option C',
  optionD: 'Option D',
  correctOption: 'a',
  explanation: '',
);

// ── State ──────────────────────────────────────────────────────────────────────

enum QuizCreationStep { idle, generating, reviewing, publishing, done }

class QuizCreationState {
  final QuizCreationStep step;
  final String topic;
  final String? videoId;
  final List<QuizQuestion> questions;
  final Set<int> keptIndexes;
  final String? error;

  const QuizCreationState({
    this.step = QuizCreationStep.idle,
    this.topic = '',
    this.videoId,
    this.questions = const [],
    this.keptIndexes = const {},
    this.error,
  });

  int get keptCount => keptIndexes.length;
  bool get canPublish => keptCount > 0;

  QuizCreationState copyWith({
    QuizCreationStep? step,
    String? topic,
    String? videoId,
    List<QuizQuestion>? questions,
    Set<int>? keptIndexes,
    String? error,
  }) => QuizCreationState(
    step: step ?? this.step,
    topic: topic ?? this.topic,
    videoId: videoId ?? this.videoId,
    questions: questions ?? this.questions,
    keptIndexes: keptIndexes ?? this.keptIndexes,
    error: error,
  );

  QuizCreationState reset() => const QuizCreationState();
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class QuizCreationNotifier extends Notifier<QuizCreationState> {
  @override
  QuizCreationState build() => const QuizCreationState();

  Future<void> generate({required String topic, String? videoId}) async {
    state = state.copyWith(
      step: QuizCreationStep.generating,
      topic: topic,
      videoId: videoId,
      questions: [],
      keptIndexes: {},
      error: null,
    );
    try {
      final questions = await GeminiService.generateQuestions(topic);
      state = state.copyWith(
        step: QuizCreationStep.reviewing,
        questions: questions,
        // Pre-select all questions as kept
        keptIndexes: Set.from(List.generate(questions.length, (i) => i)),
      );
    } catch (e) {
      state = state.copyWith(step: QuizCreationStep.idle, error: e.toString());
    }
  }

  void toggleKeep(int index) {
    final kept = Set<int>.from(state.keptIndexes);
    if (kept.contains(index)) {
      kept.remove(index);
    } else {
      kept.add(index);
    }
    state = state.copyWith(keptIndexes: kept);
  }

  void editQuestion(
    int index, {
    String? question,
    String? optionA,
    String? optionB,
    String? optionC,
    String? optionD,
    String? correctOption,
  }) {
    final q = state.questions[index];
    if (question != null) q.editedQuestion = question;
    if (optionA != null) q.editedOptionA = optionA;
    if (optionB != null) q.editedOptionB = optionB;
    if (optionC != null) q.editedOptionC = optionC;
    if (optionD != null) q.editedOptionD = optionD;
    if (correctOption != null) q.editedCorrectOption = correctOption;
    // Trigger rebuild by copying the list reference
    state = state.copyWith(questions: List.from(state.questions));
  }

  Future<void> publish() async {
    if (!state.canPublish) return;
    state = state.copyWith(step: QuizCreationStep.publishing);

    final profile = await ref.read(currentUserProfileProvider.future);
    final teacherId = profile?['id'] as String? ?? '';
    final schoolId = profile?['school_id'] as String? ?? '';

    final kept = state.questions
        .asMap()
        .entries
        .where((e) => state.keptIndexes.contains(e.key))
        .map((e) => e.value)
        .toList();

    try {
      final repo = ref.read(quizRepositoryProvider);

      // Insert as pending_review then immediately approve+publish in one step
      await repo.saveDraftQuestions(
        questions: kept,
        topic: state.topic,
        schoolId: schoolId,
        teacherId: teacherId,
        videoId: state.videoId,
      );
      await repo.publishQuestions(topic: state.topic, teacherId: teacherId);

      state = state.copyWith(step: QuizCreationStep.done);
    } catch (e) {
      state = state.copyWith(
        step: QuizCreationStep.reviewing,
        error: e.toString(),
      );
    }
  }

  /// Sends the YouTube URL directly to Gemini so it can understand the video
  /// without a separate preprocessing step.
  Future<void> generateFromVideo({
    required String videoId,
    required String videoTitle,
    required String videoUrl,
  }) async {
    state = state.copyWith(
      step: QuizCreationStep.generating,
      topic: videoTitle,
      videoId: videoId,
      questions: [],
      keptIndexes: {},
      error: null,
    );
    try {
      final questions = await GeminiService.generateQuestionsFromVideoUrl(
        videoUrl,
        videoTitle,
      );
      state = state.copyWith(
        step: QuizCreationStep.reviewing,
        questions: questions,
        keptIndexes: Set.from(List.generate(questions.length, (i) => i)),
      );
    } catch (e) {
      state = state.copyWith(step: QuizCreationStep.idle, error: e.toString());
    }
  }

  /// Appends a blank question to the review list, pre-marked as kept.
  void addCustomQuestion() {
    final list = List<QuizQuestion>.from(state.questions)
      ..add(_blankQuestion());
    final newIdx = list.length - 1;
    state = state.copyWith(
      questions: list,
      keptIndexes: {...state.keptIndexes, newIdx},
    );
  }

  /// Moves the question at [oldIndex] to [newIndex].
  /// Uses `onReorderItem` semantics: [newIndex] is already the post-removal
  /// insertion position, so no adjustment is needed.
  void reorderQuestions(int oldIndex, int newIndex) {
    final list = List<QuizQuestion>.from(state.questions);
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);

    // Remap kept-indexes to their new positions in the reordered list.
    // k < oldIndex and k >= newIndex → item inserted before, shift k up
    // k > oldIndex and k <= newIndex → item removed before, shift k down
    // k == oldIndex → the moved item itself → newIndex
    final kept = <int>{};
    for (final k in state.keptIndexes) {
      final int r;
      if (k == oldIndex) {
        r = newIndex;
      } else if (k < oldIndex && k >= newIndex) {
        r = k + 1;
      } else if (k > oldIndex && k <= newIndex) {
        r = k - 1;
      } else {
        r = k;
      }
      kept.add(r);
    }
    state = state.copyWith(questions: list, keptIndexes: kept);
  }

  /// Permanently removes the question at [index] from the review list.
  void deleteQuestion(int index) {
    final list = List<QuizQuestion>.from(state.questions)..removeAt(index);
    final kept = state.keptIndexes
        .where((k) => k != index)
        .map((k) => k > index ? k - 1 : k)
        .toSet();
    state = state.copyWith(questions: list, keptIndexes: kept);
  }

  void reset() => state = const QuizCreationState();
}

final quizCreationProvider =
    NotifierProvider<QuizCreationNotifier, QuizCreationState>(
      QuizCreationNotifier.new,
    );
