import 'package:isar/isar.dart';

part 'isar_quiz_attempt.g.dart';

@collection
class IsarQuizAttempt {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true)
  String id = '';

  @Index()
  String userId = '';

  String quizId = '';
  int score = 0;
  int totalQuestions = 0;
  int xpEarned = 0;
  DateTime attemptedAt = DateTime.now();
  bool isSynced = false;
}
