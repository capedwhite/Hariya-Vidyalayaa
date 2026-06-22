import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import '../shared/isar_collections/isar_user_profile.dart';
import '../shared/isar_collections/isar_daily_log.dart';
import '../shared/isar_collections/isar_xp_event.dart';
import '../shared/isar_collections/isar_pending_action.dart';
import '../shared/isar_collections/isar_class_progress.dart';
import '../shared/isar_collections/isar_content_completion.dart';
import '../shared/isar_collections/isar_quiz_attempt.dart';
import '../shared/isar_collections/isar_badge.dart';

class IsarClient {
  static late Isar instance;

  static Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    instance = await Isar.open(
      [
        IsarUserProfileSchema,
        IsarDailyLogSchema,
        IsarXpEventSchema,
        IsarPendingActionSchema,
        IsarClassProgressSchema,
        IsarContentCompletionSchema,
        IsarQuizAttemptSchema,
        IsarBadgeSchema,
      ],
      directory: dir.path,
    );
  }
}
