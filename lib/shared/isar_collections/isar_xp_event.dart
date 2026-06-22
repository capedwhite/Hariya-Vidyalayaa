import 'package:isar/isar.dart';

part 'isar_xp_event.g.dart';

@collection
class IsarXpEvent {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true)
  String id = '';

  @Index()
  String userId = '';

  // e.g. 'daily_log', 'quiz', 'eco_challenge', 'streak_bonus'
  String source = '';

  int xpAmount = 0;
  DateTime occurredAt = DateTime.now();
  bool isSynced = false;
}
